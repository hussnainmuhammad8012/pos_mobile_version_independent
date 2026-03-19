import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../application/inventory_provider.dart';
import '../../data/models/product_summary_model.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/modern_card.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/badge_widget.dart';
import '../../../../core/widgets/app_dropdown.dart';
import '../../../../core/widgets/toast_notification.dart';
import '../product_details_screen.dart';
import 'add_product_dialog.dart';
import 'add_stock_dialog.dart';
import 'barcode_dialog.dart';

class ProductsTab extends StatefulWidget {
  const ProductsTab({super.key});

  @override
  State<ProductsTab> createState() => _ProductsTabState();
}

class _ProductsTabState extends State<ProductsTab> {
  final ScrollController _horizontalScrollController = ScrollController();

  @override
  void dispose() {
    _horizontalScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InventoryProvider>();
    final products = provider.filteredProducts;
    final isMobile = MediaQuery.of(context).size.width < 800;

    return Padding(
      padding: EdgeInsets.all(isMobile ? 12.0 : 24.0),
      child: ModernCard(
        padding: EdgeInsets.zero,
        mainAxisSize: MainAxisSize.max,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: _buildFilters(context, provider, isMobile),
            ),
            const Divider(height: 1),
            if (provider.isLoading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else if (products.isEmpty)
              _buildEmptyState(context)
            else
              Expanded(
                child: isMobile 
                  ? _buildMobileList(context, products, provider)
                  : _buildDesktopTable(context, products, provider),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters(BuildContext context, InventoryProvider provider, bool isMobile) {
    if (isMobile) {
      return Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
            ),
            child: TextField(
              style: GoogleFonts.inter(fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search products by name or SKU...',
                hintStyle: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4)),
                prefixIcon: Icon(LucideIcons.search, size: 18, color: Theme.of(context).colorScheme.primary),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onChanged: (v) => provider.setSearchQuery(v),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppDropdown<String?>(
                  hint: 'All Categories',
                  prefixIcon: LucideIcons.layoutGrid,
                  value: provider.selectedCategoryId,
                  items: [
                    const AppDropdownItem<String?>(value: null, label: 'All Categories', icon: LucideIcons.layoutGrid),
                    ...provider.categories.expand((c) => [
                      AppDropdownItem<String?>(value: c.id, label: c.name, icon: LucideIcons.folder),
                      ...c.subcategories.map((s) => AppDropdownItem<String?>(value: s.id, label: s.name, subtitle: c.name, icon: LucideIcons.folderOpen)),
                    ]),
                  ],
                  onChanged: (v) => provider.setSelectedCategory(v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Switch.adaptive(
                value: provider.showLowStockOnly,
                onChanged: (v) => provider.setShowLowStockOnly(v ?? false),
                activeColor: Colors.orange,
              ),
              Text(
                'Show Low Stock Only', 
                style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.orange),
              ),
            ],
          ),
        ],
      );
    }

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              flex: 2,
              child: CustomTextField(
                prefixIcon: LucideIcons.search,
                hint: 'Filter by name or SKU...',
                onChanged: (v) => provider.setSearchQuery(v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 1,
              child: AppDropdown<String?>(
                hint: 'All Categories',
                prefixIcon: LucideIcons.layoutGrid,
                value: provider.selectedCategoryId,
                items: [
                  const AppDropdownItem<String?>(value: null, label: 'All Categories', icon: LucideIcons.layoutGrid),
                  ...provider.categories.expand((c) => [
                    AppDropdownItem<String?>(value: c.id, label: c.name, icon: LucideIcons.folder),
                    ...c.subcategories.map((s) => AppDropdownItem<String?>(value: s.id, label: s.name, subtitle: c.name, icon: LucideIcons.folderOpen)),
                  ]),
                ],
                onChanged: (v) => provider.setSelectedCategory(v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: CustomTextField(
                prefixIcon: LucideIcons.dollarSign,
                hint: 'Min Price',
                keyboardType: TextInputType.number,
                onChanged: (v) => provider.setPriceRange(double.tryParse(v) ?? 0, provider.maxPrice),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomTextField(
                prefixIcon: LucideIcons.dollarSign,
                hint: 'Max Price',
                keyboardType: TextInputType.number,
                onChanged: (v) => provider.setPriceRange(provider.minPrice, double.tryParse(v) ?? double.infinity),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomTextField(
                prefixIcon: LucideIcons.boxes,
                hint: 'Min Stock',
                keyboardType: TextInputType.number,
                onChanged: (v) => provider.setStockRange(int.tryParse(v) ?? 0, provider.maxStock),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomTextField(
                prefixIcon: LucideIcons.boxes,
                hint: 'Max Stock',
                keyboardType: TextInputType.number,
                onChanged: (v) => provider.setStockRange(provider.minStock, int.tryParse(v) ?? 999999),
              ),
            ),
            const SizedBox(width: 16),
            Row(
              children: [
                Checkbox(
                  value: provider.showLowStockOnly,
                  onChanged: (v) => provider.setShowLowStockOnly(v ?? false),
                ),
                const Text('Low Stock Only', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDesktopTable(BuildContext context, List<ProductSummary> products, InventoryProvider provider) {
    return Scrollbar(
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        primary: true,
        child: Scrollbar(
          controller: _horizontalScrollController,
          thumbVisibility: true,
          thickness: 8,
          radius: const Radius.circular(4),
          child: SingleChildScrollView(
            controller: _horizontalScrollController,
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width - 48),
              child: DataTable(
                horizontalMargin: 24,
                columnSpacing: 24,
                columns: const [
                  DataColumn(label: Text('Product')),
                  DataColumn(label: Text('SKU')),
                  DataColumn(label: Text('Category')),
                  DataColumn(label: Text('Prices')),
                  DataColumn(label: Text('Current Stock')),
                  DataColumn(label: Text('Unit')),
                  DataColumn(label: Text('Actions')),
                ],
                rows: products.map<DataRow>((product) => _buildProductRow(context, product, provider)).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileList(BuildContext context, List<ProductSummary> products, InventoryProvider provider) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: products.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final summary = products[index];
        return _ProductMobileCard(summary: summary, provider: provider);
      },
    );
  }

  DataRow _buildProductRow(BuildContext context, ProductSummary summary, InventoryProvider provider) {
    final product = summary.product;
    return DataRow(
      color: WidgetStateProperty.resolveWith<Color?>(
        (Set<WidgetState> states) {
          if (summary.isLowStockWarning) {
            return Theme.of(context).colorScheme.error.withOpacity(0.1);
          }
          return null;
        },
      ),
      cells: [
        DataCell(Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold))),
        DataCell(Text(product.baseSku)),
        DataCell(Text(summary.categoryName ?? 'Unknown')),
        DataCell(Text(summary.priceRange)),
        DataCell(
          Text(
            summary.totalStock.toString(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: summary.isLowStockWarning ? Theme.of(context).colorScheme.error : null,
            ),
          )
        ),
        DataCell(Text(product.unitType)),
        DataCell(
          Row(
            children: [
              IconButton(icon: const Icon(LucideIcons.eye, size: 18), onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProductDetailsScreen(productSummary: summary),
                  ),
                );
              }),
              IconButton(
                icon: const Icon(LucideIcons.plus, size: 18, color: Colors.blue),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AddStockDialog(productSummary: summary),
                  );
                },
              ),
              IconButton(
                icon: const Icon(LucideIcons.scanLine, size: 18, color: Colors.blue),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => BarcodeDialog(productSummary: summary),
                  );
                },
              ),
              IconButton(icon: const Icon(LucideIcons.pencil, size: 18), onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AddProductDialog(initialProduct: summary),
                );
              }),
              IconButton(
                icon: const Icon(LucideIcons.trash2, size: 18, color: Colors.red), 
                onPressed: () {
                  _showDeleteConfirmation(context, summary, provider);
                }
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.packageSearch, size: 48, color: Colors.grey.withOpacity(0.5)),
            const SizedBox(height: 16),
            const Text('No products found matching your search.'),
          ],
        ),
      ),
    );
  }
}

// Global helper function for delete confirmation to avoid invalid state instantiation
void _showDeleteConfirmation(BuildContext context, ProductSummary summary, InventoryProvider provider) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Row(
        children: [
          const Icon(LucideIcons.alertTriangle, color: Colors.red),
          const SizedBox(width: 8),
          const Text('Delete Product'),
        ],
      ),
      content: Text('Are you sure you want to delete ${summary.product.name}? This action cannot be undone and will soft-delete its variants as well.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () async {
            Navigator.pop(ctx);
            try {
              await provider.deleteProduct(summary.product.id);
              if (context.mounted) {
                AppToast.show(
                  context, 
                  title: 'Product Deleted', 
                  message: 'The product has been removed successfully.',
                  type: ToastType.success,
                );
              }
            } catch (e) {
              if (context.mounted) {
                AppToast.show(
                  context, 
                  title: 'Delete Failed', 
                  message: 'Error: $e',
                  type: ToastType.error,
                );
              }
            }
          },
          child: const Text('Delete', style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
}

class _ProductMobileCard extends StatelessWidget {
  final ProductSummary summary;
  final InventoryProvider provider;
  const _ProductMobileCard({required this.summary, required this.provider});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final product = summary.product;
    final isLowStock = summary.isLowStockWarning;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isLowStock ? Colors.red.withOpacity(0.3) : theme.dividerColor.withOpacity(0.05),
          width: isLowStock ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isLowStock ? Colors.red.withOpacity(0.05) : Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: (isLowStock ? Colors.red : theme.colorScheme.primary).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    LucideIcons.package, 
                    color: isLowStock ? Colors.red : theme.colorScheme.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              product.baseSku,
                              style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            summary.categoryName ?? 'General',
                            style: GoogleFonts.inter(fontSize: 12, color: theme.colorScheme.onSurface.withOpacity(0.5)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                _StockBadge(summary: summary),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Price Range', style: GoogleFonts.inter(fontSize: 10, color: theme.colorScheme.onSurface.withOpacity(0.4), fontWeight: FontWeight.bold)),
                    Text(summary.priceRange, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
                  ],
                ),
                Row(
                  children: [
                    _ActionButton(
                      icon: LucideIcons.eye, 
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailsScreen(productSummary: summary))),
                    ),
                    const SizedBox(width: 8),
                    _ActionButton(
                      icon: LucideIcons.plus,
                      color: theme.colorScheme.primary,
                      onTap: () => showDialog(context: context, builder: (_) => AddStockDialog(productSummary: summary)),
                    ),
                    const SizedBox(width: 8),
                    _ActionButton(
                      icon: LucideIcons.moreVertical,
                      onTap: () => _showMoreActions(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showMoreActions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.3), borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            ListTile(
              leading: const Icon(LucideIcons.pencil),
              title: const Text('Edit Product'),
              onTap: () {
                Navigator.pop(context);
                showDialog(context: context, builder: (_) => AddProductDialog(initialProduct: summary));
              },
            ),
            ListTile(
              leading: const Icon(LucideIcons.scanLine),
              title: const Text('Barcodes / Labels'),
              onTap: () {
                Navigator.pop(context);
                showDialog(context: context, builder: (_) => BarcodeDialog(productSummary: summary));
              },
            ),
            ListTile(
              leading: const Icon(LucideIcons.trash2, color: Colors.red),
              title: const Text('Delete Product', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmation(context, summary, provider);
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _StockBadge extends StatelessWidget {
  final ProductSummary summary;
  const _StockBadge({required this.summary});

  @override
  Widget build(BuildContext context) {
    final isLow = summary.isLowStockWarning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isLow ? Colors.red : AppColors.ROYAL_ACCENT,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: (isLow ? Colors.red : AppColors.ROYAL_ACCENT).withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            summary.totalStock.toString(),
            style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
          ),
          Text(
            summary.product.unitType.toUpperCase(),
            style: GoogleFonts.inter(color: Colors.white.withOpacity(0.8), fontSize: 8, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;

  const _ActionButton({required this.icon, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: (color ?? Colors.grey.shade400).withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 18, color: color ?? Colors.grey.shade600),
      ),
    );
  }
}
