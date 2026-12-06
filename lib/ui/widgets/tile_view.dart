import 'package:flutter/material.dart';

import '../theme.dart';

/// Blok ekrana gelirken hangi animasyonu oynatsın.
enum TileAppear { none, pop, bounce }

/// Tek bir sayı bloğu: yuvarlatılmış, alt kenarında hafif "kalınlık" olan
/// pastel kare. Oluştuğu anda [appear] animasyonunu bir kez oynatır.
class TileView extends StatefulWidget {
  final int value;
  final double size;
  final TileAppear appear;

  const TileView({
    super.key,
    required this.value,
    required this.size,
    this.appear = TileAppear.none,
  });

  static const popDuration = Duration(milliseconds: 180);
  static const bounceDuration = Duration(milliseconds: 220);

  @override
  State<TileView> createState() => _TileViewState();
}

class _TileViewState extends State<TileView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    switch (widget.appear) {
      case TileAppear.none:
        _controller = AnimationController(vsync: this, value: 1);
        _scale = const AlwaysStoppedAnimation(1);
      case TileAppear.pop:
        _controller =
            AnimationController(vsync: this, duration: TileView.popDuration);
        _scale = Tween(begin: 0.6, end: 1.0).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
        );
        _controller.forward();
      case TileAppear.bounce:
        _controller =
            AnimationController(vsync: this, duration: TileView.bounceDuration);
        _scale = TweenSequence([
          TweenSequenceItem(
            tween: Tween(begin: 1.0, end: 1.18)
                .chain(CurveTween(curve: Curves.easeOut)),
            weight: 45,
          ),
          TweenSequenceItem(
            tween: Tween(begin: 1.18, end: 1.0)
                .chain(CurveTween(curve: Curves.easeInOut)),
            weight: 55,
          ),
        ]).animate(_controller);
        _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: TileFace(value: widget.value, size: widget.size),
    );
  }
}

/// Bloğun animasyonsuz görünümü; önizleme kartlarında da kullanılır.
class TileFace extends StatelessWidget {
  final int value;
  final double size;

  const TileFace({super.key, required this.value, required this.size});

  @override
  Widget build(BuildContext context) {
    final style = TilePalette.of(value);
    final radius = BorderRadius.circular(size * 0.22);
    final depth = size * 0.06;
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: TilePalette.depthOf(style.color),
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: style.color.withValues(alpha: 0.45),
              blurRadius: size * 0.18,
              offset: Offset(0, size * 0.06),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.only(bottom: depth),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.lerp(style.color, Colors.white, 0.18)!,
                  style.color,
                ],
              ),
            ),
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: size * 0.06),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$value',
                    maxLines: 1,
                    style: TextStyle(
                      color: style.text,
                      fontSize: tileFontSize(value, size),
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
