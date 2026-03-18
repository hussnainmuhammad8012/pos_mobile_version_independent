import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_dropdown.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/glass_header.dart';
import '../../../core/widgets/modern_card.dart';
import '../../../core/widgets/toast_notification.dart';
import '../../customers/application/customers_provider.dart';
import '../../inventory/application/inventory_provider.dart';
import '../../inventory/data/repositories/product_repository.dart';
import '../../settings/application/settings_provider.dart';
import '../../customers/presentation/widgets/add_customer_dialog.dart';
import '../../analytics/application/analytics_provider.dart';
import '../../transactions/application/transactions_provider.dart';
import '../../inventory/application/stock_provider.dart';
import '../../../core/features/notifications/application/notification_provider.dart';
import '../../auth/application/auth_provider.dart';
import '../application/pos_provider.dart';
import 'widgets/invoice_dialog.dart';
import 'widgets/searchable_customer_dropdown.dart';
import 'pos_scanner_screen.dart';

class PosScreen extends StatefulWidget {
  static const routeName = '/pos';
  final bool isVisible;
  const PosScreen({super.key, this.isVisible = false});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final _barcodeController = TextEditingController();
  final _barcodeFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.isVisible) {
        _barcodeFocusNode.requestFocus();
      }
    });
  }

  @override
  void didUpdateWidget(covariant PosScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible && !oldWidget.isVisible) {
      _barcodeFocusNode.requestFocus();
    }
  }

  @override
  void dispose() {
    _barcodeController.dispose();
    _barcodeFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 900;

    return Scaffold(
      body: isMobile ? _buildMobileLayout(context, pos, theme) : _buildDesktopLayout(context, pos),
    );
  }

  Widget _buildDesktopLayout(BuildContext context, PosProvider pos) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Side - Products/Scanning Panel
        Expanded(
          flex: 5,
          child: Column(
            children: [
              GlassHeader(
                title: 'Point of Sale',
                subtitle: 'Quick checkout & product scanning',
                actions: [
                  Row(
                    children: [
                      Text('Wholesale', style: Theme.of(context).textTheme.bodySmall),
                      Switch(
                        value: pos.isWholesale,
                        onChanged: (v) => pos.setWholesaleMode(v),
                      ),
                    ],
                  ),
                ],
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    children: [
                      ModernCard(
                        padding: const EdgeInsets.all(24.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            SizedBox(
                              width: 80,
                              child: CustomTextField(
                                label: 'Qty',
                                initialValue: pos.bulkQuantity.toString(),
                                keyboardType: TextInputType.number,
                                onChanged: (v) {
                                  final parsed = int.tryParse(v) ?? 1;
                                  pos.setBulkQuantity(parsed);
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: CustomTextField(
                                controller: _barcodeController,
                                focusNode: _barcodeFocusNode,
                                label: 'Scan Barcode',
                                hint: 'Enter barcode...',
                                prefixIcon: LucideIcons.scanLine,
                                autofocus: true,
                                onSubmitted: (barcode) async {
                                  if (barcode.isEmpty) return;
                                  final success = await pos.handleBarcode(barcode, context.read<ProductRepository>());
                                  if (!success && mounted) {
                                    AppToast.show(context, title: 'Scan Error', message: pos.error ?? 'Product not found', type: ToastType.error);
                                  }
                                  _barcodeController.clear();
                                  _barcodeFocusNode.requestFocus();
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (pos.cartItems.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          child: Row(
                            children: [
                              const SizedBox(width: 48), 
                              const SizedBox(width: 20),
                              Expanded(flex: 4, child: Text('PRODUCT', style: Theme.of(context).textTheme.labelSmall?.copyWith(letterSpacing: 1.2, fontWeight: FontWeight.bold))),
                              Expanded(flex: 2, child: Text('PRICE', style: Theme.of(context).textTheme.labelSmall?.copyWith(letterSpacing: 1.2, fontWeight: FontWeight.bold))),
                              Expanded(flex: 3, child: Center(child: Text('QUANTITY', style: Theme.of(context).textTheme.labelSmall?.copyWith(letterSpacing: 1.2, fontWeight: FontWeight.bold)))),
                              Expanded(flex: 2, child: Align(alignment: Alignment.centerRight, child: Text('TOTAL', style: Theme.of(context).textTheme.labelSmall?.copyWith(letterSpacing: 1.2, fontWeight: FontWeight.bold)))),
                              const SizedBox(width: 48),
                            ],
                          ),
                        ),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardTheme.color,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Theme.of(context).dividerTheme.color?.withOpacity(0.5) ?? Colors.grey.withOpacity(0.1)),
                          ),
                          child: pos.cartItems.isEmpty
                              ? const _EmptyCartState()
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: ListView.separated(
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    itemCount: pos.cartItems.length,
                                    separatorBuilder: (_, __) => Divider(height: 1, color: Theme.of(context).dividerTheme.color?.withOpacity(0.5)),
                                    itemBuilder: (context, index) => _ModernCartRow(item: pos.cartItems[index]),
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 340,
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            border: Border(left: BorderSide(color: Theme.of(context).dividerTheme.color ?? Colors.grey.shade300)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Checkout Details', style: Theme.of(context).textTheme.titleLarge),
                        Icon(LucideIcons.shoppingCart, color: Theme.of(context).primaryColor, size: 24),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text('Customer', style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: SearchableCustomerDropdown(
                            value: pos.selectedCustomer,
                            onChanged: (c) => pos.setCustomer(c),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () => showDialog(context: context, builder: (context) => const AddCustomerDialog()),
                          icon: const Icon(LucideIcons.userPlus),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              const Expanded(child: SingleChildScrollView(child: _CheckoutSummary())),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(BuildContext context, PosProvider pos, ThemeData theme) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: theme.cardTheme.color,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _barcodeController,
                      focusNode: _barcodeFocusNode,
                      label: 'Scan Barcode',
                      hint: 'Scan or type...',
                      prefixIcon: LucideIcons.scanLine,
                      onSubmitted: (barcode) async {
                        if (barcode.isEmpty) return;
                        final success = await pos.handleBarcode(barcode, context.read<ProductRepository>());
                        if (!success && mounted) {
                          AppToast.show(context, title: 'Scan Error', message: pos.error ?? 'Product not found', type: ToastType.error);
                        }
                        _barcodeController.clear();
                        _barcodeFocusNode.requestFocus();
                      },
                    ),
                  ),
                const SizedBox(width: 8),
                // Camera scanner button
                GestureDetector(
                  onTap: () {
                    final productRepo = context.read<ProductRepository>();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PosScannerScreen(
                          onScan: (barcode) async {
                            final success = await pos.handleBarcode(barcode, productRepo);
                            if (!success && mounted) {
                              AppToast.show(context, title: 'Scan Error', message: pos.error ?? 'Product not found', type: ToastType.error);
                            }
                          },
                        ),
                      ),
                    );
                  },
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: theme.primaryColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(LucideIcons.camera, color: Colors.white, size: 22),
                  ),
                ),
                  const SizedBox(width: 12),
                  Container(
                    width: 50, height: 50,
                    decoration: BoxDecoration(color: theme.primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                    child: IconButton(
                      icon: Icon(LucideIcons.userPlus, color: theme.primaryColor),
                      onPressed: () => showDialog(context: context, builder: (context) => const AddCustomerDialog()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SearchableCustomerDropdown(
                value: pos.selectedCustomer,
                onChanged: (c) => pos.setCustomer(c),
              ),
            ],
          ),
        ),
        Expanded(
          child: pos.cartItems.isEmpty 
            ? const _EmptyCartState() 
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: pos.cartItems.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) => _MobileCartItem(item: pos.cartItems[index]),
              ),
        ),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.cardTheme.color,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total Amount', style: theme.textTheme.bodySmall),
                        Text('Rs ${pos.totalAmount.toStringAsFixed(2)}', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: theme.primaryColor)),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: pos.cartItems.isEmpty ? null : () => _showCheckoutBottomSheet(context, pos),
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                      child: const Text('Checkout'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showCheckoutBottomSheet(BuildContext context, PosProvider pos) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey, borderRadius: BorderRadius.circular(2))),
              const _CheckoutSummary(),
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileCartItem extends StatelessWidget {
  final CartItem item;
  const _MobileCartItem({required this.item});

  @override
  Widget build(BuildContext context) {
    final pos = context.read<PosProvider>();
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerTheme.color?.withOpacity(0.5) ?? Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(color: theme.scaffoldBackgroundColor, borderRadius: BorderRadius.circular(8)),
                child: const Icon(LucideIcons.package, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.productName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    Text('Rs ${item.unitPrice.toStringAsFixed(2)}', style: TextStyle(color: theme.hintColor, fontSize: 12)),
                  ],
                ),
              ),
              IconButton(icon: const Icon(LucideIcons.trash2, color: Colors.red, size: 18), onPressed: () => pos.removeFromCart(item.variantId)),
            ],
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _QuantityButton(icon: LucideIcons.minus, onTap: () => pos.decrementQuantity(item.variantId)),
                  const SizedBox(width: 16),
                  Text(item.quantity.toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(width: 16),
                  _QuantityButton(icon: LucideIcons.plus, onTap: () => pos.incrementQuantity(item.variantId)),
                ],
              ),
              Text('Rs ${item.subtotal.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.bold, color: theme.primaryColor)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ModernCartRow extends StatelessWidget {
  final CartItem item;
  const _ModernCartRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final pos = context.read<PosProvider>();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: theme.scaffoldBackgroundColor, borderRadius: BorderRadius.circular(10)),
            child: const Icon(LucideIcons.package, size: 20),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.productName, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                if (item.variantName.isNotEmpty) Text(item.variantName, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          Expanded(flex: 2, child: Text('Rs ${item.unitPrice.toStringAsFixed(2)}', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500, color: theme.colorScheme.secondary))),
          Expanded(
            flex: 3,
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(color: theme.scaffoldBackgroundColor, borderRadius: BorderRadius.circular(8)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _QuantityButton(icon: LucideIcons.minus, onTap: () => pos.decrementQuantity(item.variantId)),
                    Container(width: 40, alignment: Alignment.center, child: Text(item.quantity.toString(), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700))),
                    _QuantityButton(icon: LucideIcons.plus, onTap: () => pos.incrementQuantity(item.variantId)),
                  ],
                ),
              ),
            ),
          ),
          Expanded(flex: 2, child: Align(alignment: Alignment.centerRight, child: Text('Rs ${item.subtotal.toStringAsFixed(2)}', style: theme.textTheme.titleMedium?.copyWith(color: theme.primaryColor, fontWeight: FontWeight.bold)))),
          const SizedBox(width: 20),
          IconButton(icon: const Icon(LucideIcons.x, color: Colors.grey, size: 18), onPressed: () => pos.removeFromCart(item.variantId), visualDensity: VisualDensity.compact),
        ],
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QuantityButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(border: Border.all(color: Theme.of(context).dividerTheme.color ?? Colors.grey.shade300), borderRadius: BorderRadius.circular(4)),
        child: Icon(icon, size: 14),
      ),
    );
  }
}

