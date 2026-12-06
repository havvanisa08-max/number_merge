import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../game/engine.dart';
import '../../services/app_services.dart';
import '../../services/audio_service.dart';
import '../theme.dart';
import '../widgets/buttons.dart';
import '../widgets/tile_view.dart';
import 'game_screen.dart';
import 'tutorial_screen.dart';

/// Ana menü: canlı logo, rekor kartı, Oyna / Yeni oyun ve ayarlar.
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  late final AppServices _services = AppScope.of(context);

  /// Bir ekran açılırken gelen ikinci dokunuşları yok sayar (çift dokunuş
  /// iki öğretici/iki oyun ekranı açmasın).
  bool _busy = false;

  /// Üstteki ekran kapanırken (solarken) gelen dokunuş alttaki menüye geçer;
  /// kısa bir süre menü dokunuşlarını yok say ki aynı yere yapılan ikinci
  /// dokunuş yeni bir ekran açmasın.
  Timer? _quiet;

  void _quietForAWhile() {
    _quiet?.cancel();
    _quiet = Timer(const Duration(milliseconds: 400), () => _quiet = null);
  }

  @override
  void dispose() {
    _quiet?.cancel();
    super.dispose();
  }

  bool get _canNavigate =>
      !_busy && _quiet == null && (ModalRoute.of(context)?.isCurrent ?? true);

  Future<void> _openGame(GameEngine Function() engine) async {
    if (!_canNavigate) return;
    _busy = true;
    try {
      _services.audio.play(Sfx.tap);
      _services.haptics.select();
      final storage = _services.storage;
      final game = engine();
      if (!storage.tutorialSeen) {
        await showTutorial(context);
        storage.tutorialSeen = true;
        if (!mounted) return;
      }
      final opened = Navigator.of(context).push(
        FadeScaleRoute(builder: (_) => GameScreen(engine: game)),
      );
      _busy = false;
      await opened;
    } finally {
      _busy = false;
      _quietForAWhile();
    }
  }

  void _play() {
    _openGame(() => _services.storage.loadGame() ?? GameEngine());
  }

  void _newGame() {
    _openGame(() {
      _services.storage.clearGame();
      return GameEngine();
    });
  }

  Future<void> _openHelp() async {
    if (!_canNavigate) return;
    _busy = true;
    try {
      _services.audio.play(Sfx.tap);
      await showTutorial(context);
    } finally {
      _busy = false;
      _quietForAWhile();
    }
  }

  void _toggleSound() {
    final s = _services.storage;
    s.soundOn = !s.soundOn;
    _services.audio.play(Sfx.tap);
    _services.haptics.select();
  }

  void _toggleVibration() {
    final s = _services.storage;
    s.vibrationOn = !s.vibrationOn;
    _services.haptics.select();
    _services.audio.play(Sfx.tap);
  }

  @override
  Widget build(BuildContext context) {
    final storage = _services.storage;
    return AnnotatedRegion<SystemUiOverlayStyle>(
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
          child: SafeArea(
            child: ListenableBuilder(
              listenable: storage,
              builder: (context, _) => LayoutBuilder(builder: (context, c) {
                final width = min(c.maxWidth - 48, 400.0);
                return Center(
                  child: SizedBox(
                    width: width,
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: RoundIconButton(
                              key: const ValueKey('help-button'),
                              icon: Icons.question_mark_rounded,
                              size: 46,
                              onTap: _openHelp,
                            ),
                          ),
                        ),
                        const Spacer(flex: 2),
                        _AnimatedLogo(width: width),
                        const SizedBox(height: 22),
                        const _Title(),
                        const Spacer(flex: 2),
                        _BestCard(
                          best: storage.bestScore,
                          highestTile: storage.highestTile,
                        ),
                        const Spacer(flex: 2),
                        PillButton(
                          key: const ValueKey('play-button'),
                          label: 'Oyna',
                          subtitle: storage.hasSavedGame
                              ? 'Kaldığın yerden devam et'
                              : null,
                          icon: Icons.play_arrow_rounded,
                          height: 72,
                          onTap: _play,
                        ),
                        const SizedBox(height: 14),
                        PillButton(
                          key: const ValueKey('new-game-button'),
                          label: 'Yeni oyun',
                          icon: Icons.add_rounded,
                          primary: false,
                          height: 58,
                          onTap: _newGame,
                        ),
                        const Spacer(flex: 2),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _Toggle(
                              key: const ValueKey('sound-toggle'),
                              label: 'Ses',
                              on: storage.soundOn,
                              iconOn: Icons.volume_up_rounded,
                              iconOff: Icons.volume_off_rounded,
                              onTap: _toggleSound,
                            ),
                            const SizedBox(width: 36),
                            _Toggle(
                              key: const ValueKey('vibration-toggle'),
                              label: 'Titreşim',
                              on: storage.vibrationOn,
                              iconOn: Icons.vibration_rounded,
                              iconOff: Icons.mobile_off_rounded,
                              onTap: _toggleVibration,
                            ),
                          ],
                        ),
                        const Spacer(flex: 1),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Text(
          'NUMBER',
          style: TextStyle(
            fontSize: 44,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            height: 1,
            color: AppColors.ink,
          ),
        ),
        Text(
          'MERGE',
          style: TextStyle(
            fontSize: 44,
            fontWeight: FontWeight.w900,
            letterSpacing: 6,
            height: 1.05,
            color: AppColors.accentDark,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Yerleştir · Birleştir · Zincirle',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.inkSoft,
          ),
        ),
      ],
    );
  }
}

