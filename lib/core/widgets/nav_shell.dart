import 'dart:io';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/pos/presentation/pos_screen.dart';
import '../../features/inventory/presentation/inventory_screen.dart';
import '../../features/customers/presentation/customers_screen.dart';
import '../../features/suppliers/presentation/suppliers_screen.dart';
import '../../features/transactions/presentation/transactions_screen.dart';
import '../../features/analytics/presentation/analytics_screen.dart';
import '../../features/customers/presentation/credits_screen.dart';
import '../../features/suppliers/presentation/dues_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/feedback/presentation/screens/feedback_screen.dart';
import '../../features/settings/application/settings_provider.dart';
import '../features/notifications/application/notification_provider.dart';
import '../features/notifications/presentation/widgets/notification_modal.dart';
import '../theme/app_theme.dart';
import '../application/navigation_provider.dart';
import '../application/global_search_provider.dart';
import '../../features/auth/application/auth_provider.dart';

class NavShell extends StatelessWidget {
  static const routeName = '/';
  const NavShell({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavigationProvider>();
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();

    final List<Widget> screens = [
      const DashboardScreen(), // 0
      PosScreen(isVisible: nav.selectedIndex == 1), // 1
      InventoryScreen(), // 2
      const CustomersScreen(), // 3
      const SuppliersScreen(), // 4
      const TransactionsScreen(), // 5
      const CreditsScreen(), // 6
      const DuesScreen(), // 7
      const AnalyticsScreen(), // 8
      const SettingsScreen(), // 9
      const FeedbackScreen(), // 10
    ];

    final bottomNavItems = [
      {'icon': LucideIcons.home, 'activeIcon': LucideIcons.home, 'label': 'Home', 'index': 0},
      {'icon': LucideIcons.scan, 'activeIcon': LucideIcons.scan, 'label': 'POS', 'index': 1},
      {'icon': LucideIcons.package2, 'activeIcon': LucideIcons.package2, 'label': 'Stock', 'index': 2},
      {'icon': LucideIcons.fileText, 'activeIcon': LucideIcons.fileText, 'label': 'Bills', 'index': 5},
      {'icon': LucideIcons.users, 'activeIcon': LucideIcons.users, 'label': 'Clients', 'index': 3},
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      extendBody: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface.withOpacity(0.8),
            border: Border(bottom: BorderSide(color: theme.dividerColor.withOpacity(0.05))),
          ),
          child: ClipRRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                scrolledUnderElevation: 0,
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getAppBarTitle(nav.selectedIndex),
                      style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    Text(
                      _getAppBarSubtitle(nav.selectedIndex),
                      style: GoogleFonts.inter(fontSize: 11, color: theme.colorScheme.onSurface.withOpacity(0.5)),
                    ),
                  ],
                ),
                actions: [
                  _HeaderAction(
                    icon: LucideIcons.search,
                    onTap: () => _showSearchSheet(context),
                  ),
                  const _NotificationButton(),
                  const SizedBox(width: 16),
                ],
              ),
            ),
          ),
        ),
      ),
      drawer: const _AppDrawer(),
      body: IndexedStack(
        index: nav.selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: _ModernBottomNav(
        selectedIndex: _getBottomNavIndex(nav.selectedIndex),
        onTap: (index) => nav.setSelectedIndex(bottomNavItems[index]['index'] as int),
        items: bottomNavItems,
      ),
    );
  }

  String _getAppBarTitle(int index) {
    switch (index) {
      case 0: return 'Overview';
      case 1: return 'POS Console';
      case 2: return 'Inventory';
      case 3: return 'Customer Base';
      case 4: return 'Suppliers';
      case 5: return 'All Payments';
      case 6: return 'Credit Book';
      case 7: return 'Dues Ledger';
      case 8: return 'Analytics';
      case 9: return 'Settings';
      case 10: return 'Support';
      default: return 'Store';
    }
  }

  String _getAppBarSubtitle(int index) {
    switch (index) {
      case 0: return 'Performance at a glance';
      case 1: return 'Quick checkout & scan';
      case 2: return 'Manage your products';
      case 3: return 'Relationships & loyalty';
      case 4: return 'Supplier management';
      case 5: return 'Transaction history';
      case 6: return 'Unpaid customer balances';
      case 7: return 'Pending supplier dues';
      case 8: return 'Detailed business insights';
      case 9: return 'Configure your app';
      case 10: return 'Get help or provide feedback';
      default: return 'RaiRoyals POS';
    }
  }

  int _getBottomNavIndex(int selectedIndex) {
    if (selectedIndex == 0) return 0;
    if (selectedIndex == 1) return 1;
    if (selectedIndex == 2) return 2;
    if (selectedIndex == 5) return 3;
    if (selectedIndex == 3) return 4;
    return 0; 
  }

  void _showSearchSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _GlobalSearchSheet(),
    );
  }
}

