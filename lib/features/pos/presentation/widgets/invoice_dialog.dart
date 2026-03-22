import 'dart:typed_data';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pasteboard/pasteboard.dart';

import '../../../settings/application/settings_provider.dart';
import '../../../../core/models/entities.dart';
import '../../../../core/widgets/toast_notification.dart';
import '../../application/pos_provider.dart';

import '../../data/models/cart_item_model.dart';

class InvoiceDialog extends StatefulWidget {
  final Transaction transaction;
  final List<CartItem> cartItems;

  const InvoiceDialog({
    super.key,
    required this.transaction,
    required this.cartItems,
  });

  @override
  State<InvoiceDialog> createState() => _InvoiceDialogState();
}

class _InvoiceDialogState extends State<InvoiceDialog> {
  final _currencyFormat = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 2);
  bool _isPrinting = false;
  bool _isSharing = false;
  final ScreenshotController _screenshotController = ScreenshotController();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 450,
        constraints: const BoxConstraints(maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Column(
                children: [
                  const Icon(LucideIcons.checkCircle, size: 48, color: Color(0xFF4CAF50)),
                  const SizedBox(height: 16),
                  Text(
                    'Checkout Successful',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Invoice #${widget.transaction.invoiceNumber}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            
            // Receipt Preview
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Screenshot(
                      controller: _screenshotController,
                      child: _buildReceiptDetails(context),
                    ),
                  ],
                ),
              ),
            ),

            // Actions
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isPrinting ? null : _handlePrint,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: theme.colorScheme.onPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                          icon: _isPrinting 
                              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Icon(LucideIcons.printer, size: 18),
                          label: const Text('Print Receipt', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isSharing ? null : _handleShareWhatsApp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF25D366), // WhatsApp Green
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                          icon: _isSharing 
                              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Icon(LucideIcons.messageCircle, size: 18),
                          label: const Text('WhatsApp', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        foregroundColor: theme.colorScheme.secondary,
                      ),
                      child: const Text('Maybe Later (No Receipt)', style: TextStyle(fontWeight: FontWeight.w500)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReceiptDetails(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF262626) : Colors.white,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Store Info
          Consumer<SettingsProvider>(
            builder: (context, settings, _) => Column(
              children: [
                Center(
                  child: Text(
                    settings.storeName.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Text(
                    settings.storeAddress,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(fontSize: 11, color: theme.hintColor),
                  ),
                ),
                Center(
                  child: Text(
                    'PH: ${settings.storePhone}',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(fontSize: 11, color: theme.hintColor),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          
          // Receipt Meta
          _buildReceiptRow('Date', DateFormat('MM/dd/yy HH:mm').format(widget.transaction.createdAt)),
          _buildReceiptRow('Invoice', '#${widget.transaction.invoiceNumber.substring(widget.transaction.invoiceNumber.length - 8)}'),
          if (widget.transaction.customerId != null)
             _buildReceiptRow('Customer ID', widget.transaction.customerId!),
          _buildReceiptRow('Method', widget.transaction.paymentMethod),
          
          const SizedBox(height: 12),
          _dashedDivider(),
          const SizedBox(height: 12),

          // Items
          ...widget.cartItems.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.productName,
                        style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      Text(
                        '${item.quantity} x ${_currencyFormat.format(item.unitPrice)}',
                        style: GoogleFonts.inter(fontSize: 11, color: theme.hintColor),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _currencyFormat.format(item.subtotal),
                  style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ],
            ),
          )),

          const SizedBox(height: 12),
          _dashedDivider(),
          const SizedBox(height: 12),

          // Totals
          _buildTotalRow('Subtotal', widget.transaction.totalAmount),
          if (widget.transaction.tax > 0)
            _buildTotalRow('Tax', widget.transaction.tax),
          if (widget.transaction.discount > 0)
            _buildTotalRow('Discount', -widget.transaction.discount),
            
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'TOTAL',
                style: GoogleFonts.inter(fontWeight: FontWeight.w900, fontSize: 16),
              ),
              Text(
                _currencyFormat.format(widget.transaction.finalAmount),
                style: GoogleFonts.inter(fontWeight: FontWeight.w900, fontSize: 18, color: theme.colorScheme.primary),
              ),
            ],
          ),
          
          if (widget.transaction.creditAmount > 0) ...[
            const SizedBox(height: 12),
            _dashedDivider(),
            const SizedBox(height: 12),
            _buildTotalRow('Paid Cash', widget.transaction.cashPaid),
            _buildTotalRow('Remaining', widget.transaction.creditAmount, isBold: true),
          ],
          
          const SizedBox(height: 24),
          _dashedDivider(),
          const SizedBox(height: 16),
          
          Consumer<SettingsProvider>(
            builder: (context, settings, _) => Center(
              child: Text(
                settings.receiptCustomMessage.isNotEmpty ? settings.receiptCustomMessage : 'THANK YOU FOR YOUR BUSINESS!',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                  color: theme.hintColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dashedDivider() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Flex(
          direction: Axis.horizontal,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            (constraints.constrainWidth() / 8).floor(),
            (index) => SizedBox(
              width: 4,
              height: 1,
              child: DecoratedBox(decoration: BoxDecoration(color: Theme.of(context).dividerColor)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildReceiptRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 12, color: Theme.of(context).hintColor)),
          Text(value, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildTotalRow(String label, double amount, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 13, fontWeight: isBold ? FontWeight.w700 : FontWeight.w500)),
          Text(
            _currencyFormat.format(amount),
            style: GoogleFonts.inter(fontSize: 13, fontWeight: isBold ? FontWeight.w700 : FontWeight.w600),
          ),
        ],
      ),
    );
  }

  // Generate PDF Document
  Future<Uint8List> _generatePdf() async {
    final pdf = pw.Document();
    final settings = context.read<SettingsProvider>();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80, // Thermal printer 80mm roll standard
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Center(
                child: pw.Text(settings.storeName.toUpperCase(), style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
              ),
              pw.Center(
                child: pw.Text(settings.storeAddress, style: const pw.TextStyle(fontSize: 10)),
              ),
              pw.Center(
                child: pw.Text('PH: ${settings.storePhone}', style: const pw.TextStyle(fontSize: 10)),
              ),
              pw.SizedBox(height: 10),
              pw.Center(
                child: pw.Text('STORE RECEIPT', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
              ),
              pw.SizedBox(height: 10),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Invoice:', style: const pw.TextStyle(fontSize: 10)),
                  pw.Text('#${widget.transaction.invoiceNumber}', style: const pw.TextStyle(fontSize: 10)),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                   pw.Text('Date:', style: const pw.TextStyle(fontSize: 10)),
                   pw.Text(DateFormat('MM/dd/yyyy HH:mm').format(widget.transaction.createdAt), style: const pw.TextStyle(fontSize: 10)),
                ],
              ),
              if (widget.transaction.customerId != null)
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Customer ID:', style: const pw.TextStyle(fontSize: 10)),
                    pw.Text(widget.transaction.customerId!, style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
              pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Payment Method:', style: const pw.TextStyle(fontSize: 10)),
                    pw.Text(widget.transaction.paymentMethod, style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
              pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Status:', style: const pw.TextStyle(fontSize: 10)),
                    pw.Text(widget.transaction.paymentStatus, style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
              pw.SizedBox(height: 10),
              pw.Divider(),
              ...widget.cartItems.map((CartItem item) {
                return pw.Container(
                  padding: const pw.EdgeInsets.symmetric(vertical: 2),
                  child: pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Expanded(
                        child: pw.Text(
                          '${item.productName}${item.variantName.isNotEmpty ? " (${item.variantName})" : ""} x${item.quantity}',
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      ),
                      pw.Text(
                        _currencyFormat.format(item.subtotal),
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                );
              }),
              pw.Divider(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Subtotal:', style: const pw.TextStyle(fontSize: 10)),
                  pw.Text(_currencyFormat.format(widget.transaction.totalAmount), style: const pw.TextStyle(fontSize: 10)),
                ],
              ),
              if (widget.transaction.tax > 0)
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Tax:', style: const pw.TextStyle(fontSize: 10)),
                    pw.Text(_currencyFormat.format(widget.transaction.tax), style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
              if (widget.transaction.discount > 0)
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Discount:', style: const pw.TextStyle(fontSize: 10)),
                    pw.Text(_currencyFormat.format(-widget.transaction.discount), style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
              pw.SizedBox(height: 5),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('TOTAL:', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                  pw.Text(_currencyFormat.format(widget.transaction.finalAmount), style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                ],
              ),
              if (widget.transaction.creditAmount > 0) ...[
                pw.Divider(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Cash Paid:', style: const pw.TextStyle(fontSize: 10)),
                    pw.Text(_currencyFormat.format(widget.transaction.cashPaid), style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Remaining Credit:', style: const pw.TextStyle(fontSize: 10)),
                    pw.Text(_currencyFormat.format(widget.transaction.creditAmount), style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
              ],
              pw.SizedBox(height: 20),
              pw.Center(
                child: pw.Text(settings.receiptCustomMessage.isNotEmpty ? settings.receiptCustomMessage : 'Thank you for shopping!', style: pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic)),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  Future<void> _handlePrint() async {
    setState(() => _isPrinting = true);
    try {
      final pdfBytes = await _generatePdf();
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfBytes,
        name: 'Invoice_${widget.transaction.invoiceNumber}',
      );
    } catch (e) {
      if (mounted) {
        AppToast.show(
          context, 
          title: 'Print Failed', 
          message: 'Error: $e',
          type: ToastType.error,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isPrinting = false);
      }
    }
  }

  Future<void> _handleShareWhatsApp() async {
    setState(() => _isSharing = true);
    try {
      final storeName = context.read<SettingsProvider>().storeName;
      // 1. Capture the receipt details as an image
      final imageBytes = await _screenshotController.capture(
        delay: const Duration(milliseconds: 100),
        pixelRatio: 3.0, // High quality for sharing
      );
      
      if (imageBytes == null) throw Exception('Failed to generate receipt image.');

      // 2. Clear clipboard first (optional) and write to pasteboard for fallback
      await Pasteboard.writeImage(imageBytes);

      // 3. Save to temporary file for native sharing
      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final file = File('${tempDir.path}/receipt_$timestamp.png');
      await file.writeAsBytes(imageBytes);

      // 4. Use native share sheet (This is the "Bank Transfer" style sharing)
      // This will open the share drawer. If the user picks WhatsApp, the image 
      // is automatically attached.
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Receipt from $storeName\nInvoice #${widget.transaction.invoiceNumber}',
      );

      // Note: We don't pop the navigator here so the user can see if it worked
      // but we could if needed. 

    } catch (e) {
      if (mounted) {
        AppToast.show(
          context, 
          title: 'Share Failed', 
          message: e.toString(),
          type: ToastType.warning,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }
}
