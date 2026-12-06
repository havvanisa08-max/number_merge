import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../game/engine.dart';
import '../../services/app_services.dart';
import '../../services/audio_service.dart';
import '../locale.dart';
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

  Future<void> _chooseLanguage() async {
    if (!_canNavigate) return;
    _busy = true;
    try {
      _services.audio.play(Sfx.tap);
      _services.haptics.select();
      final storage = _services.storage;
      final choice = await showModalBottomSheet<_LanguageChoice>(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (_) => _LanguageSheet(current: storage.languageCode),
      );
      if (choice != null && mounted) {
        storage.languageCode = choice.code;
        _services.audio.play(Sfx.tap);
      }
    } finally {
      _busy = false;
      _quietForAWhile();
    }
  }

  @override
  Widget build(BuildContext context) {
    final storage = _services.storage;
    final l10n = context.l10n;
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
                // Kısa ekranlarda her şey biraz küçülür; yine sığmazsa
                // menü kaydırılabilir olur (taşma yerine).
                final compact = c.maxHeight < 700;
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: c.maxHeight),
                    child: IntrinsicHeight(
                      child: Center(
                        child: SizedBox(
                          width: width,
                          child: Column(
                            children: [
                              Align(
                                alignment: Alignment.centerRight,
                                child: Padding(
                                  padding:
                                      EdgeInsets.only(top: compact ? 4 : 8),
                                  child: RoundIconButton(
                                    key: const ValueKey('help-button'),
                                    icon: Icons.question_mark_rounded,
                                    size: compact ? 42 : 46,
                                    onTap: _openHelp,
                                  ),
                                ),
                              ),
                              const Spacer(flex: 2),
                              _AnimatedLogo(
                                  width: compact ? width * 0.7 : width),
                              SizedBox(height: compact ? 12 : 22),
                              _Title(compact: compact),
                              const Spacer(flex: 2),
                              _BestCard(
                                best: storage.bestScore,
                                highestTile: storage.highestTile,
                              ),
                              const Spacer(flex: 2),
                              PillButton(
                                key: const ValueKey('play-button'),
                                label: l10n.menuPlay,
                                subtitle: storage.hasSavedGame
                                    ? l10n.menuContinue
                                    : null,
                                icon: Icons.play_arrow_rounded,
                                height: compact ? 64 : 72,
                                onTap: _play,
                              ),
                              SizedBox(height: compact ? 10 : 14),
                              PillButton(
                                key: const ValueKey('new-game-button'),
                                label: l10n.menuNewGame,
                                icon: Icons.add_rounded,
                                primary: false,
                                height: compact ? 52 : 58,
                                onTap: _newGame,
                              ),
                              const Spacer(flex: 2),
                              const SizedBox(height: 12),
                              ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 320),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                        child: _Toggle(
                                      key: const ValueKey('sound-toggle'),
                                      label: l10n.menuSound,
                                      on: storage.soundOn,
                                      iconOn: Icons.volume_up_rounded,
                                      iconOff: Icons.volume_off_rounded,
                                      onTap: _toggleSound,
                                    )),
                                    Expanded(
                                        child: _Toggle(
                                      key: const ValueKey('vibration-toggle'),
                                      label: l10n.menuVibration,
                                      on: storage.vibrationOn,
                                      iconOn: Icons.vibration_rounded,
                                      iconOff: Icons.mobile_off_rounded,
                                      onTap: _toggleVibration,
                                    )),
                                    Expanded(
                                        child: _Toggle(
                                      key: const ValueKey('language-button'),
                                      label: l10n.menuLanguage,
                                      on: true,
                                      iconOn: Icons.language_rounded,
                                      iconOff: Icons.language_rounded,
                                      onTap: _chooseLanguage,
                                    )),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Spacer(flex: 1),
                            ],
                          ),
                        ),
                      ),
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
  final bool compact;
  const _Title({this.compact = false});

  @override
  Widget build(BuildContext context) {
    final size = compact ? 32.0 : 44.0;
    return Column(
      children: [
        Text(
          'NUMBER',
          style: TextStyle(
            fontSize: size,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            height: 1,
            color: AppColors.ink,
          ),
        ),
        Text(
          'MERGE',
          style: TextStyle(
            fontSize: size,
            fontWeight: FontWeight.w900,
            letterSpacing: 6,
            height: 1.05,
            color: AppColors.accentDark,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.menuTagline,
          textAlign: TextAlign.center,
          style: const TextStyle(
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
                Text(
                  context.l10n.menuBestScore,
                  style: const TextStyle(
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
                Text(
                  context.l10n.menuHighestTile,
                  style: const TextStyle(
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
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.inkSoft,
            ),
          ),
        ),
      ],
    );
  }
}

/// Dil seçim sayfasından dönen seçim; [code] `null` ise telefonun dili.
class _LanguageChoice {
  final String? code;
  const _LanguageChoice(this.code);
}

/// Alttan açılan küçük dil seçici: Otomatik / Türkçe / English.
class _LanguageSheet extends StatelessWidget {
  final String? current;

  const _LanguageSheet({required this.current});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget option(String key, String? code, String title, [String? hint]) {
      final selected = current == code;
      return Pressable(
        key: ValueKey(key),
        onTap: () => Navigator.of(context).pop(_LanguageChoice(code)),
        child: Container(
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: selected ? AppColors.accent : AppColors.background,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? AppColors.accent : AppColors.board,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: selected ? Colors.white : AppColors.ink,
                      ),
                    ),
                    if (hint != null)
                      Text(
                        hint,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? Colors.white.withValues(alpha: 0.85)
                              : AppColors.inkSoft,
                        ),
                      ),
                  ],
                ),
              ),
              if (selected)
                const Icon(Icons.check_rounded, color: Colors.white, size: 24),
            ],
          ),
        ),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(28),
            boxShadow: softShadow,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.language_rounded,
                      color: AppColors.accentDark, size: 26),
                  const SizedBox(width: 10),
                  Text(
                    l10n.languageSheetTitle,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
              option(
                  'lang-auto', null, l10n.languageAuto, l10n.languageAutoHint),
              option('lang-tr', 'tr', l10n.languageTurkish),
              option('lang-en', 'en', l10n.languageEnglish),
            ],
          ),
        ),
      ),
    );
  }
}
