import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../core/models/entities.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/glass_header.dart';
import '../../../core/widgets/modern_card.dart';
import '../../../core/widgets/toast_notification.dart';
import '../../settings/application/settings_provider.dart';
import '../application/suppliers_provider.dart';
import 'widgets/add_supplier_dialog.dart';
import 'supplier_ledger_screen.dart';

class SuppliersScreen extends StatefulWidget {
  static const routeName = '/suppliers';

  const SuppliersScreen({super.key});

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  String _searchQuery = '';
  String? _selectedSupplierId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<SuppliersProvider>();
    final isMobile = MediaQuery.of(context).size.width < 900;
    
    final suppliers = provider.suppliers.where((s) {
      if (_searchQuery.isEmpty) return true;
      return s.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (s.phone != null && s.phone!.contains(_searchQuery));
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: TextField(
                      onChanged: (v) => setState(() => _searchQuery = v),
                      style: GoogleFonts.inter(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Search by name or phone...',
                        hintStyle: GoogleFonts.inter(color: theme.colorScheme.onSurface.withOpacity(0.4)),
                        prefixIcon: Icon(LucideIcons.search, size: 18, color: theme.colorScheme.primary),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                _HeaderActionButton(
                  icon: LucideIcons.truck,
                  onTap: () => showDialog(context: context, builder: (context) => const AddSupplierDialog()),
                ),
              ],
            ),
          ),
          Expanded(
            child: isMobile 
              ? _buildMobileList(context, suppliers)
              : _buildDesktopLayout(context, suppliers, provider),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileList(BuildContext context, List<Supplier> suppliers) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: suppliers.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final s = suppliers[index];
        return _SupplierMobileCard(supplier: s);
      },
    );
  }

  Widget _buildDesktopLayout(BuildContext context, List<Supplier> suppliers, SuppliersProvider provider) {
    final theme = Theme.of(context);
    final isLedgerEnabled = context.watch<SettingsProvider>().isSupplierLedgerEnabled;
    final selectedSupplier = _selectedSupplierId != null 
        ? provider.suppliers.cast<Supplier?>().toList().firstWhere((s) => s?.id == _selectedSupplierId, orElse: () => null)
        : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              ModernCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: CustomTextField(
                        label: 'Search',
                        prefixIcon: LucideIcons.search,
                        hint: 'Name or phone...',
                        onChanged: (v) => setState(() => _searchQuery = v),
                      ),
                    ),
                    const Divider(height: 1),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: suppliers.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final supplier = suppliers[index];
                        final isSelected = supplier.id == _selectedSupplierId;
                        return ListTile(
                          selected: isSelected,
                          selectedTileColor: Theme.of(context).colorScheme.primary.withOpacity(0.04),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          leading: CircleAvatar(
                            backgroundColor: isSelected ? theme.primaryColor : theme.scaffoldBackgroundColor,
                            child: Text(supplier.name[0].toUpperCase(), style: TextStyle(color: isSelected ? theme.colorScheme.onPrimary : theme.primaryColor, fontWeight: FontWeight.w600)),
                          ),
                          title: Text(supplier.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                          subtitle: Text(supplier.phone ?? 'No phone', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
                          trailing: const Icon(LucideIcons.chevronRight, size: 16),
                          onTap: () => setState(() => _selectedSupplierId = supplier.id),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (selectedSupplier != null)
          Expanded(
            flex: 3,
            child: Container(
              decoration: BoxDecoration(border: Border(left: BorderSide(color: Theme.of(context).dividerTheme.color!))),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: _SupplierInfoView(supplier: selectedSupplier, isLedgerEnabled: isLedgerEnabled),
              ),
            ),
          )
        else
          Expanded(
            flex: 3,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   Icon(LucideIcons.truck, size: 64, color: Theme.of(context).colorScheme.secondary.withOpacity(0.3)),
                  const SizedBox(height: 16),
                  Text('Select a supplier to view details', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _HeaderActionButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.primary,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}

class _SupplierMobileCard extends StatelessWidget {
  final Supplier supplier;
  const _SupplierMobileCard({required this.supplier});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => _SupplierMobileDetailView(supplier: supplier))),
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                  child: Text(
                    supplier.name[0].toUpperCase(), 
                    style: GoogleFonts.outfit(color: theme.colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        supplier.name,
                        style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        supplier.phone ?? 'No contact',
                        style: GoogleFonts.inter(color: theme.colorScheme.onSurface.withOpacity(0.5), fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Rs ${supplier.totalPurchased.toStringAsFixed(0)}',
                      style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
                    ),
                    if (supplier.currentDue > 0)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.DANGER.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'DUE: Rs ${supplier.currentDue.toStringAsFixed(0)}',
                          style: GoogleFonts.inter(color: AppColors.DANGER, fontWeight: FontWeight.bold, fontSize: 9),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

}

class _SupplierInfoView extends StatelessWidget {
  final Supplier supplier;
  final bool isLedgerEnabled;
  const _SupplierInfoView({required this.supplier, required this.isLedgerEnabled});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 900;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.05),
            borderRadius: BorderRadius.circular(32),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                child: Text(
                  supplier.name[0].toUpperCase(), 
                  style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      supplier.name, 
                      style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Partner since ${DateFormat('MMM yyyy').format(supplier.createdAt)}', 
                      style: GoogleFonts.inter(color: theme.colorScheme.onSurface.withOpacity(0.5), fontSize: 13),
                    ),
                  ],
                ),
              ),
              if (!isMobile) ...[
                IconButton(
                  onPressed: () => showDialog(context: context, builder: (context) => AddSupplierDialog(initialSupplier: supplier)),
                  icon: const Icon(LucideIcons.pencil),
                ),
                IconButton(
                  onPressed: () => _confirmDeleteGlobal(context, supplier),
                  icon: const Icon(LucideIcons.trash2, color: Colors.red),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 32),
        
        Text('Contact Information', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 16),
        _buildContactCard(context, supplier),
        
        const SizedBox(height: 32),
        Text('Procurement Summary', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 16),
        if (isLedgerEnabled) ...[
          _buildLedgerSummary(context, supplier),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SupplierLedgerScreen(supplier: supplier))),
              icon: const Icon(LucideIcons.bookOpen, size: 18),
              label: Text('View Full Ledger', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ] else
          _buildDisabledLedger(context),
        
        if (isMobile) ...[
          const SizedBox(height: 40),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => showDialog(context: context, builder: (context) => AddSupplierDialog(initialSupplier: supplier)),
                  icon: const Icon(LucideIcons.pencil, size: 16),
                  label: const Text('Edit'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _confirmDeleteGlobal(context, supplier),
                  icon: const Icon(LucideIcons.trash2, size: 16),
                  label: const Text('Delete'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildContactCard(BuildContext context, Supplier s) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          _buildContactTile(context, LucideIcons.user, 'Contact Person', s.contactPerson ?? 'Not provided'),
          const Divider(height: 24),
          _buildContactTile(context, LucideIcons.phone, 'Phone', s.phone ?? 'Not provided', onTap: () {}),
          const Divider(height: 24),
          _buildContactTile(context, LucideIcons.mapPin, 'Address', s.address ?? 'Not provided'),
        ],
      ),
    );
  }

  Widget _buildContactTile(BuildContext context, IconData icon, String label, String value, {VoidCallback? onTap}) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: theme.colorScheme.primary.withOpacity(0.05), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 18, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoogleFonts.inter(fontSize: 11, color: theme.colorScheme.onSurface.withOpacity(0.4), fontWeight: FontWeight.bold)),
                Text(value, style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14)),
              ],
            ),
          ),
          if (onTap != null) Icon(LucideIcons.externalLink, size: 14, color: theme.colorScheme.primary.withOpacity(0.3)),
        ],
      ),
    );
  }


  Widget _buildLedgerSummary(BuildContext context, Supplier s) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 600;

    final children = [
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.05),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(LucideIcons.packagePlus, size: 24, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text('Total Purchased', style: GoogleFonts.inter(fontSize: 12, color: theme.colorScheme.onSurface.withOpacity(0.5))),
              Text('Rs ${s.totalPurchased.toStringAsFixed(0)}', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
            ],
          ),
        ),
      ),
      const SizedBox(width: 16, height: 16),
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: (s.currentDue > 0 ? AppColors.DANGER : AppColors.ROYAL_ACCENT).withOpacity(0.05),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(LucideIcons.landmark, size: 24, color: s.currentDue > 0 ? AppColors.DANGER : AppColors.ROYAL_ACCENT),
              const SizedBox(height: 16),
              Text('Current Due', style: GoogleFonts.inter(fontSize: 12, color: theme.colorScheme.onSurface.withOpacity(0.5))),
              Text(
                'Rs ${s.currentDue.toStringAsFixed(0)}', 
                style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: s.currentDue > 0 ? AppColors.DANGER : AppColors.ROYAL_ACCENT),
              ),
            ],
          ),
        ),
      ),
    ];

    return isMobile ? Column(children: children) : Row(children: children);
  }

  Widget _buildDisabledLedger(BuildContext context) {
    return ModernCard(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          children: [
            Icon(LucideIcons.calculator, size: 48, color: Theme.of(context).colorScheme.secondary.withOpacity(0.3)),
            const SizedBox(height: 16),
            Text('Supplier Ledger is Disabled', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text('Financial tracking is currently turned off in Settings.', textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
          ],
        ),
      ),
    );
  }
}

class _SupplierMobileDetailView extends StatelessWidget {
  final Supplier supplier;
  const _SupplierMobileDetailView({required this.supplier});

  @override
  Widget build(BuildContext context) {
    final isLedgerEnabled = context.watch<SettingsProvider>().isSupplierLedgerEnabled;
    return Scaffold(
      appBar: AppBar(title: Text(supplier.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: _SupplierInfoView(supplier: supplier, isLedgerEnabled: isLedgerEnabled),
      ),
    );
  }
}

// Global confirm delete helper since we moved UI
Future<void> _confirmDeleteGlobal(BuildContext context, Supplier supplier) async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Delete Supplier'),
      content: Text('Are you sure you want to permanently remove ${supplier.name}?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.DANGER, foregroundColor: Colors.white),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );

  if (confirm == true) {
    try {
      await context.read<SuppliersProvider>().deleteSupplier(supplier.id!);
      if (context.mounted) {
        Navigator.pop(context); // Pop detail if on mobile
        AppToast.show(context, title: 'Deleted', message: 'Supplier deleted successfully', type: ToastType.success);
      }
    } catch (e) {
      if (context.mounted) AppToast.show(context, title: 'Error', message: 'Failed to delete: $e', type: ToastType.error);
    }
  }
}
