import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../core/models/entities.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_header.dart';
import '../../../core/widgets/modern_card.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/toast_notification.dart';
import '../application/customers_provider.dart';
import '../application/credit_ledger_provider.dart';

import 'package:google_fonts/google_fonts.dart';

class CreditsScreen extends StatefulWidget {
  const CreditsScreen({super.key});

  @override
  State<CreditsScreen> createState() => _CreditsScreenState();
}

class _CreditsScreenState extends State<CreditsScreen> {
  Customer? _selectedCustomer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CustomersProvider>().loadCustomers();
    });
  }

  void _selectCustomer(Customer customer) {
    setState(() => _selectedCustomer = customer);
    context.read<CreditLedgerProvider>().loadLedgers(customer.id!);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomersProvider>();
    final isMobile = MediaQuery.of(context).size.width < 900;
    final filteredDebtors = provider.filteredDebtors;
    final totalCredit = provider.totalOutstandingCredit;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: isMobile 
        ? _buildMobileLayout(context, filteredDebtors, totalCredit, provider)
        : _buildDesktopLayout(context, filteredDebtors, totalCredit, provider),
    );
  }

  Widget _buildMobileLayout(BuildContext context, List<Customer> debtors, double totalCredit, CustomersProvider provider) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          child: _buildTotalSummary(context, totalCredit),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Financial Recovery', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                onChanged: (v) => provider.setSearchQuery(v),
                decoration: InputDecoration(
                  hintText: 'Search debtors by name or phone...',
                  prefixIcon: const Icon(LucideIcons.search, size: 18),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _ModernFilterChip(label: 'All Debtors', isSelected: provider.creditFilter == CreditFilter.all, onTap: () => provider.setCreditFilter(CreditFilter.all)),
                    const SizedBox(width: 8),
                    _ModernFilterChip(label: 'High Priority (>5k)', isSelected: provider.creditFilter == CreditFilter.high, onTap: () => provider.setCreditFilter(CreditFilter.high)),
                    const SizedBox(width: 8),
                    _ModernFilterChip(label: 'Low Priority', isSelected: provider.creditFilter == CreditFilter.low, onTap: () => provider.setCreditFilter(CreditFilter.low)),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: debtors.isEmpty
              ? _buildEmptyState(context)
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  itemCount: debtors.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final c = debtors[index];
                    return _DebtorCard(
                      customer: c,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => _CustomerMobileLedgerScreen(customer: c))),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout(BuildContext context, List<Customer> debtors, double totalCredit, CustomersProvider provider) {
    return Row(
      children: [
        Container(
          width: 400,
          decoration: BoxDecoration(border: Border(right: BorderSide(color: Theme.of(context).dividerColor))),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: _buildTotalSummary(context, totalCredit),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    CustomTextField(hint: 'Search debtors...', prefixIcon: LucideIcons.search, onChanged: (v) => provider.setSearchQuery(v)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _ModernFilterChip(label: 'All', isSelected: provider.creditFilter == CreditFilter.all, onTap: () => provider.setCreditFilter(CreditFilter.all)),
                        const SizedBox(width: 8),
                        _ModernFilterChip(label: 'High (>5k)', isSelected: provider.creditFilter == CreditFilter.high, onTap: () => provider.setCreditFilter(CreditFilter.high)),
                        const SizedBox(width: 8),
                        _ModernFilterChip(label: 'Low', isSelected: provider.creditFilter == CreditFilter.low, onTap: () => provider.setCreditFilter(CreditFilter.low)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              Expanded(
                child: debtors.isEmpty
                    ? _buildEmptyState(context)
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: debtors.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final c = debtors[index];
                          final isSelected = _selectedCustomer?.id == c.id;
                          return ModernCard(
                            onTap: () => _selectCustomer(c),
                            padding: const EdgeInsets.all(16),
                            borderColor: isSelected ? Theme.of(context).primaryColor : null,
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: Theme.of(context).primaryColor.withAlpha(30),
                                  child: Text(c.name[0].toUpperCase(), style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                      Text(c.phone ?? 'No phone', style: Theme.of(context).textTheme.bodySmall),
                                    ],
                                  ),
                                ),
                                Text('Rs ${NumberFormat('#,##0').format(c.currentCredit)}', style: const TextStyle(color: AppColors.DANGER, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _selectedCustomer == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(LucideIcons.bookOpen, size: 64, color: Colors.grey.withValues(alpha: 0.2)),
                      const SizedBox(height: 16),
                      const Text('Select a customer to view ledger', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : _CustomerLedgerView(customer: provider.debtors.firstWhere((c) => c.id == _selectedCustomer!.id, orElse: () => _selectedCustomer!)),
        ),
      ],
    );
  }

  Widget _buildTotalSummary(BuildContext context, double totalCredit) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.DANGER.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.DANGER.withOpacity(0.1)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.DANGER.withOpacity(0.08),
            AppColors.DANGER.withOpacity(0.02),
          ],
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.DANGER.withOpacity(0.15), shape: BoxShape.circle),
            child: const Icon(LucideIcons.alertCircle, color: AppColors.DANGER, size: 24),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Outstanding Collection', style: GoogleFonts.inter(fontSize: 12, color: AppColors.DANGER, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                const SizedBox(height: 4),
                Text('Rs ${NumberFormat('#,##0').format(totalCredit)}', style: GoogleFonts.outfit(fontSize: 28, color: AppColors.DANGER, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.users, size: 48, color: Colors.grey.withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          const Text('No debtors found'),
        ],
      ),
    );
  }
}

