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
import '../application/suppliers_provider.dart';

import 'package:google_fonts/google_fonts.dart';

class DuesScreen extends StatefulWidget {
  const DuesScreen({super.key});

  @override
  State<DuesScreen> createState() => _DuesScreenState();
}

class _DuesScreenState extends State<DuesScreen> {
  Supplier? _selectedSupplier;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SuppliersProvider>().loadSuppliers();
    });
  }

  void _selectSupplier(Supplier supplier) {
    setState(() => _selectedSupplier = supplier);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SuppliersProvider>();
    final isMobile = MediaQuery.of(context).size.width < 900;
    final debtors = provider.filteredSuppliers.where((s) => s.currentDue > 0).toList();
    final totalDues = debtors.fold(0.0, (sum, s) => sum + s.currentDue);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: isMobile 
        ? _buildMobileLayout(context, debtors, totalDues, provider)
        : _buildDesktopLayout(context, debtors, totalDues, provider),
    );
  }

  Widget _buildMobileLayout(BuildContext context, List<Supplier> debtors, double totalDues, SuppliersProvider provider) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          child: _buildTotalSummary(context, totalDues),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Payable Management', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                onChanged: (v) => provider.setSearchQuery(v),
                decoration: InputDecoration(
                  hintText: 'Search suppliers...',
                  prefixIcon: const Icon(LucideIcons.search, size: 18),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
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
                    final s = debtors[index];
                    return _SupplierDueCard(
                      supplier: s,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => _SupplierMobileLedgerScreen(supplier: s))),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout(BuildContext context, List<Supplier> debtors, double totalDues, SuppliersProvider provider) {
    return Row(
      children: [
        Container(
          width: 400,
          decoration: BoxDecoration(border: Border(right: BorderSide(color: Theme.of(context).dividerColor))),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: _buildTotalSummary(context, totalDues),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: CustomTextField(
                  hint: 'Search suppliers...',
                  prefixIcon: LucideIcons.search,
                  onChanged: (v) => provider.setSearchQuery(v),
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
                          final s = debtors[index];
                          final isSelected = _selectedSupplier?.id == s.id;
                          return ModernCard(
                            onTap: () => _selectSupplier(s),
                            padding: const EdgeInsets.all(16),
                            borderColor: isSelected ? Theme.of(context).primaryColor : null,
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: Theme.of(context).primaryColor.withAlpha(30),
                                  child: Text(s.name[0].toUpperCase(), style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                      Text(s.phone ?? 'No phone', style: Theme.of(context).textTheme.bodySmall),
                                    ],
                                  ),
                                ),
                                Text('Rs ${NumberFormat('#,##0').format(s.currentDue)}', style: const TextStyle(color: AppColors.WARNING, fontWeight: FontWeight.bold)),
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
          child: _selectedSupplier == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(LucideIcons.bookOpen, size: 64, color: Colors.grey.withValues(alpha: 0.2)),
                      const SizedBox(height: 16),
                      const Text('Select a supplier to view dues ledger', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : _SupplierDuesLedgerView(
                  supplier: provider.suppliers.firstWhere((s) => s.id == _selectedSupplier!.id, orElse: () => _selectedSupplier!),
                ),
        ),
      ],
    );
  }

  Widget _buildTotalSummary(BuildContext context, double totalDues) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.WARNING.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.WARNING.withOpacity(0.1)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.WARNING.withOpacity(0.08),
            AppColors.WARNING.withOpacity(0.02),
          ],
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.WARNING.withOpacity(0.15), shape: BoxShape.circle),
            child: const Icon(LucideIcons.alertTriangle, color: AppColors.WARNING, size: 24),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total Pending Dues', style: GoogleFonts.inter(fontSize: 12, color: AppColors.WARNING, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                const SizedBox(height: 4),
                Text('Rs ${NumberFormat('#,##0').format(totalDues)}', style: GoogleFonts.outfit(fontSize: 28, color: AppColors.WARNING, fontWeight: FontWeight.bold)),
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
          Icon(LucideIcons.truck, size: 48, color: Colors.grey.withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          const Text('No outstanding dues'),
        ],
      ),
    );
  }
}

class _SupplierMobileLedgerScreen extends StatelessWidget {
  final Supplier supplier;
  const _SupplierMobileLedgerScreen({required this.supplier});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SuppliersProvider>();
    final currentSupplier = provider.suppliers.firstWhere((s) => s.id == supplier.id, orElse: () => supplier);
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(supplier.name, style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: _SupplierDuesLedgerView(supplier: currentSupplier),
    );
  }
}

class _SupplierDuesLedgerView extends StatefulWidget {
  final Supplier supplier;

  const _SupplierDuesLedgerView({required this.supplier});

  @override
  State<_SupplierDuesLedgerView> createState() => _SupplierDuesLedgerViewState();
}

