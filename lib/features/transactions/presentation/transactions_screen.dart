import 'package:flutter/material.dart';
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
    
    return Column(
      children: [
        const GlassHeader(
          title: 'Transactions',
          subtitle: 'View and filter your store sales history',
        ),
        Expanded(
          child: Consumer<TransactionsProvider>(
            builder: (context, provider, child) {
              return ListView(
                padding: EdgeInsets.all(isMobile ? 12 : 24),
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
        ),
      ],
    );
  }

  Widget _buildFilters(BuildContext context, TransactionsProvider provider, bool isMobile) {
    final theme = Theme.of(context);
    
    Widget filterRow = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterChip(
            label: 'Today',
            isSelected: provider.currentFilter == TransactionFilter.today,
            onTap: () => provider.setFilter(TransactionFilter.today),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Last 7 Days',
            isSelected: provider.currentFilter == TransactionFilter.last7Days,
            onTap: () => provider.setFilter(TransactionFilter.last7Days),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Last 30 Days',
            isSelected: provider.currentFilter == TransactionFilter.lastMonth,
            onTap: () => provider.setFilter(TransactionFilter.lastMonth),
          ),
          const SizedBox(width: 8),
          _FilterChip(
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
          ModernCard(padding: const EdgeInsets.all(12), child: filterRow),
          const SizedBox(height: 12),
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
              const SizedBox(width: 12),
              Text('${provider.transactions.length}', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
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
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsList(BuildContext context, TransactionsProvider provider) {
    final currencyFormat = NumberFormat.currency(symbol: 'Rs ', decimalDigits: 2);
    
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.transactions.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final tx = provider.transactions[index];
        return ModernCard(
          padding: const EdgeInsets.all(16),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => TransactionDetailsScreen(transaction: tx))),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(tx.invoiceNumber, style: const TextStyle(fontWeight: FontWeight.bold)),
                  BadgeWidget(
                    label: tx.paymentStatus,
                    type: tx.paymentStatus.toLowerCase() == 'completed' ? BadgeType.success : BadgeType.warning,
                  ),
                ],
              ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tx.customerName ?? 'Walk-in', style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text(DateFormat('MMM dd, hh:mm a').format(tx.createdAt), style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(currencyFormat.format(tx.finalAmount), style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor)),
                      Text(tx.paymentMethod.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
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
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.primaryColor.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                LucideIcons.receipt,
                size: 64,
                color: theme.primaryColor.withValues(alpha: 0.2),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Transactions Found',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your filters or choose a different date range.',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.secondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? theme.primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? theme.primaryColor : theme.dividerTheme.color ?? AppColors.border,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : theme.textTheme.bodyMedium?.color,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
