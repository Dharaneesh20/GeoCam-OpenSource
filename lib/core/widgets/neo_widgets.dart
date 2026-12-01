import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocam/core/theme/neo_theme.dart';

/// Smooth rectangular slide + fade page route for Neo-Brutalist navigation.
class NeoPageRoute<T> extends PageRouteBuilder<T> {
  NeoPageRoute({required WidgetBuilder builder, super.settings})
    : super(
        pageBuilder: (context, animation, secondaryAnimation) =>
            builder(context),
        transitionDuration: const Duration(milliseconds: 240),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.05, 0),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      );
}

enum NeoButtonVariant { primary, secondary, highlight, surface, danger }

/// Rectangular Neo-Brutalist button with thick border, hard shadow, and press animation.
class NeoButton extends StatefulWidget {
  const NeoButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = NeoButtonVariant.primary,
    this.isExpanded = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final NeoButtonVariant variant;
  final bool isExpanded;
  final EdgeInsetsGeometry padding;

  @override
  State<NeoButton> createState() => _NeoButtonState();
}

class _NeoButtonState extends State<NeoButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final enabled = widget.onPressed != null;

    final Color bg;
    final Color fg;
    switch (widget.variant) {
      case NeoButtonVariant.primary:
        bg = NeoColors.black;
        fg = NeoColors.white;
      case NeoButtonVariant.secondary:
        bg = neo.secondaryAccent;
        fg = NeoColors.white;
      case NeoButtonVariant.highlight:
        bg = neo.accent;
        fg = NeoColors.black;
      case NeoButtonVariant.surface:
        bg = neo.surface;
        fg = neo.textPrimary;
      case NeoButtonVariant.danger:
        bg = neo.error;
        fg = NeoColors.white;
    }

    final offset = _pressed && enabled ? Offset.zero : neo.shadowOffset;
    final translate = _pressed && enabled
        ? Offset(neo.shadowOffset.dx, neo.shadowOffset.dy)
        : Offset.zero;

    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      onTap: enabled
          ? () {
              HapticFeedback.selectionClick();
              widget.onPressed?.call();
            }
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(translate.dx, translate.dy, 0),
        width: widget.isExpanded ? double.infinity : null,
        padding: widget.padding,
        decoration: BoxDecoration(
          color: enabled ? bg : neo.surfaceAlt,
          border: Border.all(
            color: enabled ? neo.border : neo.textSecondary,
            width: neo.borderWidth,
          ),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: neo.shadowColor,
                    offset: offset,
                    blurRadius: 0,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: widget.isExpanded ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.icon != null) ...[
              Icon(
                widget.icon,
                size: 18,
                color: enabled ? fg : neo.textSecondary,
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                widget.label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: NeoTypography.label(
                  enabled ? fg : neo.textSecondary,
                  size: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Square Neo-Brutalist icon button with press translation and hard shadow.
class NeoIconButton extends StatefulWidget {
  const NeoIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.backgroundColor,
    this.iconColor,
    this.borderColor,
    this.size = 44,
    this.iconSize = 20,
    this.withShadow = true,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? borderColor;
  final double size;
  final double iconSize;
  final bool withShadow;

  @override
  State<NeoIconButton> createState() => _NeoIconButtonState();
}

class _NeoIconButtonState extends State<NeoIconButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final enabled = widget.onPressed != null;
    final bg = widget.backgroundColor ?? neo.surface;
    final fg = widget.iconColor ?? neo.textPrimary;
    final border = widget.borderColor ?? neo.border;

    final shadowOffset = widget.withShadow && !_pressed && enabled
        ? const Offset(3, 3)
        : Offset.zero;
    final translate = widget.withShadow && _pressed && enabled
        ? const Offset(3, 3)
        : Offset.zero;

    Widget button = GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      onTap: enabled
          ? () {
              HapticFeedback.selectionClick();
              widget.onPressed?.call();
            }
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        transform: Matrix4.translationValues(translate.dx, translate.dy, 0),
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: enabled ? bg : neo.surfaceAlt,
          border: Border.all(
            color: enabled ? border : neo.textSecondary,
            width: neo.borderWidth,
          ),
          boxShadow: widget.withShadow && enabled
              ? [
                  BoxShadow(
                    color: neo.shadowColor,
                    offset: shadowOffset,
                    blurRadius: 0,
                  ),
                ]
              : null,
        ),
        child: Icon(
          widget.icon,
          size: widget.iconSize,
          color: enabled ? fg : neo.textSecondary,
        ),
      ),
    );

    if (widget.tooltip != null) {
      button = Tooltip(message: widget.tooltip!, child: button);
    }
    return button;
  }
}

/// Rectangular Neo-Brutalist container card.
class NeoCard extends StatelessWidget {
  const NeoCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.color,
    this.borderColor,
    this.withShadow = true,
    this.shadowOffset = const Offset(4, 4),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final bool withShadow;
  final Offset shadowOffset;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Container(
      padding: padding,
      decoration: neo.boxDecoration(
        color: color ?? neo.surface,
        borderColor: borderColor ?? neo.border,
        withShadow: withShadow,
        shadowOffset: shadowOffset,
      ),
      child: child,
    );
  }
}

/// Compact Neo-Brutalist status badge with color indicator and bold label.
class NeoStatusBadge extends StatelessWidget {
  const NeoStatusBadge({
    super.key,
    required this.label,
    required this.indicatorColor,
    this.backgroundColor,
    this.textColor,
    this.icon,
    this.onTap,
    this.onLongPress,
  });

  final String label;
  final Color indicatorColor;
  final Color? backgroundColor;
  final Color? textColor;
  final IconData? icon;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final bg = backgroundColor ?? neo.surface;
    final fg = textColor ?? neo.textPrimary;

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(color: neo.border, width: neo.borderWidth),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null)
              Icon(icon, size: 13, color: indicatorColor)
            else
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: indicatorColor,
                  border: Border.all(color: neo.border, width: 1),
                ),
              ),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: NeoTypography.mono(fg, size: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bold uppercase section header with geometric accent square.
class NeoSectionHeader extends StatelessWidget {
  const NeoSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.accentColor,
  });

  final String title;
  final String? subtitle;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: accentColor ?? neo.accent,
              border: Border.all(color: neo.border, width: 2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  style: NeoTypography.label(neo.textPrimary, size: 13),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: NeoTypography.body(neo.textSecondary, size: 12),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Rectangular settings row supporting switches, values, or tap actions.
class NeoSettingsTile extends StatelessWidget {
  const NeoSettingsTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.showDivider = true,
  });

  final String title;
  final String? subtitle;
  final IconData? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          border: showDivider
              ? Border(
                  bottom: BorderSide(color: neo.border, width: 1.5),
                )
              : null,
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: neo.surfaceAlt,
                  border: Border.all(color: neo.border, width: 1.5),
                ),
                child: Icon(leading, size: 17, color: neo.textPrimary),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: NeoTypography.body(
                      neo.textPrimary,
                      size: 14,
                    ).copyWith(fontWeight: FontWeight.w700),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: NeoTypography.body(neo.textSecondary, size: 12),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 10),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Sharp square toggle switch fitting the Neo-Brutalist design system.
class NeoSwitch extends StatelessWidget {
  const NeoSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onChanged(!value);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        width: 50,
        height: 28,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value ? neo.accent : neo.surfaceAlt,
          border: Border.all(color: neo.border, width: 2),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: value ? NeoColors.black : neo.textPrimary,
              border: Border.all(color: neo.border, width: 1.5),
            ),
          ),
        ),
      ),
    );
  }
}