class _SupplierDuesLedgerViewState extends State<_SupplierDuesLedgerView> {
  List<SupplierLedger>? _ledgers;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLedgers();
  }

  @override
  void didUpdateWidget(covariant _SupplierDuesLedgerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.supplier.id != widget.supplier.id ||
        oldWidget.supplier.currentDue != widget.supplier.currentDue ||
        oldWidget.supplier.totalPurchased != widget.supplier.totalPurchased) {
      _loadLedgers();
    }
  }

  Future<void> _loadLedgers() async {
    setState(() => _isLoading = true);
    try {
      final data = await context.read<SuppliersProvider>().getLedger(widget.supplier.id!);
      if (mounted) {
        setState(() {
          _ledgers = data.where((l) => l.type != 'SYSTEM_NOTE').toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _ledgers = [];
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                    Text('Rs ${NumberFormat('#,##0.00').format(widget.supplier.currentDue)}', 
                      style: GoogleFonts.outfit(color: AppColors.WARNING, fontSize: 24, fontWeight: FontWeight.bold)
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () => _showPaymentDialog(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: Row(
                  children: [
                    const Icon(LucideIcons.banknote, size: 18),
                    const SizedBox(width: 8),
                    Text('Pay Now', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text('Dues Ledger', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : (_ledgers == null || _ledgers!.isEmpty)
                  ? _buildEmptyLedger(context)
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 40),
                      itemCount: _ledgers!.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final entry = _ledgers![index];
                        final isPurchase = entry.type == 'PURCHASE';
                        final isOverdue = isPurchase && entry.dueDate != null && DateTime.now().isAfter(entry.dueDate!);
                        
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
                                  color: (isPurchase ? AppColors.WARNING : AppColors.ROYAL_ACCENT).withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isPurchase ? LucideIcons.shoppingCart : LucideIcons.checkCircle2,
                                  color: isPurchase ? AppColors.WARNING : AppColors.ROYAL_ACCENT,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(isPurchase ? 'Inventory Purchase' : 'Payment Dispatched', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
                                        if (isOverdue) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(color: AppColors.DANGER.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                                            child: Text('OVERDUE', style: GoogleFonts.inter(color: AppColors.DANGER, fontSize: 8, fontWeight: FontWeight.bold)),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(DateFormat('MMM dd, yyyy • HH:mm').format(entry.createdAt), style: GoogleFonts.inter(fontSize: 11, color: theme.colorScheme.onSurface.withOpacity(0.5))),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${isPurchase ? "+" : "-"} Rs ${NumberFormat('#,##0').format(entry.amount)}',
                                    style: GoogleFonts.outfit(
                                      fontWeight: FontWeight.bold,
                                      color: isPurchase ? AppColors.WARNING : AppColors.ROYAL_ACCENT,
                                      fontSize: 16,
                                    ),
                                  ),
                                  if (isPurchase && entry.dueDate != null)
                                    Text('Due: ${DateFormat('MMM dd').format(entry.dueDate!)}', style: GoogleFonts.inter(fontSize: 10, color: isOverdue ? AppColors.DANGER : theme.colorScheme.onSurface.withOpacity(0.4))),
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
          Icon(LucideIcons.scrollText, size: 48, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1)),
          const SizedBox(height: 16),
          Text('No ledger entries found.', style: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4))),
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
        title: const Text('Record Payment to Supplier'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(
              controller: controller,
              label: 'Amount Paid',
              prefixIcon: LucideIcons.banknote,
              keyboardType: TextInputType.number,
              autofocus: true,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: notesController,
              label: 'Notes / Cheque No.',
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
                await context.read<SuppliersProvider>().recordPayment(
                  widget.supplier.id!,
                  amount,
                  notes: notesController.text,
                );
                if (context.mounted) {
                   Navigator.pop(context);
                   _loadLedgers(); // refresh ledger view
                   AppToast.show(
                     context,
                     title: 'Payment Recorded',
                     message: 'Paid Rs ${amount.toStringAsFixed(2)} to ${widget.supplier.name}.',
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
            child: const Text('Confirm Payment'),
          ),
        ],
      ),
    );
  }
}

class _SupplierDueCard extends StatelessWidget {
  final Supplier supplier;
  final VoidCallback onTap;

  const _SupplierDueCard({required this.supplier, required this.onTap});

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
                  supplier.name[0].toUpperCase(),
                  style: GoogleFonts.outfit(color: theme.colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(supplier.name, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 2),
                  Text(supplier.phone ?? 'No phone', style: GoogleFonts.inter(fontSize: 12, color: theme.colorScheme.onSurface.withOpacity(0.5))),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Rs ${NumberFormat('#,##0').format(supplier.currentDue)}', 
                  style: GoogleFonts.outfit(color: AppColors.WARNING, fontWeight: FontWeight.bold, fontSize: 16)
                ),
                Text('Payable', style: GoogleFonts.inter(fontSize: 10, color: AppColors.WARNING.withOpacity(0.6))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