class _CustomerMobileLedgerScreen extends StatelessWidget {
  final Customer customer;
  const _CustomerMobileLedgerScreen({required this.customer});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomersProvider>();
    final currentCustomer = provider.debtors.firstWhere((c) => c.id == customer.id, orElse: () => customer);
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(customer.name, style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: _CustomerLedgerView(customer: currentCustomer),
    );
  }
}

class _CustomerLedgerView extends StatelessWidget {
  final Customer customer;

  const _CustomerLedgerView({required this.customer});

  @override
  Widget build(BuildContext context) {
    final ledgerProvider = context.watch<CreditLedgerProvider>();
    final ledgers = ledgerProvider.ledgers;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: theme.dividerColor.withOpacity(0.05)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Current Balance', style: GoogleFonts.inter(fontSize: 12, color: theme.colorScheme.onSurface.withOpacity(0.6))),
                    const SizedBox(height: 4),
                    Text('Rs ${NumberFormat('#,##0.00').format(customer.currentCredit)}', 
                      style: GoogleFonts.outfit(color: AppColors.DANGER, fontSize: 24, fontWeight: FontWeight.bold)
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () => _showPaymentDialog(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.ROYAL_ACCENT,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: Row(
                  children: [
                    const Icon(LucideIcons.plus, size: 18),
                    const SizedBox(width: 8),
                    Text('Payment', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text('Transaction History', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ledgerProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ledgers.isEmpty
                  ? _buildEmptyLedger(context)
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 40),
                      itemCount: ledgers.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final entry = ledgers[index];
                        final isCredit = entry.type == 'CREDIT';
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: theme.dividerColor.withOpacity(0.05)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: (isCredit ? AppColors.DANGER : AppColors.ROYAL_ACCENT).withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isCredit ? LucideIcons.arrowUpRight : LucideIcons.arrowDownLeft,
                                  color: isCredit ? AppColors.DANGER : AppColors.ROYAL_ACCENT,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(isCredit ? 'Credit Sale' : 'Payment Received', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 2),
                                    Text(DateFormat('MMM dd, yyyy • HH:mm').format(entry.createdAt), style: GoogleFonts.inter(fontSize: 11, color: theme.colorScheme.onSurface.withOpacity(0.5))),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${isCredit ? "+" : "-"} Rs ${NumberFormat('#,##0').format(entry.amount)}',
                                    style: GoogleFonts.outfit(
                                      fontWeight: FontWeight.bold,
                                      color: isCredit ? AppColors.DANGER : AppColors.ROYAL_ACCENT,
                                      fontSize: 16,
                                    ),
                                  ),
                                  if (entry.notes != null && entry.notes!.isNotEmpty)
                                    Text(entry.notes!, style: GoogleFonts.inter(fontSize: 10, color: theme.colorScheme.onSurface.withOpacity(0.4))),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildEmptyLedger(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.history, size: 48, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1)),
          const SizedBox(height: 16),
          Text('No ledger entries recorded yet.', style: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4))),
        ],
      ),
    );
  }

  void _showPaymentDialog(BuildContext context) {
    final controller = TextEditingController();
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Receive Payment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(
              controller: controller,
              label: 'Amount Received',
              prefixIcon: LucideIcons.banknote,
              keyboardType: TextInputType.number,
              autofocus: true,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: notesController,
              label: 'Notes (Optional)',
              prefixIcon: LucideIcons.stickyNote,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final amount = double.tryParse(controller.text) ?? 0.0;
              if (amount <= 0) return;

              try {
                await context.read<CreditLedgerProvider>().addPayment(
                  customerId: customer.id!,
                  amount: amount,
                  notes: notesController.text,
                );
                // Refresh customer to get new currentCredit
                if (context.mounted) {
                   await context.read<CustomersProvider>().loadCustomers();
                   Navigator.pop(context);
                   AppToast.show(
                     context,
                     title: 'Payment Recorded',
                     message: 'Payment of Rs ${amount.toStringAsFixed(2)} received.',
                     type: ToastType.success,
                   );
                }
              } catch (e) {
                if (context.mounted) {
                  AppToast.show(
                    context,
                    title: 'Payment Failed',
                    message: e.toString(),
                    type: ToastType.error,
                  );
                }
              }
            },
            child: const Text('Record Payment'),
          ),
        ],
      ),
    );
  }
}
class _ModernFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModernFilterChip({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? theme.colorScheme.primary : theme.dividerColor.withOpacity(0.1)),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            color: isSelected ? Colors.white : theme.colorScheme.onSurface.withOpacity(0.6),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _DebtorCard extends StatelessWidget {
  final Customer customer;
  final VoidCallback onTap;

  const _DebtorCard({required this.customer, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.dividerColor.withOpacity(0.05)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  customer.name[0].toUpperCase(),
                  style: GoogleFonts.outfit(color: theme.colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(customer.name, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 2),
                  Text(customer.phone ?? 'Direct Customer', style: GoogleFonts.inter(fontSize: 12, color: theme.colorScheme.onSurface.withOpacity(0.5))),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Rs ${NumberFormat('#,##0').format(customer.currentCredit)}', 
                  style: GoogleFonts.outfit(color: AppColors.DANGER, fontWeight: FontWeight.bold, fontSize: 16)
                ),
                Text('Outstanding', style: GoogleFonts.inter(fontSize: 10, color: AppColors.DANGER.withOpacity(0.6))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
