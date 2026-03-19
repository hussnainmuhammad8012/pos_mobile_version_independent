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
import '../application/customers_provider.dart';
import 'widgets/add_customer_dialog.dart';

class CustomersScreen extends StatefulWidget {
  static const routeName = '/customers';

  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  String _searchQuery = '';
  String? _selectedCustomerId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<CustomersProvider>();
    final isMobile = MediaQuery.of(context).size.width < 900;
    
    final customers = provider.customers.where((c) {
      if (_searchQuery.isEmpty) return true;
      return c.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (c.phone != null && c.phone!.contains(_searchQuery));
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
                  icon: LucideIcons.userPlus,
                  onTap: () => showDialog(context: context, builder: (context) => const AddCustomerDialog()),
                ),
              ],
            ),
          ),
          Expanded(
            child: isMobile 
              ? _buildMobileList(context, customers)
              : _buildDesktopLayout(context, customers, provider),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileList(BuildContext context, List<Customer> customers) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: customers.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final c = customers[index];
        return _CustomerMobileCard(customer: c);
      },
    );
  }
  Widget _buildDesktopLayout(BuildContext context, List<Customer> customers, CustomersProvider provider) {
    final theme = Theme.of(context);
    final selectedCustomer = _selectedCustomerId != null 
        ? provider.customers.cast<Customer?>().toList().firstWhere((c) => c?.id == _selectedCustomerId, orElse: () => null)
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
                        hint: 'Name, phone or email...',
                        onChanged: (v) => setState(() => _searchQuery = v),
                      ),
                    ),
                    const Divider(height: 1),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: customers.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final customer = customers[index];
                        final isSelected = customer.id == _selectedCustomerId;
                        return ListTile(
                          selected: isSelected,
                          selectedTileColor: Theme.of(context).colorScheme.primary.withOpacity(0.04),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          leading: CircleAvatar(
                            backgroundColor: isSelected ? theme.primaryColor : theme.scaffoldBackgroundColor,
                            child: Text(customer.name[0].toUpperCase(), style: TextStyle(color: isSelected ? theme.colorScheme.onPrimary : theme.primaryColor, fontWeight: FontWeight.w600)),
                          ),
                          title: Text(customer.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                          subtitle: Text(customer.phone ?? 'No phone', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
                          trailing: const Icon(LucideIcons.chevronRight, size: 16),
                          onTap: () => setState(() => _selectedCustomerId = customer.id),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (selectedCustomer != null)
          Expanded(
            flex: 3,
            child: Container(
              decoration: BoxDecoration(border: Border(left: BorderSide(color: Theme.of(context).dividerTheme.color!))),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: _CustomerInfoView(customer: selectedCustomer),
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
                  Icon(LucideIcons.user, size: 64, color: Theme.of(context).colorScheme.secondary.withOpacity(0.3)),
                  const SizedBox(height: 16),
                  Text('Select a customer to view details', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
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

class _CustomerMobileCard extends StatelessWidget {
  final Customer customer;
  const _CustomerMobileCard({required this.customer});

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
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => _CustomerMobileDetailView(customer: customer))),
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                  child: Text(
                    customer.name[0].toUpperCase(), 
                    style: GoogleFonts.outfit(color: theme.colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.name,
                        style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        customer.phone ?? 'No contact',
                        style: GoogleFonts.inter(color: theme.colorScheme.onSurface.withOpacity(0.5), fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Rs ${customer.totalSpent.toStringAsFixed(0)}',
                      style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
                    ),
                    if (customer.currentCredit > 0)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.DANGER.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'DUE: Rs ${customer.currentCredit.toStringAsFixed(0)}',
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

class _CustomerInfoView extends StatelessWidget {
  final Customer customer;
  const _CustomerInfoView({required this.customer});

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
                  customer.name[0].toUpperCase(), 
                  style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer.name, 
                      style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Member since ${DateFormat('MMM yyyy').format(customer.createdAt)}', 
                      style: GoogleFonts.inter(color: theme.colorScheme.onSurface.withOpacity(0.5), fontSize: 13),
                    ),
                  ],
                ),
              ),
              if (!isMobile) ...[
                IconButton(
                  onPressed: () => showDialog(context: context, builder: (context) => AddCustomerDialog(initialCustomer: customer)),
                  icon: const Icon(LucideIcons.pencil),
                ),
                IconButton(
                  onPressed: () => _confirmDeleteGlobal(context, customer),
                  icon: const Icon(LucideIcons.trash2, color: Colors.red),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 32),
        
        Text('Contact Information', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 16),
        _buildContactCard(context, customer),
        
        const SizedBox(height: 32),
        Text('Financial Overview', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 16),
        _buildFinancialSummary(context, customer),
        
        if (customer.creditLimit > 0) ...[
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.amber.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                const Icon(LucideIcons.shieldCheck, size: 20, color: Colors.amber),
                const SizedBox(width: 12),
                Text(
                  'Credit Limit: Rs ${customer.creditLimit.toStringAsFixed(0)}', 
                  style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.amber.shade900),
                ),
              ],
            ),
          ),
        ],
        
        if (isMobile) ...[
          const SizedBox(height: 40),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => showDialog(context: context, builder: (context) => AddCustomerDialog(initialCustomer: customer)),
                  icon: const Icon(LucideIcons.pencil, size: 16),
                  label: const Text('Edit Profile'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _confirmDeleteGlobal(context, customer),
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

  Widget _buildContactCard(BuildContext context, Customer c) {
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
          _buildContactTile(context, LucideIcons.phone, 'Phone', c.phone ?? 'Not provided', onTap: () {}),
          const Divider(height: 24),
          _buildContactTile(context, LucideIcons.messageCircle, 'WhatsApp', c.whatsappNumber ?? 'Not provided', onTap: () {}),
          const Divider(height: 24),
          _buildContactTile(context, LucideIcons.mapPin, 'Address', c.address ?? 'Not provided'),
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


  Widget _buildFinancialSummary(BuildContext context, Customer c) {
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
              Icon(LucideIcons.trendingUp, size: 24, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text('Total Spent', style: GoogleFonts.inter(fontSize: 12, color: theme.colorScheme.onSurface.withOpacity(0.5))),
              Text('Rs ${c.totalSpent.toStringAsFixed(0)}', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
            ],
          ),
        ),
      ),
      const SizedBox(width: 16, height: 16),
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: (c.currentCredit > 0 ? AppColors.DANGER : AppColors.ROYAL_ACCENT).withOpacity(0.05),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(LucideIcons.creditCard, size: 24, color: c.currentCredit > 0 ? AppColors.DANGER : AppColors.ROYAL_ACCENT),
              const SizedBox(height: 16),
              Text('Current Credit', style: GoogleFonts.inter(fontSize: 12, color: theme.colorScheme.onSurface.withOpacity(0.5))),
              Text(
                'Rs ${c.currentCredit.toStringAsFixed(0)}', 
                style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: c.currentCredit > 0 ? AppColors.DANGER : AppColors.ROYAL_ACCENT),
              ),
            ],
          ),
        ),
      ),
    ];

    return isMobile ? Column(children: children) : Row(children: children);
  }
}

class _CustomerMobileDetailView extends StatelessWidget {
  final Customer customer;
  const _CustomerMobileDetailView({required this.customer});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(customer.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: _CustomerInfoView(customer: customer),
      ),
    );
  }
}

Future<void> _confirmDeleteGlobal(BuildContext context, Customer customer) async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Delete Customer'),
      content: Text('Are you sure you want to permanently remove ${customer.name}?'),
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
      await context.read<CustomersProvider>().deleteCustomer(customer.id!);
      if (context.mounted) {
        if (MediaQuery.of(context).size.width < 900) {
          Navigator.pop(context); // Pop detail if on mobile
        }
        AppToast.show(context, title: 'Deleted', message: 'Customer deleted successfully', type: ToastType.success);
      }
    } catch (e) {
      if (context.mounted) AppToast.show(context, title: 'Error', message: 'Failed to delete: $e', type: ToastType.error);
    }
  }
}
