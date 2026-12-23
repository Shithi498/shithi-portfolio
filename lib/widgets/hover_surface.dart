import 'package:flutter/material.dart';
import '../core/colors.dart';

/// Shared pointer and keyboard emphasis for portfolio panels.
class HoverSurface extends StatefulWidget {
  const HoverSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.color = AppColors.surface,
    this.radius = 16,
    this.onEmphasisChanged,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color color;
  final double radius;
  final ValueChanged<bool>? onEmphasisChanged;

  @override
  State<HoverSurface> createState() => _HoverSurfaceState();
}

class _HoverSurfaceState extends State<HoverSurface> {
  bool _hovered = false;
  bool _focusVisible = false;

  void _setEmphasis({bool? hovered, bool? focusVisible}) {
    final before = _hovered || _focusVisible;
    setState(() {
      _hovered = hovered ?? _hovered;
      _focusVisible = focusVisible ?? _focusVisible;
    });
    final after = _hovered || _focusVisible;
    if (before != after) widget.onEmphasisChanged?.call(after);
  }

  @override
  Widget build(BuildContext context) {
    final active = _hovered || _focusVisible;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return MouseRegion(
      onEnter: (_) => _setEmphasis(hovered: true),
      onExit: (_) => _setEmphasis(hovered: false),
      child: FocusableActionDetector(
        onShowFocusHighlight: (value) => _setEmphasis(focusVisible: value),
        child: AnimatedContainer(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 220),
          curve: const Cubic(0.22, 1, 0.36, 1),
          transform: Matrix4.translationValues(
            0,
            active && !reduceMotion ? -4 : 0,
            0,
          ),
          padding: widget.padding,
          decoration: BoxDecoration(
            color: active ? AppColors.elevatedSurface : widget.color,
            borderRadius: BorderRadius.circular(widget.radius),
            border: Border.all(
              color: active
                  ? AppColors.primary.withValues(alpha: 0.55)
                  : AppColors.border,
            ),
            boxShadow: active
                ? [
                    const BoxShadow(
                      color: Color(0x73000000),
                      blurRadius: 30,
                      spreadRadius: -12,
                      offset: Offset(0, 14),
                    ),
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.22),
                      spreadRadius: 1,
                    ),
                  ]
                : const [],
          ),
          child: Material(type: MaterialType.transparency, child: widget.child),
        ),
      ),
    );
  }
}
