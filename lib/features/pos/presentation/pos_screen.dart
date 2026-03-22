import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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

import '../data/models/cart_item_model.dart';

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
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24),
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
        // Premium Glass Scanning Header
        Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.1)),
                      ),
                      child: TextField(
                        controller: _barcodeController,
                        focusNode: _barcodeFocusNode,
                        style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                        decoration: InputDecoration(
                          hintText: 'Scan or type barcode...',
                          hintStyle: GoogleFonts.inter(color: theme.colorScheme.onSurface.withOpacity(0.4), fontSize: 14),
                          prefixIcon: Icon(LucideIcons.search, size: 20, color: theme.colorScheme.primary),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        ),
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
                  ),
                  const SizedBox(width: 12),
                  _HeaderActionButton(
                    icon: LucideIcons.camera,
                    onTap: () => _openScanner(context, pos),
                    isPrimary: true,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SearchableCustomerDropdown(
                      value: pos.selectedCustomer,
                      onChanged: (c) => pos.setCustomer(c),
                    ),
                  ),
                  const SizedBox(width: 12),
                  _HeaderActionButton(
                    icon: LucideIcons.userPlus,
                    onTap: () => showDialog(context: context, builder: (context) => const AddCustomerDialog()),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Cart Items List
        Expanded(
          child: pos.cartItems.isEmpty 
            ? const _EmptyCartState() 
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
                itemCount: pos.cartItems.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) => _MobileCartItem(item: pos.cartItems[index]),
              ),
        ),

        // Bottom Action Bar
        _MobileBottomBar(pos: pos),
      ],
    );
  }

  void _openScanner(BuildContext context, PosProvider pos) {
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
  }
}

class _HeaderActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isPrimary;

  const _HeaderActionButton({required this.icon, required this.onTap, this.isPrimary = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: isPrimary ? theme.colorScheme.primary : theme.colorScheme.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, color: isPrimary ? Colors.white : theme.colorScheme.primary, size: 20),
      ),
    );
  }
}

class _MobileBottomBar extends StatelessWidget {
  final PosProvider pos;
  const _MobileBottomBar({required this.pos});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 30,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${pos.cartItems.length} items • Subtotal',
                    style: GoogleFonts.inter(fontSize: 12, color: theme.colorScheme.onSurface.withOpacity(0.5), fontWeight: FontWeight.w500),
                  ),
                  Text(
                    'Rs ${pos.totalAmount.toStringAsFixed(0)}',
                    style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            ElevatedButton(
              onPressed: pos.cartItems.isEmpty ? null : () => _showCheckoutBottomSheet(context, pos),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: 0,
              ),
              child: Row(
                children: [
                  Text('Review Pay', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
                  const SizedBox(width: 8),
                  const Icon(LucideIcons.arrowRight, size: 18),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCheckoutBottomSheet(BuildContext context, PosProvider pos) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.3), borderRadius: BorderRadius.circular(2))),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 24),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Row(
                        children: [
                          Icon(LucideIcons.shoppingBag, color: Theme.of(context).colorScheme.primary),
                          const SizedBox(width: 12),
                          Text('Order Review', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const _CheckoutSummary(),
                  ],
                ),
              ),
            ),
          ],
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: theme.dividerColor.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(LucideIcons.package, size: 22, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.productName, 
                      style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 15, color: theme.colorScheme.onSurface),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Rs ${item.unitPrice.toStringAsFixed(0)} / unit', 
                      style: GoogleFonts.inter(color: theme.colorScheme.onSurface.withOpacity(0.5), fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), shape: BoxShape.circle),
                  child: const Icon(LucideIcons.trash2, color: Colors.red, size: 16),
                ),
                onPressed: () => pos.removeFromCart(item.variantId),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    _QuantityButton(icon: LucideIcons.minus, onTap: () => pos.decrementQuantity(item.variantId)),
                    Container(
                      constraints: const BoxConstraints(minWidth: 40),
                      alignment: Alignment.center,
                      child: Text(
                        item.quantity.toString(), 
                        style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                    _QuantityButton(icon: LucideIcons.plus, onTap: () => pos.incrementQuantity(item.variantId)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Subtotal', style: GoogleFonts.inter(fontSize: 10, color: theme.colorScheme.onSurface.withOpacity(0.4), fontWeight: FontWeight.w600)),
                  Text(
                    'Rs ${item.subtotal.toStringAsFixed(0)}', 
                    style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: theme.colorScheme.primary, fontSize: 18),
                  ),
                ],
              ),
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
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2)),
            ],
          ),
          child: Icon(icon, size: 14, color: theme.colorScheme.primary),
        ),
      ),
    );
  }
}

class _CheckoutSummary extends StatelessWidget {
  const _CheckoutSummary();

