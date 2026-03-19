// lib/features/inventory/presentation/stock_movement_screen.dart
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/widgets/glass_header.dart';
import '../application/stock_provider.dart';
import 'widgets/stock_tab.dart'; // Reuse the stock tab widget or create a more detailed one

class StockMovementScreen extends StatelessWidget {
  static const routeName = '/stock-movements';

  const StockMovementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: const StockTab(), // Reusing the StockTab widget for the full screen view
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {}, // Trigger Receive Stock Dialog
        label: const Text('Receive Stock'),
        icon: const Icon(LucideIcons.plusCircle),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }
}
