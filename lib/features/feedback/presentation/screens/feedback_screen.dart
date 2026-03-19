import 'dart:io';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:file_picker/file_picker.dart';
import 'package:screenshot/screenshot.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/toast_notification.dart';
import '../../application/feedback_service.dart';

enum FeedbackType { positive, negative, neutral }

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _textController = TextEditingController();
  FeedbackType _selectedType = FeedbackType.neutral;
  List<File> _attachments = [];
  bool _isSubmitting = false;

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.any,
    );

    if (result != null) {
      setState(() {
        _attachments.addAll(result.paths.where((p) => p != null).map((p) => File(p!)));
      });
    }
  }

  Future<void> _captureScreenshot() async {
    AppToast.show(context, title: 'Feature Coming', message: 'Full app screenshot capture is being integrated.', type: ToastType.info);
  }

  void _removeAttachment(int index) {
    setState(() {
      _attachments.removeAt(index);
    });
  }

  Future<void> _submitFeedback() async {
    if (_textController.text.isEmpty) {
      AppToast.show(context, title: 'Input Required', message: 'Please provide some details about your feedback.', type: ToastType.warning);
      return;
    }

    setState(() => _isSubmitting = true);

    final service = FeedbackService();
    final success = await service.submitFeedback(
      type: _selectedType.toString().split('.').last,
      content: _textController.text,
      filePaths: _attachments.map((f) => f.path).toList(),
    );

    if (mounted) {
      setState(() => _isSubmitting = false);
      
      if (success) {
        setState(() {
          _textController.clear();
          _attachments.clear();
          _selectedType = FeedbackType.neutral;
        });
        AppToast.show(
          context,
          title: 'Feedback Sent',
          message: 'Thank you! Your feedback has been received.',
          type: ToastType.success,
        );
      } else {
        AppToast.show(
          context,
          title: 'Submission Failed',
          message: 'Could not send feedback. Please check your connection.',
          type: ToastType.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Feedback', style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Help us make Royal POS even better.', 
                style: GoogleFonts.inter(fontSize: 14, color: theme.colorScheme.onSurface.withOpacity(0.5))),
            const SizedBox(height: 32),

            _buildTypeSelector(context),
            const SizedBox(height: 32),

            Text('Your Experience', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.04),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: theme.colorScheme.primary.withOpacity(0.1)),
              ),
              child: TextField(
                controller: _textController,
                maxLines: 10,
                style: GoogleFonts.inter(fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'Describe your experience, report a bug, or suggest a feature...',
                  hintStyle: GoogleFonts.inter(color: theme.colorScheme.onSurface.withOpacity(0.3)),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(20),
                ),
              ),
            ),
            const SizedBox(height: 32),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Attachments', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                TextButton.icon(
                  onPressed: _pickFiles,
                  icon: const Icon(LucideIcons.plus, size: 16),
                  label: const Text('Add Files'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildAttachmentsGrid(context),
            
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitFeedback,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: _isSubmitting 
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Text('Submit Masterpiece Feedback', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeSelector(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _TypeTile(label: 'Love it', icon: LucideIcons.heart, color: Colors.red, isSelected: _selectedType == FeedbackType.positive, onTap: () => setState(() => _selectedType = FeedbackType.positive))),
        const SizedBox(width: 12),
        Expanded(child: _TypeTile(label: 'Neutral', icon: LucideIcons.meh, color: Colors.amber, isSelected: _selectedType == FeedbackType.neutral, onTap: () => setState(() => _selectedType = FeedbackType.neutral))),
        const SizedBox(width: 12),
        Expanded(child: _TypeTile(label: 'Issue', icon: LucideIcons.alertCircle, color: Colors.orange, isSelected: _selectedType == FeedbackType.negative, onTap: () => setState(() => _selectedType = FeedbackType.negative))),
      ],
    );
  }

  Widget _buildAttachmentsGrid(BuildContext context) {
    if (_attachments.isEmpty) {
      return Container(
        height: 100,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Theme.of(context).dividerColor.withOpacity(0.1), style: BorderStyle.none),
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.02),
        ),
        child: Center(
          child: Text('No files attached', style: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2))),
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _attachments.asMap().entries.map((e) => _AttachmentChip(
        file: e.value,
        onDelete: () => _removeAttachment(e.key),
      )).toList(),
    );
  }
}

class _TypeTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeTile({required this.label, required this.icon, required this.color, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? color : theme.dividerColor.withOpacity(0.1), width: 2),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? color : theme.colorScheme.onSurface.withOpacity(0.3), size: 24),
            const SizedBox(height: 8),
            Text(label, style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: isSelected ? color : theme.colorScheme.onSurface.withOpacity(0.5))),
          ],
        ),
      ),
    );
  }
}

class _AttachmentChip extends StatelessWidget {
  final File file;
  final VoidCallback onDelete;
  const _AttachmentChip({required this.file, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(LucideIcons.file, size: 14),
          const SizedBox(width: 8),
          Flexible(child: Text(file.path.split(Platform.pathSeparator).last, style: GoogleFonts.inter(fontSize: 12), overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onDelete,
            child: const Icon(LucideIcons.x, size: 14, color: Colors.red),
          ),
        ],
      ),
    );
  }
}