  @override
  Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Column(
        children: [
          _SummaryRow(label: 'Subtotal', value: 'Rs ${pos.subtotal.toStringAsFixed(0)}'),
          const SizedBox(height: 12),
          _SummaryRow(label: 'Tax / GST', value: 'Rs ${pos.taxAmount.toStringAsFixed(0)}'),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Divider(height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Payable', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(
                'Rs ${pos.totalAmount.toStringAsFixed(0)}', 
                style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
              ),
            ],
          ),
          const SizedBox(height: 32),
          
          Consumer<SettingsProvider>(
            builder: (context, settings, _) => AppDropdown<String>(
              label: 'Payment Mode',
              value: pos.paymentMethod,
              prefixIcon: LucideIcons.wallet,
              items: settings.paymentMethods.map((m) => AppDropdownItem<String>(
                value: m, label: m,
                icon: m == 'CASH' ? LucideIcons.banknote : m == 'BANK' ? LucideIcons.landmark : m == 'JAZZCASH' ? LucideIcons.smartphone : LucideIcons.creditCard,
              )).toList(),
              onChanged: (v) { if (v != null) pos.setPaymentMethod(v); },
            ),
          ),
          
          const SizedBox(height: 24),
          
          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              onPressed: pos.cartItems.isEmpty ? null : () async {
                double cashPaid = pos.totalAmount;
                double creditAmount = 0.0;
                DateTime? dueDate;
                if (pos.selectedCustomer != null) {
                  final result = await showDialog<Map<String, dynamic>>(
                    context: context, 
                    builder: (context) => _SplitPaymentDialog(total: pos.totalAmount)
                  );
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
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: 0,
              ),
              child: pos.isProcessing 
                ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                : Text('Confirm Order', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
          
          const SizedBox(height: 12),
          
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: pos.cartItems.isEmpty ? null : () => pos.clearCart(),
              icon: const Icon(LucideIcons.trash2, size: 16),
              label: Text('Discard Cart', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
              style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5), fontWeight: FontWeight.w500)),
        Text(value, style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
      ],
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
    _cashController = TextEditingController(text: widget.total.toStringAsFixed(0));
    _cashController.addListener(_updateCredit);
    _updateCredit();
  }

  void _updateCredit() {
    final cash = double.tryParse(_cashController.text) ?? 0.0;
    setState(() => _creditAmount = (widget.total - cash).clamp(0, widget.total));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      backgroundColor: theme.scaffoldBackgroundColor,
      title: Text('Finalize Payment', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.05),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Grand Total', style: GoogleFonts.inter(fontWeight: FontWeight.w500, color: theme.colorScheme.onSurface.withOpacity(0.6))),
                  Text('Rs ${widget.total.toStringAsFixed(0)}', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18, color: theme.colorScheme.primary)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            CustomTextField(
              controller: _cashController, 
              label: 'Cash Received', 
              prefixIcon: LucideIcons.banknote, 
              keyboardType: TextInputType.number, 
              autofocus: true,
              hint: 'Enter amount...',
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween, 
              children: [
                Text('Credit Balance', style: GoogleFonts.inter(fontWeight: FontWeight.w500)), 
                Text(
                  'Rs ${_creditAmount.toStringAsFixed(0)}', 
                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: _creditAmount > 0 ? AppColors.DANGER : AppColors.SUCCESS),
                )
              ],
            ),
            if (_creditAmount > 0) ...[
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16), 
                  leading: const Icon(LucideIcons.calendar), 
                  title: Text('Due Date', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500)),
                  subtitle: Text(
                    _dueDate == null ? 'Set reminder date' : DateFormat('dd MMM, yyyy').format(_dueDate!),
                    style: GoogleFonts.inter(color: theme.colorScheme.primary, fontWeight: FontWeight.bold),
                  ),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context, 
                      initialDate: DateTime.now().add(const Duration(days: 7)), 
                      firstDate: DateTime.now(), 
                      lastDate: DateTime.now().add(const Duration(days: 365))
                    );
                    if (date != null) setState(() => _dueDate = date);
                  },
                ),
              ),
            ],
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context), 
          child: Text('Cancel', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: theme.colorScheme.onSurface.withOpacity(0.5))),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: () {
            final cash = double.tryParse(_cashController.text) ?? 0.0;
            Navigator.pop(context, {'cash': cash, 'credit': _creditAmount, 'dueDate': _dueDate});
          },
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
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
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(LucideIcons.shoppingCart, size: 80, color: theme.colorScheme.primary.withOpacity(0.2)),
            ),
            const SizedBox(height: 32),
            Text(
              'Your Cart is Empty', 
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 22, color: theme.colorScheme.onSurface),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: Text(
                'Ready to take an order? Scan items or search for products to get started.', 
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(color: theme.colorScheme.onSurface.withOpacity(0.5), height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
