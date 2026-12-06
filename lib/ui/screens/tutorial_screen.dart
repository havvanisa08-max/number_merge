import 'dart:math';

import 'package:flutter/material.dart';

import '../locale.dart';
import '../theme.dart';
import '../widgets/buttons.dart';
import '../widgets/tile_view.dart';

/// "Nasıl oynanır" anlatımını açar; kapanınca döner.
Future<void> showTutorial(BuildContext context) {
  return Navigator.of(context).push(PageRouteBuilder<void>(
    opaque: false,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (_, __, ___) => const TutorialScreen(),
    transitionsBuilder: (_, anim, __, child) =>
        FadeTransition(opacity: anim, child: child),
  ));
}

class _Step {
  final String title;
  final String body;
  final Widget Function(double t) art;
  const _Step(this.title, this.body, this.art);
}

/// Üç adımlı, atlanabilir, küçük canlı çizimli anlatım.
class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen>
    with SingleTickerProviderStateMixin {
  final _pages = PageController();
  int _page = 0;
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  static const _stepCount = 3;

  /// Adımlar seçili dile göre her çizimde yeniden kurulur.
  List<_Step> _stepsFor(BuildContext context) {
    final l10n = context.l10n;
    return [
      _Step(
        l10n.tutorialStep1Title,
        l10n.tutorialStep1Body,
        (t) => _PlaceArt(t: t),
      ),
      _Step(
        l10n.tutorialStep2Title,
        l10n.tutorialStep2Body,
        (t) => _ChainArt(t: t),
      ),
      _Step(
        l10n.tutorialStep3Title,
        l10n.tutorialStep3Body,
        (t) => _ToolsArt(t: t),
      ),
    ];
  }

  @override
  void dispose() {
    _loop.dispose();
    _pages.dispose();
    super.dispose();
  }

  bool _closing = false;

  /// Yalnızca bir kez kapanır. Kapanış animasyonu sırasında gelen ikinci bir
  /// dokunuş, alttaki ekranı (menüyü) kapatıp siyah ekran bırakmasın.
  void _close() {
    if (_closing) return;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return;
    _closing = true;
    Navigator.of(context).pop();
  }

  void _next() {
    if (_closing) return;
    if (_page == _stepCount - 1) {
      _close();
    } else {
      _pages.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final steps = _stepsFor(context);
    final last = _page == _stepCount - 1;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      key: const ValueKey('tutorial-skip'),
                      onPressed: _close,
                      child: Text(
                        l10n.tutorialSkip,
                        style: const TextStyle(
                          color: AppColors.inkSoft,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pages,
                      itemCount: _stepCount,
                      onPageChanged: (i) => setState(() => _page = i),
                      itemBuilder: (context, i) {
                        final step = steps[i];
                        return Center(
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  height: 230,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: AppColors.card,
                                    borderRadius: BorderRadius.circular(32),
                                    boxShadow: softShadow,
                                  ),
                                  child: AnimatedBuilder(
                                    animation: _loop,
                                    builder: (_, __) => step.art(_loop.value),
                                  ),
                                ),
                                const SizedBox(height: 32),
                                Text(
                                  step.title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  step.body,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    height: 1.4,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.inkSoft,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < _stepCount; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: i == _page ? 26 : 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color:
                                i == _page ? AppColors.accent : AppColors.board,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  PillButton(
                    key: const ValueKey('tutorial-next'),
                    label: last ? l10n.tutorialStart : l10n.tutorialNext,
                    icon: last
                        ? Icons.play_arrow_rounded
                        : Icons.arrow_forward_rounded,
                    onTap: _next,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ Çizimler

double _seg(double t, double a, double b) =>
    ((t - a) / (b - a)).clamp(0.0, 1.0);

/// 3x3 mini tahta: el boş kareye dokunur, blok belirir.
class _PlaceArt extends StatelessWidget {
  final double t;
  const _PlaceArt({required this.t});

  @override
  Widget build(BuildContext context) {
    const cell = 50.0;
    const gap = 6.0;
    final tap = _seg(t, 0.25, 0.4);
    final pop = Curves.easeOutBack.transform(_seg(t, 0.4, 0.55));
    final handIn = Curves.easeOut.transform(_seg(t, 0.0, 0.25));
    final handOut = _seg(t, 0.7, 0.85);
    Offset cellAt(int r, int c) => Offset(c * (cell + gap), r * (cell + gap));
    const target = (1, 2);
    final tp = cellAt(target.$1, target.$2);
    return Center(
      child: SizedBox(
        width: cell * 3 + gap * 2,
        height: cell * 3 + gap * 2,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (var r = 0; r < 3; r++)
              for (var c = 0; c < 3; c++)
                Positioned(
                  left: cellAt(r, c).dx,
                  top: cellAt(r, c).dy,
                  child: Container(
                    width: cell,
                    height: cell,
                    decoration: BoxDecoration(
                      color: AppColors.slot,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
            Positioned(
              left: cellAt(0, 0).dx,
              top: cellAt(0, 0).dy,
              child: const TileFace(value: 4, size: cell),
            ),
            Positioned(
              left: cellAt(2, 1).dx,
              top: cellAt(2, 1).dy,
              child: const TileFace(value: 8, size: cell),
            ),
            if (pop > 0 && t < 0.92)
              Positioned(
                left: tp.dx,
                top: tp.dy,
                child: Transform.scale(
                  scale: 0.6 + 0.4 * pop,
                  child: const TileFace(value: 2, size: cell),
                ),
              ),
            // El işareti.
            Positioned(
              left: tp.dx + cell * 0.45 + (1 - handIn) * 60 + handOut * 60,
              top: tp.dy + cell * 0.5 + (1 - handIn) * 70 + handOut * 70,
              child: Opacity(
                opacity: (handIn * (1 - handOut)).clamp(0, 1),
                child: Transform.scale(
                  scale: 1 - 0.15 * sin(tap * pi),
                  child: const Icon(
                    Icons.touch_app_rounded,
                    size: 48,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 2 + 2 → 4, sonra 4 + 4 → 8 zinciri.
class _ChainArt extends StatelessWidget {
  final double t;
  const _ChainArt({required this.t});

  @override
  Widget build(BuildContext context) {
    const cell = 54.0;
    const step = cell + 8;
    final slide1 = Curves.easeIn.transform(_seg(t, 0.15, 0.3));
    final bounce1 = _seg(t, 0.3, 0.42);
    final slide2 = Curves.easeIn.transform(_seg(t, 0.5, 0.65));
    final bounce2 = _seg(t, 0.65, 0.8);
    double bounce(double b) => b == 0 || b == 1 ? 1 : 1 + 0.18 * sin(b * pi);

    // Hedef ortadaki kare; soldan 2, sağdan 4 gelir.
    final centerValue = slide2 >= 1 ? 8 : (slide1 >= 1 ? 4 : 2);
    return Center(
      child: SizedBox(
        width: step * 3,
        height: cell * 2.2,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            if (slide1 < 1)
              Positioned(
                left: step * slide1,
                child: Opacity(
                  opacity: 1 - slide1 * 0.7,
                  child: const TileFace(value: 2, size: cell),
                ),
              ),
            if (slide2 < 1)
              Positioned(
                left: step * 2 - step * slide2,
                child: Opacity(
                  opacity: 1 - slide2 * 0.7,
                  child: const TileFace(value: 4, size: cell),
                ),
              ),
            Positioned(
              left: step,
              child: Transform.scale(
                scale: centerValue == 4
                    ? bounce(bounce1)
                    : centerValue == 8
                        ? bounce(bounce2)
                        : 1,
                child: TileFace(value: centerValue, size: cell),
              ),
            ),
            if (bounce2 > 0 && t < 0.95)
              Positioned(
                top: -6 - 20 * bounce2,
                child: Opacity(
                  opacity: (1 - bounce2 * 0.5).clamp(0, 1),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      context.l10n.floaterChain(2),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Cep kartı ile Geri al düğmesi hafifçe nabız atar.
class _ToolsArt extends StatelessWidget {
  final double t;
  const _ToolsArt({required this.t});

  @override
  Widget build(BuildContext context) {
    final pulseA = 1 + 0.08 * max(0, sin(t * 2 * pi));
    final pulseB = 1 + 0.08 * max(0, sin(t * 2 * pi + pi));
    Widget card(String label, Widget child, double scale) => Transform.scale(
          scale: scale,
          child: Container(
            width: 104,
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.board, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: AppColors.inkSoft,
                  ),
                ),
                const SizedBox(height: 8),
                child,
              ],
            ),
          ),
        );
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          card(context.l10n.panelHold, const TileFace(value: 16, size: 56),
              pulseA),
          const SizedBox(width: 24),
          card(
            context.l10n.tutorialUndoCard,
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: AppColors.card,
                shape: BoxShape.circle,
                boxShadow: softShadow,
              ),
              child: const Icon(Icons.undo_rounded,
                  color: AppColors.ink, size: 32),
            ),
            pulseB,
          ),
        ],
      ),
    );
  }
}
