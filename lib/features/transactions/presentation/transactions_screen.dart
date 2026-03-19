import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../settings/application/settings_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/badge_widget.dart';
import '../../../core/widgets/glass_header.dart';
import '../../../core/widgets/modern_card.dart';
import '../../../core/widgets/app_dropdown.dart';
import '../application/transactions_provider.dart';
import 'transaction_details_screen.dart';

class TransactionsScreen extends StatelessWidget {
  static const routeName = '/transactions';

  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;
    
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Consumer<TransactionsProvider>(
        builder: (context, provider, child) {
          return ListView(
            padding: EdgeInsets.fromLTRB(
              isMobile ? 20 : 24,
              isMobile ? 24 : 24,
              isMobile ? 20 : 24,
              100,
            ),
            children: [
              _buildFilters(context, provider, isMobile),
              const SizedBox(height: 24),
              if (provider.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (provider.transactions.isEmpty)
                _buildEmptyState(context)
              else
                isMobile 
                  ? _buildTransactionsList(context, provider)
                  : _buildTransactionsTable(context, provider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilters(BuildContext context, TransactionsProvider provider, bool isMobile) {
    final theme = Theme.of(context);
    
    Widget filterRow = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _ModernFilterChip(
            label: 'Today',
            isSelected: provider.currentFilter == TransactionFilter.today,
            onTap: () => provider.setFilter(TransactionFilter.today),
          ),
          const SizedBox(width: 8),
          _ModernFilterChip(
            label: 'Last 7 Days',
            isSelected: provider.currentFilter == TransactionFilter.last7Days,
            onTap: () => provider.setFilter(TransactionFilter.last7Days),
          ),
          const SizedBox(width: 8),
          _ModernFilterChip(
            label: 'Last 30 Days',
            isSelected: provider.currentFilter == TransactionFilter.lastMonth,
            onTap: () => provider.setFilter(TransactionFilter.lastMonth),
          ),
          const SizedBox(width: 8),
          _ModernFilterChip(
            label: provider.currentFilter == TransactionFilter.custom && provider.customRange != null
                ? '${DateFormat('MMM dd').format(provider.customRange!.start)} - ${DateFormat('MMM dd').format(provider.customRange!.end)}'
                : 'Custom Range',
            isSelected: provider.currentFilter == TransactionFilter.custom,
            onTap: () async {
              final range = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (range != null) {
                provider.setFilter(TransactionFilter.custom, range: range);
              }
            },
          ),
        ],
      ),
    );

    if (isMobile) {
      return Column(
        children: [
          filterRow,
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Consumer<SettingsProvider>(
                  builder: (context, settings, _) {
                    final methods = ['ALL', ...settings.paymentMethods];
                    return AppDropdown<String>(
                      value: provider.selectedPaymentMethod ?? 'ALL',
                      items: methods.map((m) => AppDropdownItem<String>(
                        value: m,
                        label: m,
                        icon: LucideIcons.filter,
                      )).toList(),
                      onChanged: (v) => provider.setPaymentMethodFilter(v),
                      hint: 'Filter by Payment',
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      );
    }

    return ModernCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(child: filterRow),
          const SizedBox(width: 16),
          SizedBox(
            width: 200,
            child: Consumer<SettingsProvider>(
              builder: (context, settings, _) {
                final methods = ['ALL', ...settings.paymentMethods];
                return AppDropdown<String>(
                  value: provider.selectedPaymentMethod ?? 'ALL',
                  items: methods.map((m) => AppDropdownItem<String>(
                    value: m,
                    label: m,
                    icon: LucideIcons.filter,
                  )).toList(),
                  onChanged: (v) => provider.setPaymentMethodFilter(v),
                  hint: 'Filter by Payment',
                );
              },
            ),
          ),
          const SizedBox(width: 16),
          Text(
            '${provider.transactions.length} Transactions Found',
            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsList(BuildContext context, TransactionsProvider provider) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.transactions.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final tx = provider.transactions[index];
        return _TransactionMobileCard(tx: tx);
      },
    );
  }

  Widget _buildTransactionsTable(BuildContext context, TransactionsProvider provider) {
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(symbol: 'Rs ', decimalDigits: 2);

    return ModernCard(
      padding: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: DataTable(
                headingRowHeight: 56,
                dataRowMinHeight: 64,
                dataRowMaxHeight: 64,
                columnSpacing: 24,
                headingRowColor: WidgetStateProperty.all(theme.scaffoldBackgroundColor.withValues(alpha: 0.5)),
                columns: const [
                  DataColumn(label: Text('Invoice #')),
                  DataColumn(label: Text('Date & Time')),
                  DataColumn(label: Text('Customer')),
                  DataColumn(label: Text('Amount')),
                  DataColumn(label: Text('Payment')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Actions')),
                ],
                rows: provider.transactions.map((tx) {
                  return DataRow(
                    cells: [
                      DataCell(Text(tx.invoiceNumber, style: const TextStyle(fontWeight: FontWeight.w600))),
                      DataCell(Text(DateFormat('MMM dd, yyyy • hh:mm a').format(tx.createdAt))),
                      DataCell(Text(tx.customerName ?? 'Walk-in')),
                      DataCell(Text(currencyFormat.format(tx.finalAmount), style: const TextStyle(fontWeight: FontWeight.bold))),
                      DataCell(Text(tx.paymentMethod.toUpperCase())),
                      DataCell(
                        BadgeWidget(
                          label: tx.paymentStatus,
                          type: tx.paymentStatus.toLowerCase() == 'completed' ? BadgeType.success : BadgeType.warning,
                        ),
                      ),
                      DataCell(
                        IconButton(
                          icon: const Icon(LucideIcons.eye, size: 20),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => TransactionDetailsScreen(transaction: tx),
                              ),
                            );
                          },
                          tooltip: 'View Details',
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 80),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                LucideIcons.receipt,
                size: 64,
                color: theme.colorScheme.primary.withOpacity(0.2),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'No Transactions Found',
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 22),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: Text(
                'Try adjusting your filters or choose a different date range to see your store records.',
                style: GoogleFonts.inter(color: theme.colorScheme.onSurface.withOpacity(0.5), height: 1.5),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TransactionMobileCard extends StatelessWidget {
  final dynamic tx;
  const _TransactionMobileCard({required this.tx});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(symbol: 'Rs ', decimalDigits: 0);
    final isCompleted = tx.paymentStatus.toLowerCase() == 'completed';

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
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => TransactionDetailsScreen(transaction: tx))),
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        tx.invoiceNumber,
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 12, color: theme.colorScheme.primary),
                      ),
                    ),
                    BadgeWidget(
                      label: tx.paymentStatus,
                      type: isCompleted ? BadgeType.success : BadgeType.warning,
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1),
                ),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withOpacity(0.05),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(LucideIcons.user, size: 20, color: theme.colorScheme.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tx.customerName ?? 'Walk-in Customer',
                            style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Text(
                            DateFormat('MMM dd, yyyy • hh:mm a').format(tx.createdAt),
                            style: GoogleFonts.inter(color: theme.colorScheme.onSurface.withOpacity(0.5), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          currencyFormat.format(tx.finalAmount),
                          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: theme.colorScheme.primary, fontSize: 18),
                        ),
                        Row(
                          children: [
                            Icon(
                              tx.paymentMethod == 'CASH' ? LucideIcons.banknote : LucideIcons.creditCard,
                              size: 12,
                              color: theme.colorScheme.onSurface.withOpacity(0.4),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              tx.paymentMethod.toUpperCase(),
                              style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface.withOpacity(0.4)),
                            ),
                          ],
                        ),
                      ],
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

class _ModernFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModernFilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary : theme.colorScheme.primary.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? theme.colorScheme.primary : theme.colorScheme.primary.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            color: isSelected ? Colors.white : theme.colorScheme.onSurface.withOpacity(0.8),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
