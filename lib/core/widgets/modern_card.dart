import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

class ModernCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final String? title;
  final Widget? trailing;
  final MainAxisSize mainAxisSize;
  final VoidCallback? onTap;
  final Color? borderColor;
  final Color? backgroundColor;
  final double? width;
  final double? height;

  const ModernCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24.0),
    this.margin,
    this.title,
    this.trailing,
    this.mainAxisSize = MainAxisSize.min,
    this.onTap,
    this.borderColor,
    this.backgroundColor,
    this.width,
    this.height,
  });

  @override
  State<ModernCard> createState() => _ModernCardState();
}

class _ModernCardState extends State<ModernCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.primaryColor;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        margin: widget.margin,
        width: widget.width,
        height: widget.height,
        transform: Matrix4.identity()..scale(_isHovered && widget.onTap != null ? 1.01 : 1.0),
        transformAlignment: Alignment.center,
        decoration: BoxDecoration(
          color: widget.backgroundColor ?? theme.cardTheme.color,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: widget.borderColor ?? (_isHovered && widget.onTap != null
                ? primaryColor.withOpacity(0.3)
                : theme.dividerColor.withOpacity(0.05)),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.04),
              blurRadius: _isHovered && widget.onTap != null ? 30 : 20,
              offset: Offset(0, _isHovered && widget.onTap != null ? 12 : 6),
            ),
          ],
        ),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          splashColor: primaryColor.withOpacity(0.05),
          highlightColor: Colors.transparent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: widget.mainAxisSize,
            children: [
              if (widget.title != null || widget.trailing != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (widget.title != null)
                        Text(
                          widget.title!,
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      if (widget.trailing != null) widget.trailing!,
                    ],
                  ),
                ),
              if (widget.mainAxisSize == MainAxisSize.max)
                Expanded(
                  child: Padding(
                    padding: widget.padding,
                    child: widget.child,
                  ),
                )
              else
                Padding(
                  padding: widget.padding,
                  child: widget.child,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
