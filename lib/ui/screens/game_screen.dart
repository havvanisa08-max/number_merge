import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../game/engine.dart';
import '../../game/models.dart';
import '../../services/ads_service.dart';
import '../../services/app_services.dart';
import '../../services/audio_service.dart';
import '../locale.dart';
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

  // ------------------------------------------------------------ Geri al

  bool get _undoAvailable => !_animating && _engine.undoDepth > 0;

  Future<void> _onUndo() async {
    if (!_undoAvailable) return;
    _services.audio.play(Sfx.tap);
    if (_engine.undosLeft == 0) {
      final l10n = context.l10n;
      final earned = await _offerRewardedAd(
        title: l10n.undoOfferTitle,
        message: l10n.undoOfferMessage,
        action: l10n.undoOfferAction,
      );
      if (!earned || !mounted) return;
      _engine.addUndo(1);
    }
    _performUndo();
  }

  /// Motoru bir hamle geri alır; değişmeyen bloklar yerinde kalır, giden
  /// bloklar büyüyüp kaybolur, geri gelenler belirir.
  void _performUndo() {
    final previous = <Pos, BoardTile>{
      for (final t in _tiles.values)
        if (!t.fading && !t.vanish) t.pos: t,
    };
    if (!_engine.undo()) return;
    _services.haptics.undo();
    _services.audio.play(Sfx.undo);
    setState(() {
      _tiles.clear();
      for (final p in _engine.allPositions) {
        final t = _engine.tileAt(p);
        if (t == null) continue;
        final old = previous[p];
        final same = old != null && old.tile.value == t.value;
        if (same) previous.remove(p);
        _tiles[t.id] =
            BoardTile(t, p, appear: same ? TileAppear.none : TileAppear.pop);
      }
      for (final old in previous.values) {
        _tiles[old.tile.id] = old.copyWith(vanish: true);
      }
      _floaters.clear();
      _displayScore = _engine.score;
      _showGameOver = false;
      _newRecord = false;
    });
    _save();
    _dropVanished();
  }

  void _dropVanished() {
    Future<void>.delayed(BoardView.vanishDuration, () {
      if (mounted) setState(() => _tiles.removeWhere((_, t) => t.vanish));
    });
  }

  // ------------------------------------------------------------ Kurtarma

  Future<void> _onRescue() async {
    if (_engine.rescueUsed || _animating) return;
    _services.audio.play(Sfx.tap);
    final earned = await _services.rewards.showRewarded();
    if (!earned || !mounted) return;
    final cleared = _engine.clearSmallest(3);
    if (cleared == null) return;
    _services.haptics.rescue();
    _services.audio.play(Sfx.rescue);
    setState(() {
      _showGameOver = false;
      _newRecord = false;
      for (final (tile, _) in cleared.cleared) {
        final shown = _tiles[tile.id];
        if (shown != null) _tiles[tile.id] = shown.copyWith(vanish: true);
      }
      _addFloater(const Pos(2, 2), context.l10n.floaterRescue, highlight: true);
    });
    _save();
    _dropVanished();
  }

  /// Ödüllü reklam teklif eder. Oyuncu kabul edip reklamı sonuna kadar
  /// izlerse true döner. Reklam hazır değilse buton pasif görünür.
  Future<bool> _offerRewardedAd({
    required String title,
    required String message,
    required String action,
  }) async {
    final rewards = _services.rewards;
    final accepted = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: context.l10n.dialogClose,
      barrierColor: AppColors.ink.withValues(alpha: 0.25),
      transitionDuration: const Duration(milliseconds: 220),
      transitionBuilder: (_, anim, __, child) => FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween(begin: 0.92, end: 1.0)
              .animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
          child: child,
        ),
      ),
      pageBuilder: (context, _, __) => _AdOfferDialog(
        rewards: rewards,
        title: title,
        message: message,
        action: action,
      ),
    );
    if (accepted != true) return false;
    return rewards.showRewarded();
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
                _addFloater(
                    event.target, context.l10n.floaterChain(event.chainStep),
                    highlight: true);
              }
            });
            await _wait(TileView.bounceDuration);

          case TilesCleared():
            break;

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
                      // Kısa ekranlarda başlık, paneller ve Geri al için yer bırak.
                      c.maxHeight - 310,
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
                            _UndoButton(
                              key: const ValueKey('undo-button'),
                              undosLeft: _engine.undosLeft,
                              enabled: _undoAvailable && !_showGameOver,
                              onTap: _onUndo,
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
                    child: ListenableBuilder(
                      listenable: _services.rewards,
                      builder: (context, _) => _GameOverOverlay(
                        score: _engine.score,
                        best: best,
                        newRecord: _newRecord,
                        undosLeft: _engine.undosLeft,
                        canUndo: _engine.undoDepth > 0,
                        canRescue: !_engine.rescueUsed,
                        adReady: _services.rewards.isReady,
                        onReplay: _restart,
                        onMenu: _toMenu,
                        onUndo: _onUndo,
                        onRescue: _onRescue,
                      ),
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
    final l10n = context.l10n;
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
          child: _StatCard(label: l10n.statScore, value: score, big: true),
        ),
        const SizedBox(width: 10),
        Expanded(flex: 4, child: _StatCard(label: l10n.statBest, value: best)),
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
  final int undosLeft;
  final bool canUndo;
  final bool canRescue;
  final bool adReady;
  final VoidCallback onReplay;
  final VoidCallback onMenu;
  final VoidCallback onUndo;
  final VoidCallback onRescue;

  const _GameOverOverlay({
    required this.score,
    required this.best,
    required this.newRecord,
    required this.undosLeft,
    required this.canUndo,
    required this.canRescue,
    required this.adReady,
    required this.onReplay,
    required this.onMenu,
    required this.onUndo,
    required this.onRescue,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final undoNeedsAd = undosLeft == 0;
    final undoEnabled = canUndo && (!undoNeedsAd || adReady);
    final adMissing = !adReady && (canRescue || (canUndo && undoNeedsAd));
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
        child: SingleChildScrollView(
          child: Container(
            width: 340,
            margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            padding: const EdgeInsets.fromLTRB(22, 28, 22, 20),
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
                  newRecord ? l10n.gameOverTitleRecord : l10n.gameOverTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 30, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.gameOverSubtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.inkSoft,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _ResultStat(
                        label: l10n.statScore,
                        value: score,
                        color: AppColors.accentDark,
                      ),
                    ),
                    Container(width: 1.5, height: 48, color: AppColors.slot),
                    Expanded(
                      child: _ResultStat(
                        label: l10n.statBest,
                        value: best,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                PillButton(
                  key: const ValueKey('replay-button'),
                  label: l10n.playAgain,
                  icon: Icons.replay_rounded,
                  onTap: onReplay,
                ),
                if (canUndo || canRescue) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      if (canUndo)
                        Expanded(
                          child: _SecondaryAction(
                            key: const ValueKey('gameover-undo'),
                            icon: Icons.undo_rounded,
                            label: l10n.undo,
                            caption: undoNeedsAd
                                ? l10n.watchAd
                                : l10n.undosLeft(undosLeft),
                            showAdMark: undoNeedsAd,
                            enabled: undoEnabled,
                            onTap: onUndo,
                          ),
                        ),
                      if (canUndo && canRescue) const SizedBox(width: 10),
                      if (canRescue)
                        Expanded(
                          child: _SecondaryAction(
                            key: const ValueKey('gameover-rescue'),
                            icon: Icons.grid_view_rounded,
                            label: l10n.rescueLabel,
                            caption: l10n.rescueCaption,
                            showAdMark: true,
                            enabled: adReady,
                            onTap: onRescue,
                          ),
                        ),
                    ],
                  ),
                  if (adMissing)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        l10n.adUnavailable,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.inkSoft,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: 12),
                PillButton(
                  key: const ValueKey('gameover-menu-button'),
                  label: l10n.mainMenu,
                  icon: Icons.home_rounded,
                  primary: false,
                  height: 52,
                  onTap: onMenu,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Oyun sonu panelindeki ikincil, sakin seçenek kartı.
class _SecondaryAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final String caption;
  final bool showAdMark;
  final bool enabled;
  final VoidCallback onTap;

  const _SecondaryAction({
    super.key,
    required this.icon,
    required this.label,
    required this.caption,
    required this.showAdMark,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: enabled ? onTap : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: enabled ? 1 : 0.45,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.board, width: 1.5),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 22, color: AppColors.ink),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (showAdMark) ...[
                    const Icon(Icons.smart_display_rounded,
                        size: 14, color: AppColors.inkSoft),
                    const SizedBox(width: 3),
                  ],
                  Flexible(
                    child: Text(
                      caption,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tahtanın altındaki "Geri al" butonu; rozet kalan hakkı gösterir.
class _UndoButton extends StatelessWidget {
  final int undosLeft;
  final bool enabled;
  final VoidCallback onTap;

  const _UndoButton({
    super.key,
    required this.undosLeft,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: enabled ? onTap : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: enabled ? 1 : 0.45,
        child: Container(
          height: 50,
          padding: const EdgeInsets.only(left: 18, right: 8),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(25),
            boxShadow: softShadow,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.undo_rounded, color: AppColors.ink, size: 24),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  context.l10n.undo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(width: 10),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (c, a) =>
                    ScaleTransition(scale: a, child: c),
                child: Container(
                  key: ValueKey(undosLeft),
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: undosLeft > 0 ? AppColors.accent : AppColors.slot,
                    shape: BoxShape.circle,
                  ),
                  child: undosLeft > 0
                      ? Text(
                          '$undosLeft',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        )
                      : const Icon(Icons.smart_display_rounded,
                          size: 18, color: AppColors.inkSoft),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Reklam izle, +1 geri al" teklifi. Asla kendiliğinden açılmaz.
class _AdOfferDialog extends StatelessWidget {
  final RewardService rewards;
  final String title;
  final String message;
  final String action;

  const _AdOfferDialog({
    required this.rewards,
    required this.title,
    required this.message,
    required this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 320,
          margin: const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 18),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(28),
            boxShadow: softShadow,
          ),
          child: ListenableBuilder(
            listenable: rewards,
            builder: (context, _) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.undo_rounded,
                    size: 40, color: AppColors.accentDark),
                const SizedBox(height: 10),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.inkSoft,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 18),
                Opacity(
                  opacity: rewards.isReady ? 1 : 0.45,
                  child: IgnorePointer(
                    ignoring: !rewards.isReady,
                    child: PillButton(
                      key: const ValueKey('ad-offer-watch'),
                      label: action,
                      icon: Icons.smart_display_rounded,
                      height: 56,
                      onTap: () => Navigator.of(context).pop(true),
                    ),
                  ),
                ),
                if (!rewards.isReady)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      context.l10n.adUnavailable,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.inkSoft,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
                TextButton(
                  key: const ValueKey('ad-offer-cancel'),
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(
                    context.l10n.adCancel,
                    style: const TextStyle(
                      color: AppColors.inkSoft,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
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
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events_rounded,
                color: Colors.white, size: 20),
            const SizedBox(width: 6),
            Text(
              context.l10n.newRecord,
              style: const TextStyle(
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
