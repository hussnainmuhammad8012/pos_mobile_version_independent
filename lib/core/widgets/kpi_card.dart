import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../theme/app_theme.dart';

class KpiCard extends StatefulWidget {
  final String title;
  final String value;
  final IconData icon;
  final String? trend;
  final bool isTrendPositive;
  final bool isPrimary;
  final Color? accentColor;
  final Color? softBackground;

  const KpiCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.trend,
    this.isTrendPositive = true,
    this.isPrimary = false,
    this.accentColor,
    this.softBackground,
  });

  @override
  State<KpiCard> createState() => _KpiCardState();
}

class _KpiCardState extends State<KpiCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final primaryColor = theme.primaryColor;
    final primaryAccent = widget.accentColor ?? (widget.isPrimary ? Colors.white : primaryColor);
    
    final backgroundColor = widget.isPrimary 
        ? null 
        : (widget.softBackground ?? theme.cardTheme.color);
    
    final textColor = widget.isPrimary ? Colors.white : theme.textTheme.displayMedium?.color;
    final secondaryColor = widget.isPrimary ? Colors.white.withOpacity(0.8) : theme.colorScheme.onSurface.withOpacity(0.6);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        transform: Matrix4.identity()..scale(_isHovered ? 1.02 : 1.0),
        transformAlignment: Alignment.center,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          gradient: widget.isPrimary
              ? LinearGradient(
                  colors: [primaryColor, primaryColor.withOpacity(0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          boxShadow: [
            BoxShadow(
              color: (widget.isPrimary ? primaryColor : Colors.black).withOpacity(isDark ? 0.3 : 0.05),
              blurRadius: _isHovered ? 30 : 15,
              offset: Offset(0, _isHovered ? 12 : 6),
            ),
          ],
          border: Border.all(
            color: _isHovered 
                ? primaryAccent.withOpacity(0.3)
                : theme.dividerColor.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: widget.isPrimary 
                          ? Colors.white.withOpacity(0.15) 
                          : (widget.accentColor ?? primaryColor).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      widget.icon,
                      size: 20,
                      color: widget.isPrimary ? Colors.white : (widget.accentColor ?? primaryColor),
                    ),
                  ),
                  if (widget.trend != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: (widget.isTrendPositive ? AppColors.SUCCESS : AppColors.DANGER).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            widget.isTrendPositive ? LucideIcons.trendingUp : LucideIcons.trendingDown,
                            size: 10,
                            color: widget.isTrendPositive ? AppColors.SUCCESS : AppColors.DANGER,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.trend!,
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: widget.isTrendPositive ? AppColors.SUCCESS : AppColors.DANGER,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                widget.title,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: secondaryColor,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  widget.value,
                  style: GoogleFonts.outfit(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
