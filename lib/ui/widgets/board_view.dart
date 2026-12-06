import 'package:flutter/material.dart';

import '../../game/models.dart';
import '../theme.dart';
import 'tile_view.dart';

/// Tahtada çizilecek bir blok. Animasyonların doğru çalışması için
/// [tile.id] ile anahtarlanır.
class BoardTile {
  final Tile tile;
  final Pos pos;

  /// Birleşmede hedefe kayıp kaybolan blok.
  final bool fading;

  /// Yerinde büyüyüp kaybolan blok (kurtarma, geri alma).
  final bool vanish;
  final TileAppear appear;

  const BoardTile(
    this.tile,
    this.pos, {
    this.fading = false,
    this.vanish = false,
    this.appear = TileAppear.none,
  });

  BoardTile copyWith({Pos? pos, bool? fading, bool? vanish}) => BoardTile(
        tile,
        pos ?? this.pos,
        fading: fading ?? this.fading,
        vanish: vanish ?? this.vanish,
        appear: appear,
      );
}

/// Tahtanın üstünde yükselip kaybolan yazı ("+16", "Zincir x2").
class BoardFloater {
  final int id;
  final Pos pos;
  final String text;
  final bool highlight;
  const BoardFloater(this.id, this.pos, this.text, {this.highlight = false});
}

/// 5x5 oyun tahtası: boş yuvalar, mutlak konumlu bloklar ve uçan yazılar.
class BoardView extends StatelessWidget {
  final int size;
  final List<BoardTile> tiles;
  final List<BoardFloater> floaters;
  final ValueChanged<Pos> onCellTap;
  final bool enabled;

  const BoardView({
    super.key,
    required this.size,
    required this.tiles,
    required this.floaters,
    required this.onCellTap,
    this.enabled = true,
  });

  static const slideDuration = Duration(milliseconds: 140);
  static const vanishDuration = Duration(milliseconds: 260);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final side = constraints.biggest.shortestSide;
      final pad = side * 0.028;
      final gap = side * 0.022;
      final cell = (side - pad * 2 - gap * (size - 1)) / size;
      Offset at(Pos p) =>
          Offset(pad + p.col * (cell + gap), pad + p.row * (cell + gap));

      return Container(
        width: side,
        height: side,
        decoration: BoxDecoration(
          color: AppColors.board,
          borderRadius: BorderRadius.circular(side * 0.06),
          boxShadow: softShadow,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Boş yuvalar (dokunma alanları).
            for (var r = 0; r < size; r++)
              for (var c = 0; c < size; c++)
                Positioned(
                  left: at(Pos(r, c)).dx,
                  top: at(Pos(r, c)).dy,
                  width: cell,
                  height: cell,
                  child: _Slot(
                    key: ValueKey('slot-$r-$c'),
                    radius: cell * 0.22,
                    enabled: enabled,
                    onTap: () => onCellTap(Pos(r, c)),
                  ),
                ),
            // Bloklar: kaybolanlar altta kalsın diye önce çizilir.
            for (final t in [
              ...tiles.where((t) => t.fading || t.vanish),
              ...tiles.where((t) => !t.fading && !t.vanish),
            ])
              AnimatedPositioned(
                key: ValueKey(t.tile.id),
                duration: slideDuration,
                curve: Curves.easeIn,
                left: at(t.pos).dx,
                top: at(t.pos).dy,
                width: cell,
                height: cell,
                child: IgnorePointer(
                  child: AnimatedScale(
                    duration: vanishDuration,
                    curve: Curves.easeOutBack,
                    scale: t.vanish ? 1.3 : 1,
                    child: AnimatedOpacity(
                      duration: t.vanish ? vanishDuration : slideDuration,
                      opacity: t.fading || t.vanish ? 0 : 1,
                      child: TileView(
                        value: t.tile.value,
                        size: cell,
                        appear: t.appear,
                      ),
                    ),
                  ),
                ),
              ),
            // Puan yazıları.
            for (final f in floaters)
              Positioned(
                key: ValueKey('floater-${f.id}'),
                left: at(f.pos).dx - cell,
                top: at(f.pos).dy - (f.highlight ? cell * 0.55 : 0),
                width: cell * 3,
                height: cell,
                child: IgnorePointer(
                  child: _FloatingText(
                    text: f.text,
                    highlight: f.highlight,
                    cell: cell,
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }
}

class _Slot extends StatefulWidget {
  final double radius;
  final bool enabled;
  final VoidCallback onTap;

  const _Slot({
    super.key,
    required this.radius,
    required this.enabled,
    required this.onTap,
  });

  @override
  State<_Slot> createState() => _SlotState();
}

class _SlotState extends State<_Slot> {
  bool _pressed = false;

  void _setPressed(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.enabled ? (_) => _setPressed(true) : null,
      onTapCancel: () => _setPressed(false),
      onTapUp: (_) => _setPressed(false),
      onTap: widget.enabled ? widget.onTap : null,
      child: AnimatedScale(
        scale: _pressed ? 0.9 : 1,
        duration: const Duration(milliseconds: 90),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          decoration: BoxDecoration(
            color: _pressed ? AppColors.slotPressed : AppColors.slot,
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        ),
      ),
    );
  }
}

class _FloatingText extends StatelessWidget {
  final String text;
  final bool highlight;
  final double cell;

  const _FloatingText({
    required this.text,
    required this.highlight,
    required this.cell,
  });

  static const duration = Duration(milliseconds: 750);

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Curves.easeOut,
      builder: (context, t, child) {
        final opacity = t < 0.6 ? 1.0 : (1 - (t - 0.6) / 0.4);
        return Transform.translate(
          offset: Offset(0, -cell * 0.6 * t),
          child: Opacity(
            opacity: opacity.clamp(0, 1),
            child: Transform.scale(
              scale:
                  highlight ? 0.8 + 0.25 * Curves.elasticOut.transform(t) : 1,
              child: child,
            ),
          ),
        );
      },
      child: Center(
        child: highlight
            ? Container(
                padding: EdgeInsets.symmetric(
                  horizontal: cell * 0.22,
                  vertical: cell * 0.08,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(cell),
                  boxShadow: softShadow,
                ),
                child: Text(
                  text,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: cell * 0.26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              )
            : Text(
                text,
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: cell * 0.34,
                  fontWeight: FontWeight.w900,
                  shadows: const [
                    Shadow(color: Colors.white, blurRadius: 6),
                  ],
                ),
              ),
      ),
    );
  }
}
