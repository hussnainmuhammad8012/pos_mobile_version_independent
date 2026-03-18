import 'package:flutter/material.dart';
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

    return Column(
      children: [
        GlassHeader(
          title: 'Suppliers',
          subtitle: 'Manage inventory sources and payments',
          actions: [
            ElevatedButton.icon(
              onPressed: () => showDialog(context: context, builder: (context) => const AddSupplierDialog()),
              icon: const Icon(LucideIcons.truck),
              label: const Text('Add Supplier'),
            ),
          ],
        ),
        Expanded(
          child: isMobile 
            ? _buildMobileList(context, suppliers)
            : _buildDesktopLayout(context, suppliers, provider),
        ),
      ],
    );
  }

  Widget _buildMobileList(BuildContext context, List<Supplier> suppliers) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CustomTextField(
          label: 'Search',
          prefixIcon: LucideIcons.search,
          hint: 'Name or phone...',
          onChanged: (v) => setState(() => _searchQuery = v),
        ),
        const SizedBox(height: 16),
        ...suppliers.map((s) => ModernCard(
          margin: const EdgeInsets.only(bottom: 12),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => _SupplierMobileDetailView(supplier: s))),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
              child: Text(s.name[0].toUpperCase(), style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold)),
            ),
            title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(s.phone ?? 'No phone'),
            trailing: const Icon(LucideIcons.chevronRight, size: 18),
          ),
        )),
      ],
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

class _SupplierInfoView extends StatelessWidget {
  final Supplier supplier;
  final bool isLedgerEnabled;
  const _SupplierInfoView({required this.supplier, required this.isLedgerEnabled});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: theme.primaryColor.withOpacity(0.1),
              child: Text(supplier.name[0].toUpperCase(), style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: theme.primaryColor)),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(supplier.name, style: Theme.of(context).textTheme.displayMedium),
                  const SizedBox(height: 4),
                  Text('Added ${supplier.createdAt.toString().split(' ')[0]}', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
                ],
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => showDialog(context: context, builder: (context) => AddSupplierDialog(initialSupplier: supplier)),
              icon: const Icon(LucideIcons.edit3, size: 16),
              label: const Text('Edit'),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: () => _confirmDeleteGlobal(context, supplier),
              icon: const Icon(LucideIcons.trash2, size: 16),
              label: const Text('Delete'),
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.DANGER),
            ),
          ],
        ),
        const SizedBox(height: 32),
        _buildContactRow(context, supplier),
        const SizedBox(height: 24),
        if (isLedgerEnabled) ...[
          _buildLedgerSummary(context, supplier),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SupplierLedgerScreen(supplier: supplier))),
              icon: const Icon(LucideIcons.bookOpen),
              label: const Text('View Detailed Ledger & Record Payment'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                foregroundColor: theme.colorScheme.onSurface,
                elevation: 0,
              ),
            ),
          ),
        ] else
          _buildDisabledLedger(context),
      ],
    );
  }

  Widget _buildContactRow(BuildContext context, Supplier s) {
    return Row(
      children: [
        Expanded(child: _buildContactInfo(context, LucideIcons.user, 'Contact', s.contactPerson ?? 'N/A')),
        Expanded(child: _buildContactInfo(context, LucideIcons.phone, 'Phone', s.phone ?? 'N/A')),
        Expanded(child: _buildContactInfo(context, LucideIcons.mapPin, 'Address', s.address ?? 'N/A')),
      ],
    );
  }

  Widget _buildContactInfo(BuildContext context, IconData icon, String label, String value) {
    if (value == 'N/A' || value.isEmpty) return const SizedBox.shrink();
    return Row(
      children: [
        Icon(icon, size: 16, color: Theme.of(context).colorScheme.secondary),
        const SizedBox(width: 8),
        Expanded(child: Text(value, style: TextStyle(color: Theme.of(context).colorScheme.secondary), overflow: TextOverflow.ellipsis)),
      ],
    );
  }

  Widget _buildLedgerSummary(BuildContext context, Supplier s) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: ModernCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(LucideIcons.packagePlus, size: 16, color: theme.primaryColor),
                    const SizedBox(width: 8),
                    Text('Total Purchased', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.secondary)),
                  ],
                ),
                const SizedBox(height: 12),
                Text('Rs ${s.totalPurchased.toStringAsFixed(2)}', style: Theme.of(context).textTheme.displaySmall?.copyWith(color: theme.primaryColor, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ModernCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(LucideIcons.landmark, size: 16, color: s.currentDue > 0 ? AppColors.DANGER : Colors.green),
                    const SizedBox(width: 8),
                    Text('Current Due', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.secondary)),
                  ],
                ),
                const SizedBox(height: 12),
                Text('Rs ${s.currentDue.toStringAsFixed(2)}', style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700, color: s.currentDue > 0 ? AppColors.DANGER : Colors.green)),
              ],
            ),
          ),
        ),
      ],
    );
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