/// Logodaki bloklar sırayla düşer, sonra hafifçe süzülür.
class _AnimatedLogo extends StatefulWidget {
  final double width;
  const _AnimatedLogo({required this.width});

  @override
  State<_AnimatedLogo> createState() => _AnimatedLogoState();
}

class _AnimatedLogoState extends State<_AnimatedLogo>
    with TickerProviderStateMixin {
  static const _values = [2, 4, 8, 16];
  static const _tilt = [-0.10, 0.06, -0.05, 0.09];

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat();

  @override
  void dispose() {
    _intro.dispose();
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tile = min(widget.width / 5.2, 76.0);
    return SizedBox(
      height: tile * 1.5,
      child: AnimatedBuilder(
        animation: Listenable.merge([_intro, _float]),
        builder: (context, _) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < _values.length; i++)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: tile * 0.06),
                  child: _logoTile(i, tile),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _logoTile(int i, double size) {
    final start = i * 0.15;
    final local = ((_intro.value - start) / 0.55).clamp(0.0, 1.0);
    final drop = Curves.easeOutBack.transform(local);
    final phase = _float.value * 2 * pi + i * 0.9;
    final bob = sin(phase) * size * 0.06;
    final dy = (1 - drop) * -size * 1.2 + bob;
    return Opacity(
      opacity: local,
      child: Transform.translate(
        offset: Offset(0, dy),
        child: Transform.rotate(
          angle: _tilt[i] + sin(phase) * 0.02,
          child: TileFace(value: _values[i], size: size),
        ),
      ),
    );
  }
}

class _BestCard extends StatelessWidget {
  final int best;
  final int highestTile;

  const _BestCard({required this.best, required this.highestTile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 14, 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        boxShadow: softShadow,
      ),
      child: Row(
        children: [
          const Icon(
            Icons.emoji_events_rounded,
            color: Color(0xFFEDBB45),
            size: 34,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'EN İYİ SKOR',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                    color: AppColors.inkSoft,
                  ),
                ),
                Text(
                  '$best',
                  key: const ValueKey('menu-best'),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
          if (highestTile > 0)
            Column(
              children: [
                const Text(
                  'EN BÜYÜK',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: AppColors.inkSoft,
                  ),
                ),
                const SizedBox(height: 4),
                TileFace(value: highestTile, size: 40),
              ],
            ),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  final String label;
  final bool on;
  final IconData iconOn;
  final IconData iconOff;
  final VoidCallback onTap;

  const _Toggle({
    super.key,
    required this.label,
    required this.on,
    required this.iconOn,
    required this.iconOff,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        RoundIconButton(
          icon: on ? iconOn : iconOff,
          active: on,
          onTap: onTap,
          size: 56,
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.inkSoft,
          ),
        ),
      ],
    );
  }
}
