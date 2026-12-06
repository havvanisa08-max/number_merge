import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../game/engine.dart';
import '../../game/models.dart';
import '../../services/app_services.dart';
import '../../services/audio_service.dart';
import '../theme.dart';
import '../widgets/board_view.dart';
import '../widgets/buttons.dart';
import '../widgets/next_tile_panel.dart';
import '../widgets/tile_view.dart';

/// Oyun ekranı. Oyun mantığı tamamen [GameEngine]'dedir; bu ekran yalnızca
/// motoru çağırır ve dönen olayları ([MoveResult.events]) sırayla oynatır.
class GameScreen extends StatefulWidget {
  final GameEngine engine;

  const GameScreen({super.key, required this.engine});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  GameEngine get _engine => widget.engine;
  late final AppServices _services = AppScope.of(context);
  late final AppLifecycleListener _lifecycle;

  final Map<int, BoardTile> _tiles = {};
  final List<BoardFloater> _floaters = [];
  int _floaterId = 0;

  bool _animating = false;
  bool _showGameOver = false;
  bool _newRecord = false;
  int _displayScore = 0;
  int _bestAtStart = 0;

  @override
  void initState() {
    super.initState();
    _syncFromEngine();
    _displayScore = _engine.score;
    _showGameOver = _engine.isOver;
    _lifecycle = AppLifecycleListener(
      onPause: _save,
      onHide: _save,
      onDetach: _save,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _bestAtStart = _services.storage.bestScore;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _save() => _services.storage.saveGame(_engine);

  /// Tahtadaki blokları motorun durumuyla birebir eşitler (animasyonsuz).
  void _syncFromEngine() {
    final fresh = <int, BoardTile>{};
    for (final p in _engine.allPositions) {
      final t = _engine.tileAt(p);
      if (t == null) continue;
      fresh[t.id] =
          _tiles[t.id]?.copyWith(pos: p, fading: false) ?? BoardTile(t, p);
    }
    _tiles
      ..clear()
      ..addAll(fresh);
  }

  // ------------------------------------------------------------ Eylemler

  void _onCellTap(Pos p) {
    if (_animating || _engine.isOver) return;
    final result = _engine.place(p);
    if (result == null) return;
    final storage = _services.storage;
    storage.recordProgress(
      score: _engine.score,
      highestTile: _engine.highestTile,
    );
    _save();
    if (result.gameOver) {
      storage.recordGameFinished();
      _newRecord = _engine.score > _bestAtStart && _engine.score > 0;
    }
    _play(result);
  }

  void _onHold() {
    if (_animating) return;
    if (_engine.useHold()) {
      _services.haptics.select();
      _services.audio.play(Sfx.hold);
      _save();
      setState(() {});
    }
  }

  void _restart() {
    if (_animating) return;
    _services.audio.play(Sfx.tap);
    setState(() {
      _engine.newGame();
      _tiles.clear();
      _floaters.clear();
      for (final p in _engine.allPositions) {
        final t = _engine.tileAt(p);
        if (t != null) _tiles[t.id] = BoardTile(t, p, appear: TileAppear.pop);
      }
      _displayScore = 0;
      _showGameOver = false;
      _newRecord = false;
      _bestAtStart = _services.storage.bestScore;
    });
    _save();
  }

  void _toMenu() {
    _services.audio.play(Sfx.tap);
    _save();
    Navigator.of(context).maybePop();
  }

  // ------------------------------------------------------------ Oynatma

  Future<void> _wait(Duration d) => Future<void>.delayed(d);

  Future<void> _play(MoveResult result) async {
    setState(() => _animating = true);
    final haptics = _services.haptics;
    final audio = _services.audio;
    try {
      for (final event in result.events) {
        if (!mounted) return;
        switch (event) {
          case TilePlaced(:final pos, :final tile):
            haptics.place();
            audio.play(Sfx.place, volume: 0.6);
            setState(() {
              _tiles[tile.id] = BoardTile(tile, pos, appear: TileAppear.pop);
            });
            await _wait(TileView.popDuration);

          case TilesMerged():
            // 1) Tüketilen bloklar hedefe kayar ve solar.
            setState(() {
              for (final (tile, _) in event.consumed) {
                final shown = _tiles[tile.id];
                if (shown != null) {
                  _tiles[tile.id] =
                      shown.copyWith(pos: event.target, fading: true);
                }
              }
            });
            await _wait(BoardView.slideDuration);
            if (!mounted) return;

            // 2) Hedefte yeni değer zıplayarak belirir.
            haptics.merge(event.chainStep);
            audio.play(Sfx.merge(event.chainStep));
            setState(() {
              for (final (tile, _) in event.consumed) {
                _tiles.remove(tile.id);
              }
              _tiles.remove(event.before.id);
              _tiles[event.result.id] = BoardTile(
                event.result,
                event.target,
                appear: TileAppear.bounce,
              );
              _displayScore += event.points;
              _addFloater(event.target, '+${event.points}');
              if (event.chainStep >= 2) {
                _addFloater(event.target, 'Zincir x${event.chainStep}',
                    highlight: true);
              }
            });
            await _wait(TileView.bounceDuration);

          case GameOver():
            await _wait(const Duration(milliseconds: 300));
            if (!mounted) return;
            haptics.gameOver();
            audio.play(_newRecord ? Sfx.record : Sfx.gameOver);
            setState(() => _showGameOver = true);
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _animating = false;
          _syncFromEngine();
          _displayScore = _engine.score;
        });
      }
    }
  }

  void _addFloater(Pos pos, String text, {bool highlight = false}) {
    final f = BoardFloater(_floaterId++, pos, text, highlight: highlight);
    _floaters.add(f);
    Future<void>.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _floaters.remove(f));
    });
  }

  // ------------------------------------------------------------ Görünüm

  @override
  Widget build(BuildContext context) {
    final best = max(_services.storage.bestScore, _displayScore);
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _save();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppColors.background,
        ),
        child: Scaffold(
          body: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.backgroundTop, AppColors.background],
              ),
            ),
            child: Stack(
              children: [
                SafeArea(
                  child: LayoutBuilder(builder: (context, c) {
                    final side = [
                      c.maxWidth - 32,
                      c.maxHeight * 0.56,
                      480.0,
                    ].reduce(min);
                    return Center(
                      child: SizedBox(
                        width: side,
                        child: Column(
                          children: [
                            SizedBox(height: c.maxHeight * 0.02),
                            _Header(
                              score: _displayScore,
                              best: best,
                              onRestart: _restart,
                              onMenu: _toMenu,
                            ),
                            const Spacer(flex: 2),
                            SizedBox.square(
                              dimension: side,
                              child: BoardView(
                                size: _engine.size,
                                tiles: _tiles.values.toList(),
                                floaters: _floaters,
                                onCellTap: _onCellTap,
                                enabled: !_animating && !_engine.isOver,
                              ),
                            ),
                            const Spacer(flex: 2),
                            NextTilePanel(
                              width: side,
                              current: _engine.current,
                              next: _engine.next,
                              held: _engine.held,
                              holdEnabled:
                                  !_engine.holdUsedThisTurn && !_engine.isOver,
                              onHold: _onHold,
                            ),
                            const Spacer(flex: 1),
                            const Text(
                              'Boş bir kareye dokun · eşleri birleştir',
                              style: TextStyle(
                                color: AppColors.inkSoft,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: c.maxHeight * 0.025),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
                if (_showGameOver)
                  Positioned.fill(
                    child: _GameOverOverlay(
                      score: _engine.score,
                      best: best,
                      newRecord: _newRecord,
                      onReplay: _restart,
                      onMenu: _toMenu,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final int score;
  final int best;
  final VoidCallback onRestart;
  final VoidCallback onMenu;

  const _Header({
    required this.score,
    required this.best,
    required this.onRestart,
    required this.onMenu,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        RoundIconButton(
          key: const ValueKey('menu-button'),
          icon: Icons.home_rounded,
          onTap: onMenu,
          size: 48,
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 5,
          child: _StatCard(label: 'PUAN', value: score, big: true),
        ),
        const SizedBox(width: 10),
        Expanded(flex: 4, child: _StatCard(label: 'EN İYİ', value: best)),
        const SizedBox(width: 12),
        RoundIconButton(
          key: const ValueKey('restart-button'),
          icon: Icons.refresh_rounded,
          onTap: onRestart,
          size: 48,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final bool big;

  const _StatCard({required this.label, required this.value, this.big = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: big ? AppColors.accent : AppColors.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: softShadow,
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              color: big
                  ? Colors.white.withValues(alpha: 0.85)
                  : AppColors.inkSoft,
            ),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(end: value.toDouble()),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${v.round()}',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                  color: big ? Colors.white : AppColors.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GameOverOverlay extends StatelessWidget {
  final int score;
  final int best;
  final bool newRecord;
  final VoidCallback onReplay;
  final VoidCallback onMenu;

  const _GameOverOverlay({
    required this.score,
    required this.best,
    required this.newRecord,
    required this.onReplay,
    required this.onMenu,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOut,
      builder: (context, t, child) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6 * t, sigmaY: 6 * t),
        child: ColoredBox(
          color: AppColors.background.withValues(alpha: 0.65 * t),
          child: Opacity(
            opacity: t,
            child: Transform.scale(scale: 0.9 + 0.1 * t, child: child),
          ),
        ),
      ),
      child: Center(
        child: Container(
          width: 340,
          margin: const EdgeInsets.symmetric(horizontal: 28),
          padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(32),
            boxShadow: softShadow,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (newRecord) const _RecordBadge(),
              Text(
                newRecord ? 'Harika oyun!' : 'Oyun bitti',
                style:
                    const TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              const Text(
                'Tahtada boş kare kalmadı',
                style: TextStyle(
                  color: AppColors.inkSoft,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _ResultStat(
                      label: 'PUAN',
                      value: score,
                      color: AppColors.accentDark,
                    ),
                  ),
                  Container(width: 1.5, height: 48, color: AppColors.slot),
                  Expanded(
                    child: _ResultStat(
                      label: 'EN İYİ',
                      value: best,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              PillButton(
                key: const ValueKey('replay-button'),
                label: 'Tekrar oyna',
                icon: Icons.replay_rounded,
                onTap: onReplay,
              ),
              const SizedBox(height: 10),
              PillButton(
                key: const ValueKey('gameover-menu-button'),
                label: 'Ana menü',
                icon: Icons.home_rounded,
                primary: false,
                height: 54,
                onTap: onMenu,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultStat extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _ResultStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w800,
            color: AppColors.inkSoft,
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '$value',
            style: TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w900,
              color: color,
              height: 1.1,
            ),
          ),
        ),
      ],
    );
  }
}

class _RecordBadge extends StatelessWidget {
  const _RecordBadge();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.elasticOut,
      builder: (context, t, child) => Transform.scale(scale: t, child: child),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFEDBB45),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.emoji_events_rounded, color: Colors.white, size: 20),
            SizedBox(width: 6),
            Text(
              'Yeni rekor!',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