class _CheckoutSummary extends StatelessWidget {
  const _CheckoutSummary();

  @override
  Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Column(
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Subtotal'), Text('Rs ${pos.subtotal.toStringAsFixed(2)}')]),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Tax'), Text('Rs ${pos.taxAmount.toStringAsFixed(2)}')]),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Total', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18)), Text('Rs ${pos.totalAmount.toStringAsFixed(2)}', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, fontSize: 20))]),
          const SizedBox(height: 16),
          Consumer<SettingsProvider>(
            builder: (context, settings, _) => AppDropdown<String>(
              label: 'Payment Method',
              value: pos.paymentMethod,
              prefixIcon: LucideIcons.wallet,
              items: settings.paymentMethods.map((m) => AppDropdownItem<String>(
                value: m, label: m,
                icon: m == 'CASH' ? LucideIcons.banknote : m == 'BANK' ? LucideIcons.landmark : m == 'JAZZCASH' ? LucideIcons.smartphone : LucideIcons.creditCard,
              )).toList(),
              onChanged: (v) { if (v != null) pos.setPaymentMethod(v); },
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: pos.cartItems.isEmpty ? null : () async {
                double cashPaid = pos.totalAmount;
                double creditAmount = 0.0;
                DateTime? dueDate;
                if (pos.selectedCustomer != null) {
                  final result = await showDialog<Map<String, dynamic>>(context: context, builder: (context) => _SplitPaymentDialog(total: pos.totalAmount));
                  if (result == null) return;
                  cashPaid = result['cash']!;
                  creditAmount = result['credit']!;
                  dueDate = result['dueDate'] as DateTime?;
                }
                final itemsSnapshot = List<CartItem>.from(pos.cartItems);
                await pos.processCheckout(
                  cashPaid: cashPaid,
                  creditAmount: creditAmount,
                  dueDate: dueDate,
                  onSuccess: (savedTx) {
                    context.read<AnalyticsProvider>().refreshData();
                    context.read<TransactionsProvider>().loadTransactions();
                    context.read<StockProvider>().loadMovements();
                    context.read<NotificationProvider>().checkLowStock();
                    context.read<InventoryProvider>().loadCategories();
                    context.read<InventoryProvider>().loadProducts();
                    context.read<CustomersProvider>().loadCustomers();
                    if (context.mounted) {
                      showDialog(context: context, barrierDismissible: false, builder: (context) => InvoiceDialog(transaction: savedTx, cartItems: itemsSnapshot));
                    }
                  },
                  onError: (e) { if (context.mounted) AppToast.show(context, title: 'Checkout Failed', message: e.toString(), type: ToastType.error); },
                );
              },
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 20)),
              child: pos.isProcessing ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Checkout', style: TextStyle(fontSize: 16)),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: pos.cartItems.isEmpty ? null : () => pos.clearCart(),
              style: OutlinedButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
              child: const Text('Void Sale'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SplitPaymentDialog extends StatefulWidget {
  final double total;
  const _SplitPaymentDialog({required this.total});

  @override
  State<_SplitPaymentDialog> createState() => _SplitPaymentDialogState();
}

class _SplitPaymentDialogState extends State<_SplitPaymentDialog> {
  late TextEditingController _cashController;
  double _creditAmount = 0.0;
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();
    _cashController = TextEditingController(text: widget.total.toStringAsFixed(2));
    _cashController.addListener(_updateCredit);
  }

  void _updateCredit() {
    final cash = double.tryParse(_cashController.text) ?? 0.0;
    setState(() => _creditAmount = (widget.total - cash).clamp(0, widget.total));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Confirm Payment'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Total Amount:'), Text('Rs ${widget.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold))]),
            const SizedBox(height: 24),
            CustomTextField(controller: _cashController, label: 'Cash Received', prefixIcon: LucideIcons.banknote, keyboardType: TextInputType.number, autofocus: true),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Remaining to Credit:'), Text('Rs ${_creditAmount.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.bold, color: _creditAmount > 0 ? AppColors.DANGER : Colors.green))]),
            if (_creditAmount > 0) ...[
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero, leading: const Icon(LucideIcons.calendar), title: const Text('Credit Due Date'),
                subtitle: Text(_dueDate == null ? 'Select Date' : DateFormat('dd MMM, yyyy').format(_dueDate!)),
                onTap: () async {
                  final date = await showDatePicker(context: context, initialDate: DateTime.now().add(const Duration(days: 7)), firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)));
                  if (date != null) setState(() => _dueDate = date);
                },
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            final cash = double.tryParse(_cashController.text) ?? 0.0;
            Navigator.pop(context, {'cash': cash, 'credit': _creditAmount, 'dueDate': _dueDate});
          },
          child: const Text('Complete Sale'),
        ),
      ],
    );
  }
}

class _EmptyCartState extends StatelessWidget {
  const _EmptyCartState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor, shape: BoxShape.circle, border: Border.all(color: Theme.of(context).primaryColor.withOpacity(0.1), width: 2)),
              child: Icon(LucideIcons.shoppingCart, size: 60, color: Theme.of(context).primaryColor.withOpacity(0.2)),
            ),
            const SizedBox(height: 24),
            const Text('Your Cart is Ready', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),
            const Text('Start scanning products to build order.', textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
