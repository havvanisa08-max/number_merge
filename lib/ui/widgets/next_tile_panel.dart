import 'package:flutter/material.dart';

import '../locale.dart';
import '../theme.dart';
import 'tile_view.dart';

/// Tahtanın altındaki kartlar: Sıradaki blok, ardından gelen blok ve Cep.
class NextTilePanel extends StatelessWidget {
  final int current;
  final int next;
  final int? held;
  final bool holdEnabled;
  final VoidCallback onHold;
  final double width;

  const NextTilePanel({
    super.key,
    required this.current,
    required this.next,
    required this.held,
    required this.holdEnabled,
    required this.onHold,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    final unit = width / 6.2;
    final l10n = context.l10n;
    return SizedBox(
      width: width,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            flex: 3,
            child: _Card(
              label: l10n.panelThen,
              child: _SwitchingTile(value: next, size: unit * 0.95),
            ),
          ),
          SizedBox(width: unit * 0.25),
          Expanded(
            flex: 4,
            child: _Card(
              label: l10n.panelNext,
              emphasized: true,
              child: _SwitchingTile(value: current, size: unit * 1.45),
            ),
          ),
          SizedBox(width: unit * 0.25),
          Expanded(
            flex: 3,
            child: _Card(
              key: const ValueKey('hold-card'),
              label: l10n.panelHold,
              onTap: holdEnabled ? onHold : null,
              dimmed: !holdEnabled,
              child: held == null
                  ? _EmptyPocket(size: unit * 0.95)
                  : _SwitchingTile(value: held!, size: unit * 0.95),
            ),
          ),
        ],
      ),
    );
  }
}

class _SwitchingTile extends StatelessWidget {
  final int value;
  final double size;
  const _SwitchingTile({required this.value, required this.size});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      switchInCurve: Curves.easeOutBack,
      transitionBuilder: (child, anim) =>
          ScaleTransition(scale: anim, child: child),
      child: TileFace(key: ValueKey(value), value: value, size: size),
    );
  }
}

class _EmptyPocket extends StatelessWidget {
  final double size;
  const _EmptyPocket({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.slot,
        borderRadius: BorderRadius.circular(size * 0.22),
        border: Border.all(color: AppColors.board, width: 2),
      ),
      child: Icon(
        Icons.swap_vert_rounded,
        color: AppColors.inkSoft,
        size: size * 0.45,
      ),
    );
  }
}

class _Card extends StatefulWidget {
  final String label;
  final Widget child;
  final bool emphasized;
  final bool dimmed;
  final VoidCallback? onTap;

  const _Card({
    super.key,
    required this.label,
    required this.child,
    this.emphasized = false,
    this.dimmed = false,
    this.onTap,
  });

  @override
  State<_Card> createState() => _CardState();
}

class _CardState extends State<_Card> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final tappable = widget.onTap != null;
    return GestureDetector(
      onTapDown: tappable ? (_) => setState(() => _pressed = true) : null,
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1,
        duration: const Duration(milliseconds: 90),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: widget.dimmed ? 0.55 : 1,
          child: Container(
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 12),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(22),
              boxShadow: softShadow,
              border: widget.emphasized
                  ? Border.all(color: AppColors.accent, width: 2.5)
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                    color: widget.emphasized
                        ? AppColors.accentDark
                        : AppColors.inkSoft,
                  ),
                ),
                const SizedBox(height: 8),
                widget.child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