class _NotificationButton extends StatelessWidget {
  const _NotificationButton();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer<NotificationProvider>(
      builder: (context, notifications, _) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.05),
            shape: BoxShape.circle,
          ),
          child: Stack(
            children: [
              IconButton(
                onPressed: () => showDialog(
                  context: context,
                  builder: (context) => const NotificationModal(),
                ),
                icon: Icon(LucideIcons.bell, size: 18, color: theme.colorScheme.onSurface.withOpacity(0.7)),
                visualDensity: VisualDensity.compact,
              ),
              if (notifications.unreadCount > 0)
                Positioned(
                  right: 12,
                  top: 12,
                  child: Container(
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    constraints: const BoxConstraints(minWidth: 6, minHeight: 6),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _AppDrawer extends StatelessWidget {
  const _AppDrawer();

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavigationProvider>();
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);

    return Drawer(
      backgroundColor: theme.scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
      child: Column(
        children: [
          _buildDrawerHeader(context, auth, theme),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                _buildDrawerItem(context, LucideIcons.truck, 'Suppliers', 4, auth.hasPermission((p) => p.canAccessSuppliers)),
                _buildDrawerItem(context, LucideIcons.landmark, 'Credits', 6, auth.hasPermission((p) => p.canAccessCredits)),
                _buildDrawerItem(context, LucideIcons.wallet, 'Dues', 7, auth.hasPermission((p) => p.canAccessDues)),
                _buildDrawerItem(context, LucideIcons.barChart4, 'Analytics', 8, auth.hasPermission((p) => p.canAccessAnalytics)),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Divider(),
                ),
                _buildDrawerItem(context, LucideIcons.helpCircle, 'Support', 10, true),
                _buildDrawerItem(context, LucideIcons.settings, 'Settings', 9, auth.hasPermission((p) => p.canAccessSettings)),
              ],
            ),
          ),
          const Divider(),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            leading: const Icon(LucideIcons.logOut, color: Colors.red),
            title: Text('Sign Out', style: GoogleFonts.inter(color: Colors.red, fontWeight: FontWeight.w600)),
            onTap: () {
              Navigator.pop(context);
              auth.logout();
            },
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              'v 1.0.0 • RaiRoyalsCode',
              style: GoogleFonts.inter(fontSize: 10, color: theme.colorScheme.onSurface.withOpacity(0.4), fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerHeader(BuildContext context, AuthProvider auth, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.only(top: 60, left: 24, right: 24, bottom: 32),
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withOpacity(0.03),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2), width: 2),
            ),
            child: CircleAvatar(
              radius: 32,
              backgroundColor: theme.colorScheme.primary,
              child: Text(
                auth.currentUser?.username.substring(0, 1).toUpperCase() ?? '?',
                style: GoogleFonts.outfit(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            auth.currentUser?.username ?? 'Guest Member',
            style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              auth.currentUser?.role.toString().split('.').last.toUpperCase() ?? 'UNASSIGNED',
              style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: theme.colorScheme.primary, letterSpacing: 1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(BuildContext context, IconData icon, String label, int index, bool visible) {
    if (!visible) return const SizedBox.shrink();
    final nav = context.read<NavigationProvider>();
    final theme = Theme.of(context);
    final selected = nav.selectedIndex == index;

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(icon, color: selected ? theme.colorScheme.primary : theme.colorScheme.onSurface.withOpacity(0.6)),
        title: Text(
          label, 
          style: GoogleFonts.inter(
            fontWeight: selected ? FontWeight.bold : FontWeight.w500,
            color: selected ? theme.colorScheme.primary : theme.colorScheme.onSurface,
          )
        ),
        selected: selected,
        selectedTileColor: theme.colorScheme.primary.withOpacity(0.08),
        onTap: () {
          nav.setSelectedIndex(index);
          Navigator.pop(context);
        },
      ),
    );
  }
}

class _GlobalSearchSheet extends StatefulWidget {
  const _GlobalSearchSheet();

  @override
  State<_GlobalSearchSheet> createState() => _GlobalSearchSheetState();
}

class _GlobalSearchSheetState extends State<_GlobalSearchSheet> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(color: theme.colorScheme.onSurface.withOpacity(0.1), borderRadius: BorderRadius.circular(2)),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Search stock or clients...',
                    prefixIcon: const Icon(LucideIcons.search, size: 20),
                    suffixIcon: _controller.text.isNotEmpty 
                      ? IconButton(icon: const Icon(LucideIcons.x, size: 16), onPressed: () => setState(() => _controller.clear()))
                      : null,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onChanged: (val) => context.read<GlobalSearchProvider>().search(val),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: GoogleFonts.inter(fontWeight: FontWeight.w600))),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Consumer<GlobalSearchProvider>(
              builder: (context, search, _) {
                if (search.isLoading) return const Center(child: CircularProgressIndicator());
                if (search.results.isEmpty && _controller.text.length >= 2) {
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(LucideIcons.frown, size: 48, color: theme.colorScheme.onSurface.withOpacity(0.2)),
                      const SizedBox(height: 16),
                      Text('No matches found', style: GoogleFonts.inter(color: theme.colorScheme.onSurface.withOpacity(0.4))),
                    ],
                  );
                }
                return ListView.builder(
                  itemCount: search.results.length,
                  itemBuilder: (context, index) {
                    final result = search.results[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: theme.dividerTheme.color!),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                          child: Icon(result.type == SearchResultType.product ? LucideIcons.package : LucideIcons.user, size: 18, color: theme.colorScheme.primary),
                        ),
                        title: Text(result.title, style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                        subtitle: Text(result.subtitle ?? '', style: GoogleFonts.inter(fontSize: 12)),
                        onTap: () {
                          final nav = context.read<NavigationProvider>();
                          if (result.type == SearchResultType.product) {
                            nav.setSelectedIndex(2);
                          } else {
                            nav.setSelectedIndex(3);
                          }
                          Navigator.pop(context);
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderAction({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withOpacity(0.05),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon, size: 18, color: theme.colorScheme.onSurface.withOpacity(0.7)),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

class _ModernBottomNav extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTap;
  final List<Map<String, dynamic>> items;

  const _ModernBottomNav({
    required this.selectedIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      height: 70 + bottomPadding,
      padding: EdgeInsets.fromLTRB(16, 8, 16, 8 + bottomPadding),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(top: BorderSide(color: theme.dividerColor.withOpacity(0.05))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final isSelected = selectedIndex == index;
          return InkWell(
            onTap: () => onTap(index),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? theme.colorScheme.primary.withOpacity(0.1) : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isSelected ? items[index]['activeIcon'] as IconData : items[index]['icon'] as IconData,
                    color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface.withOpacity(0.4),
                    size: 20,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    items[index]['label'] as String,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface.withOpacity(0.4),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
