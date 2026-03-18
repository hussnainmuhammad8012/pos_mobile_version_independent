import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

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

    // Mapping of indexes to screens
    final screens = [
      const DashboardScreen(), // 0
      PosScreen(isVisible: nav.selectedIndex == 1), // 1
      const InventoryScreen(), // 2
      const CustomersScreen(), // 3
      const SuppliersScreen(), // 4
      const TransactionsScreen(), // 5
      const CreditsScreen(), // 6
      const DuesScreen(), // 7
      const AnalyticsScreen(), // 8
      const SettingsScreen(), // 9
      const FeedbackScreen(), // 10
    ];

    // Bottom Nav Items (Most frequent)
    final bottomNavItems = [
      {'icon': LucideIcons.layoutDashboard, 'label': 'Home', 'index': 0},
      {'icon': LucideIcons.monitorUp, 'label': 'POS', 'index': 1},
      {'icon': LucideIcons.package2, 'label': 'Items', 'index': 2},
      {'icon': LucideIcons.receipt, 'label': 'Bills', 'index': 5},
      {'icon': LucideIcons.users, 'label': 'Clients', 'index': 3},
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          _getAppBarTitle(nav.selectedIndex),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.search, size: 20),
            onPressed: () => _showSearchSheet(context),
          ),
          const _NotificationButton(),
          const SizedBox(width: 8),
        ],
      ),
      drawer: const _AppDrawer(),
      body: IndexedStack(
        index: nav.selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _getBottomNavIndex(nav.selectedIndex),
        onTap: (index) => nav.setSelectedIndex(bottomNavItems[index]['index'] as int),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: theme.primaryColor,
        unselectedItemColor: theme.hintColor,
        showUnselectedLabels: true,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        items: bottomNavItems.map((item) => BottomNavigationBarItem(
          icon: Icon(item['icon'] as IconData, size: 22),
          label: item['label'] as String,
        )).toList(),
      ),
    );
  }

  String _getAppBarTitle(int index) {
    switch (index) {
      case 0: return 'Dashboard';
      case 1: return 'Point of Sale';
      case 2: return 'Inventory';
      case 3: return 'Customers';
      case 4: return 'Suppliers';
      case 5: return 'Transactions';
      case 6: return 'Credits';
      case 7: return 'Dues';
      case 8: return 'Analytics';
      case 9: return 'Settings';
      case 10: return 'Feedback';
      default: return 'POS';
    }
  }

  int _getBottomNavIndex(int selectedIndex) {
    if (selectedIndex == 0) return 0;
    if (selectedIndex == 1) return 1;
    if (selectedIndex == 2) return 2;
    if (selectedIndex == 5) return 3;
    if (selectedIndex == 3) return 4;
    return 0; // Default to home if something else is selected via drawer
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
    return Consumer<NotificationProvider>(
      builder: (context, notifications, _) {
        return Stack(
          children: [
            IconButton(
              onPressed: () => showDialog(
                context: context,
                builder: (context) => const NotificationModal(),
              ),
              icon: const Icon(LucideIcons.bell, size: 20),
            ),
            if (notifications.unreadCount > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                  constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                  child: Text(
                    '${notifications.unreadCount}',
                    style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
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
    final settings = context.watch<SettingsProvider>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(auth.currentUser?.username ?? 'Guest'),
            accountEmail: Text(auth.currentUser?.role.toString().split('.').last ?? ''),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white24,
              child: Text(
                auth.currentUser?.username.substring(0, 1).toUpperCase() ?? '?',
                style: const TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            decoration: BoxDecoration(color: theme.primaryColor),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildDrawerItem(context, LucideIcons.truck, 'Suppliers', 4, auth.hasPermission((p) => p.canAccessSuppliers)),
                _buildDrawerItem(context, LucideIcons.landmark, 'Credits', 6, auth.hasPermission((p) => p.canAccessCredits)),
                _buildDrawerItem(context, LucideIcons.wallet, 'Dues', 7, auth.hasPermission((p) => p.canAccessDues)),
                _buildDrawerItem(context, LucideIcons.lineChart, 'Analytics', 8, auth.hasPermission((p) => p.canAccessAnalytics)),
                const Divider(),
                _buildDrawerItem(context, LucideIcons.messageSquare, 'Feedback', 10, true),
                _buildDrawerItem(context, LucideIcons.settings, 'Settings', 9, auth.hasPermission((p) => p.canAccessSettings)),
              ],
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(LucideIcons.logOut, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              auth.logout();
            },
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'v1.0.0 - RaiRoyalsCode',
              style: TextStyle(fontSize: 10, color: theme.hintColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(BuildContext context, IconData icon, String label, int index, bool visible) {
    if (!visible) return const SizedBox.shrink();
    final nav = context.read<NavigationProvider>();
    final selected = nav.selectedIndex == index;

    return ListTile(
      leading: Icon(icon, color: selected ? Theme.of(context).primaryColor : null),
      title: Text(label, style: TextStyle(fontWeight: selected ? FontWeight.bold : null)),
      selected: selected,
      onTap: () {
        nav.setSelectedIndex(index);
        Navigator.pop(context);
      },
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
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Search products, customers...',
                    prefixIcon: const Icon(LucideIcons.search),
                    suffixIcon: _controller.text.isNotEmpty 
                      ? IconButton(icon: const Icon(LucideIcons.x), onPressed: () => setState(() => _controller.clear()))
                      : null,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  onChanged: (val) => context.read<GlobalSearchProvider>().search(val),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Consumer<GlobalSearchProvider>(
              builder: (context, search, _) {
                if (search.isLoading) return const Center(child: CircularProgressIndicator());
                if (search.results.isEmpty && _controller.text.length >= 2) {
                  return const Center(child: Text('No results found'));
                }
                return ListView.builder(
                  itemCount: search.results.length,
                  itemBuilder: (context, index) {
                    final result = search.results[index];
                    return ListTile(
                      leading: Icon(result.type == SearchResultType.product ? LucideIcons.package : LucideIcons.user),
                      title: Text(result.title),
                      subtitle: Text(result.subtitle ?? ''),
                      onTap: () {
                        final nav = context.read<NavigationProvider>();
                        if (result.type == SearchResultType.product) {
                          nav.setSelectedIndex(2);
                        } else {
                          nav.setSelectedIndex(3);
                        }
                        Navigator.pop(context);
                      },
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
