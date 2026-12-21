import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/veya_components.dart';
import '../../data/models/health_records.dart';
import '../../data/providers/veya_providers.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  bool _uploading = false;

  Future<void> _uploadPdf() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      if (files.isEmpty) return;
      final file = files.first;
      await _processNewReport(
        title: file.name.replaceAll('.pdf', '').replaceAll('_', ' '),
        fileName: file.name,
        fileType: 'PDF',
        filePath: file.path,
      );
    } catch (_) {
      await _showManualReportDialog();
    }
  }

  Future<void> _uploadImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;
      await _processNewReport(
        title: 'Lab Report Photo',
        fileName: picked.name,
        fileType: 'IMAGE',
        filePath: picked.path,
      );
    } catch (_) {
      await _showManualReportDialog();
    }
  }

  Future<void> _processNewReport({
    required String title,
    required String fileName,
    required String fileType,
    String? filePath,
  }) async {
    setState(() => _uploading = true);
    final report = await ref.read(ocrReportServiceProvider).processUploadedReport(
          title: title,
          labName: 'External Laboratory',
          fileName: fileName,
          fileType: fileType,
          filePath: filePath,
        );
    await ref.read(reportsProvider.notifier).addReport(report);
    if (!mounted) return;
    setState(() => _uploading = false);
    _showReportDetailSheet(context, report);
  }

  Future<void> _showManualReportDialog() async {
    final titleCtrl = TextEditingController();
    final labCtrl = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          22,
          6,
          22,
          MediaQuery.viewInsetsOf(ctx).bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Add report entry', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Report title',
                hintText: 'e.g., Thyroid & Metabolic Panel',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: labCtrl,
              decoration: const InputDecoration(
                labelText: 'Laboratory name',
                hintText: 'e.g., City Diagnostics',
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await _processNewReport(
                  title: titleCtrl.text.trim(),
                  fileName: 'manual_report_entry.pdf',
                  fileType: 'PDF',
                );
              },
              child: const Text('Create editable report record'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reports = ref.watch(reportsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = AppColors.reportsAccent(isDark);

    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.of(context, 'medicalReports'))),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            padding: EdgeInsets.fromLTRB(
              Responsive.horizontalPadding(context),
              8,
              Responsive.horizontalPadding(context),
              30,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SoftInfoBanner(
                  icon: Icons.document_scanner_outlined,
                  backgroundColor: AppColors.softRose(context),
                  foregroundColor: accent,
                  title: AppStrings.of(context, 'ocrPrototypeTitle'),
                  text: AppStrings.of(context, 'ocrPrototypeBody'),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _uploading ? null : _uploadPdf,
                        style: ElevatedButton.styleFrom(backgroundColor: accent),
                        icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                        label: Text(AppStrings.of(context, 'uploadPdf')),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _uploading ? null : _uploadImage,
                        icon: const Icon(Icons.image_outlined, size: 18),
                        label: Text(AppStrings.of(context, 'uploadPhoto')),
                      ),
                    ),
                  ],
                ),
                if (_uploading) ...[
                  const SizedBox(height: 14),
                  const LoadingSkeleton(height: 62, radius: 16),
                ],
                const SizedBox(height: 22),

                SectionHeader(
                  title: AppStrings.of(context, 'storedReports'),
                  subtitle: '${reports.length} ${AppStrings.of(context, 'reportsLabel')}',
                  actionLabel: AppStrings.of(context, 'manualEntry'),
                  onAction: _showManualReportDialog,
                ),
                const SizedBox(height: 10),

                if (reports.isEmpty)
                  EmptyStateView(
                    icon: Icons.folder_open_rounded,
                    title: 'No medical reports stored',
                    subtitle: 'Upload a lab PDF or image to organize terminology alongside your timeline.',
                    actionLabel: 'Add manually',
                    onAction: _showManualReportDialog,
                  )
                else
                  ...reports.map(
                    (r) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: VeyaCard(
                        onTap: () => _showReportDetailSheet(context, r),
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FeatureIconBadge(
                              icon: r.fileType == 'PDF'
                                  ? Icons.picture_as_pdf_outlined
                                  : Icons.image_outlined,
                              backgroundColor: AppColors.softRose(context),
                              iconColor: accent,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          r.title,
                                          style: Theme.of(context).textTheme.titleSmall,
                                        ),
                                      ),
                                      if (r.isDemoData)
                                        const DemoDataBadge(compact: true),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${r.labName} · ${DateFormat('d MMM yyyy').format(r.reportDate)}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      VeyaPillTag(
                                        label: '${r.extractedFields.length} ${AppStrings.of(context, 'fieldsLabel')}',
                                      ),
                                      if (r.extractedFields
                                          .any((f) => f.needsReview))
                                        VeyaPillTag(
                                          label: AppStrings.of(context, 'needsReview'),
                                          color: AppColors.warning,
                                          backgroundColor: isDark
                                              ? AppColors.darkWarningSoft
                                              : AppColors.warningSoft,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showReportDetailSheet(BuildContext context, MedicalReport initial) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final report = ref
              .watch(reportsProvider)
              .firstWhere((r) => r.id == initial.id, orElse: () => initial);

          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.78,
            maxChildSize: 0.94,
            builder: (ctx, scrollCtrl) => ListView(
              controller: scrollCtrl,
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 28),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        report.title,
                        style: Theme.of(ctx).textTheme.headlineMedium,
                      ),
                    ),
                    if (report.isDemoData) const DemoDataBadge(compact: true),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${report.labName} · ${report.fileName} (${report.fileType})',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                SoftInfoBanner(
                  title: AppStrings.of(ctx, 'plainLangSummary'),
                  icon: Icons.translate_rounded,
                  text: report.aiSummary,
                ),
                const SizedBox(height: 18),
                Text(
                  AppStrings.of(ctx, 'extractedFields'),
                  style: Theme.of(ctx).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                ...report.extractedFields.map(
                  (field) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: VeyaCard(
                      onTap: () => _editFieldDialog(ctx, ref, report, field),
                      padding: const EdgeInsets.all(14),
                      borderColor: field.needsReview
                          ? AppColors.warning
                          : AppColors.borderColor(ctx),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  field.testName,
                                  style: Theme.of(ctx).textTheme.titleSmall,
                                ),
                              ),
                              if (field.needsReview)
                                const VeyaPillTag(
                                  label: 'Verify',
                                  color: AppColors.warning,
                                ),
                              const SizedBox(width: 6),
                              const Icon(Icons.edit_outlined, size: 17),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            field.value.isEmpty
                                ? 'Not extracted — tap to enter manually'
                                : '${field.value} ${field.unit}',
                            style: Theme.of(ctx).textTheme.bodyLarge,
                          ),
                          Text(
                            'Lab reference: ${field.referenceRange}',
                            style: Theme.of(ctx).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            field.plainLanguageNote,
                            style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                                  fontStyle: FontStyle.italic,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () async {
                    await ref.read(reportsProvider.notifier).deleteReport(report.id);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  style: TextButton.styleFrom(foregroundColor: AppColors.error),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Remove report'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _editFieldDialog(
    BuildContext context,
    WidgetRef ref,
    MedicalReport report,
    ExtractedLabField field,
  ) {
    final nameCtrl = TextEditingController(text: field.testName);
    final valCtrl = TextEditingController(text: field.value);
    final unitCtrl = TextEditingController(text: field.unit);
    final refCtrl = TextEditingController(text: field.referenceRange);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Verify / Edit Field'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Test / Marker name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: valCtrl,
                decoration: const InputDecoration(labelText: 'Printed value'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: unitCtrl,
                decoration: const InputDecoration(labelText: 'Unit'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: refCtrl,
                decoration: const InputDecoration(labelText: 'Lab reference range'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(96, 42)),
            onPressed: () async {
              final updatedFields = report.extractedFields.map((f) {
                if (f.id != field.id) return f;
                return f.copyWith(
                  testName: nameCtrl.text.trim(),
                  value: valCtrl.text.trim(),
                  unit: unitCtrl.text.trim(),
                  referenceRange: refCtrl.text.trim(),
                  needsReview: false,
                );
              }).toList();
              await ref
                  .read(reportsProvider.notifier)
                  .updateReport(report.copyWith(extractedFields: updatedFields));
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
