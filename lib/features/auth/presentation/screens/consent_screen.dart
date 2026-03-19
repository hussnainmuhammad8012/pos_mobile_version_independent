import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/modern_card.dart';
import '../../application/auth_provider.dart';

class ConsentScreen extends StatefulWidget {
  const ConsentScreen({super.key});

  @override
  State<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends State<ConsentScreen> {
  bool _accepted = false;
  int _activeTab = 0; // 0: License, 1: Installation Guide

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isMobile = MediaQuery.of(context).size.width < 850;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0E14) : const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          // Background subtle pattern or glow
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                color: AppColors.ROYAL_ACCENT.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ModernCard(
                width: isMobile ? double.infinity : 800,
                height: isMobile ? null : 700,
                padding: EdgeInsets.zero,
                child: IntrinsicHeight(
                  child: isMobile 
                    ? _buildMobileLayout(context, theme, isDark)
                    : _buildDesktopLayout(context, theme, isDark),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context, ThemeData theme, bool isDark) {
    return Column(
      children: [
        _buildHeader(theme, isDark, isMobile: true),
        Padding(
          padding: const EdgeInsets.all(24),
          child: _buildMainContent(context, theme, isDark),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout(BuildContext context, ThemeData theme, bool isDark) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Left side Branding
        Container(
          width: 320,
          decoration: BoxDecoration(
            color: AppColors.ROYAL_BRAND.withOpacity(isDark ? 0.3 : 0.05),
            border: Border(right: BorderSide(color: theme.dividerColor.withOpacity(0.05))),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 60),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.ROYAL_ACCENT, AppColors.ROYAL_ACCENT.withOpacity(0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(color: AppColors.ROYAL_ACCENT.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8)),
                  ],
                ),
                child: const Icon(LucideIcons.shieldCheck, color: Colors.white, size: 48),
              ),
              const SizedBox(height: 32),
              Text(
                'RaiRoyalsCode',
                style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
              ),
              const SizedBox(height: 8),
              Text(
                'SOFTWARE LICENSING',
                style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2, color: theme.colorScheme.onSurface.withOpacity(0.4)),
              ),
              const Spacer(),
              _buildSupportSection(theme, isDark),
            ],
          ),
        ),
        // Right side Content
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(48),
            child: _buildMainContent(context, theme, isDark),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(ThemeData theme, bool isDark, {required bool isMobile}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.ROYAL_BRAND.withOpacity(isDark ? 0.3 : 0.05),
        border: Border(bottom: BorderSide(color: theme.dividerColor.withOpacity(0.05))),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.ROYAL_ACCENT, borderRadius: BorderRadius.circular(12)),
            child: const Icon(LucideIcons.shieldCheck, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('RaiRoyalsCode', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
              Text('Software Licensing', style: GoogleFonts.inter(fontSize: 12, color: theme.colorScheme.onSurface.withOpacity(0.5))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(BuildContext context, ThemeData theme, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Agreement & Terms',
          style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Please read and accept the following terms to proceed.',
          style: GoogleFonts.inter(color: theme.colorScheme.onSurface.withOpacity(0.5), fontSize: 14),
        ),
        const SizedBox(height: 32),
        // Tabs
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: theme.colorScheme.onSurface.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              _buildTabItem('License & Terms', 0),
              _buildTabItem('Installation Steps', 1),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // Content Area
        Expanded(
          flex: 0,
          child: Container(
            constraints: const BoxConstraints(minHeight: 300),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withOpacity(0.02) : Colors.black.withOpacity(0.02),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: theme.dividerColor.withOpacity(0.05)),
            ),
            child: SingleChildScrollView(
              child: _activeTab == 0 ? _buildLicenseContent(theme) : _buildInstallationSteps(theme),
            ),
          ),
        ),
        const SizedBox(height: 32),
        // Checkbox row
        InkWell(
          onTap: () => setState(() => _accepted = !_accepted),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 24, width: 24,
                  decoration: BoxDecoration(
                    color: _accepted ? AppColors.ROYAL_BRAND : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _accepted ? AppColors.ROYAL_BRAND : theme.colorScheme.onSurface.withOpacity(0.2), width: 2),
                  ),
                  child: _accepted ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'I have read and agree to the License of Usage and User Consent.',
                    style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500, color: theme.colorScheme.onSurface.withOpacity(0.8)),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        // Action Button
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _accepted ? () => context.read<AuthProvider>().acceptTerms() : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.ROYAL_BRAND,
              foregroundColor: Colors.white,
              elevation: _accepted ? 8 : 0,
              shadowColor: AppColors.ROYAL_BRAND.withOpacity(0.4),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              disabledBackgroundColor: theme.colorScheme.onSurface.withOpacity(0.1),
            ),
            child: Text('Continue to Activation', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _buildTabItem(String label, int index) {
    final bool isActive = _activeTab == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _activeTab = index),
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? Theme.of(context).cardColor : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isActive ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))] : [],
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
              color: isActive ? AppColors.ROYAL_BRAND : Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSupportSection(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Support Details', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1, color: theme.colorScheme.onSurface.withOpacity(0.4))),
          const SizedBox(height: 12),
          const Text('Hussnain Muhammad', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 4),
          const Text('03258012402', style: TextStyle(color: AppColors.ROYAL_ACCENT, fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildLicenseContent(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('License of Usage'),
        const SizedBox(height: 16),
        _buildTermItem('1. Grant of License', 'RaiRoyalsCode grants you a non-exclusive, non-transferable license to use this software on a single computer system.'),
        _buildTermItem('2. Registration', 'This software must be activated using a valid license key provided by RaiRoyalsCode. Attempting to bypass activation is a violation.'),
        _buildTermItem('3. Restrictions', 'You may not modify, reverse engineer, or decompile the software or distribute copies to third parties.'),
        _buildTermItem('4. Support', 'Official support is provided only to registered users via the contact details listed on this screen.'),
        _buildTermItem('5. Updates', 'Remote updates and cloud features require an active internet connection for verification.'),
      ],
    );
  }

  Widget _buildInstallationSteps(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Installation Guide'),
        const SizedBox(height: 16),
        _buildStepItem(1, 'Extract the Release folder to a stable location (e.g., C:\\POS_System).'),
        _buildStepItem(2, 'Ensure "Visual C++ Redistributable" is installed on the machine.'),
        _buildStepItem(3, 'Run the executable file within the folder to start.'),
        _buildStepItem(4, 'Contact support for the unique Activation Key for this PC.'),
        _buildStepItem(5, 'Ensure internet access during the first activation step.'),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.ROYAL_ACCENT));
  }

  Widget _buildTermItem(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 4),
          Text(content, style: GoogleFonts.inter(fontSize: 13, height: 1.5, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7))),
        ],
      ),
    );
  }

  Widget _buildStepItem(int step, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: AppColors.ROYAL_ACCENT.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: Text('$step', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.ROYAL_ACCENT, fontSize: 12)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(content, style: GoogleFonts.inter(fontSize: 13, height: 1.5, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)))),
        ],
      ),
    );
  }
}
