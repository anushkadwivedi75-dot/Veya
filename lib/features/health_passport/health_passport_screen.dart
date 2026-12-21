import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/services/pdf_export_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/veya_components.dart';
import '../../data/models/health_records.dart';
import '../../data/models/user_profile.dart';
import '../../data/providers/veya_providers.dart';

class HealthPassportScreen extends ConsumerStatefulWidget {
  const HealthPassportScreen({super.key});

  @override
  ConsumerState<HealthPassportScreen> createState() =>
      _HealthPassportScreenState();
}

class _HealthPassportScreenState extends ConsumerState<HealthPassportScreen> {
  bool _includeTests = true;
  bool _includeSymptoms = true;
  bool _includeReports = true;
  bool _includeConsultations = true;
  bool _explicitShareConsent = false;
  bool _exporting = false;

  Future<void> _exportPdf() async {
    if (!_explicitShareConsent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please confirm consent before generating a shareable PDF.'),
        ),
      );
      return;
    }

    setState(() => _exporting = true);
    try {
      final profile = ref.read(sessionProvider).profile;
      final bytes = await PdfExportService.buildHealthPassportPdf(
        profile: profile,
        tests: ref.read(testRecordsProvider),
        symptoms: ref.read(symptomsProvider),
        reports: ref.read(reportsProvider),
        consultations: ref.read(consultationsProvider),
        includeTests: _includeTests,
        includeSymptoms: _includeSymptoms,
        includeReports: _includeReports,
        includeConsultations: _includeConsultations,
      );
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'veya_health_passport_${DateFormat('yyyyMMdd').format(DateTime.now())}.pdf',
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open PDF share sheet on this platform.')),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  void _addConsultationNote() {
    final docCtrl = TextEditingController();
    final specCtrl = TextEditingController(text: 'Gynecology');
    final noteCtrl = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          22,
          6,
          22,
          MediaQuery.viewInsetsOf(ctx).bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Add consultation note',
                  style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextField(
                controller: docCtrl,
                decoration: const InputDecoration(labelText: 'Clinician name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: specCtrl,
                decoration: const InputDecoration(labelText: 'Specialty'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: noteCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Summary & next steps',
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  if (docCtrl.text.trim().isEmpty) return;
                  await ref
                      .read(consultationsProvider.notifier)
                      .addConsultation(
                        ConsultationRecord(
                          id: 'con-${DateTime.now().millisecondsSinceEpoch}',
                          clinicianName: docCtrl.text.trim(),
                          specialty: specCtrl.text.trim(),
                          date: DateTime.now(),
                          notes: noteCtrl.text.trim(),
                        ),
                      );
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Save consultation'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(sessionProvider).profile;
    final tests = ref.watch(testRecordsProvider);
    final symptoms = ref.watch(symptomsProvider);
    final reports = ref.watch(reportsProvider);
    final consultations = ref.watch(consultationsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.of(context, 'healthPassport'))),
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
                VeyaCard(
                  color: AppColors.softLavender(context),
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              profile.name,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                          ),
                          const DemoDataBadge(compact: true),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${AppStrings.of(context, 'ageGroup')}: ${profile.ageGroup} · ${AppStrings.of(context, 'focusLabel')}: ${AppStrings.interestLabel(profile.primaryInterest, VeyaLangScope.of(context))}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      if (profile.medications.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Medications: ${profile.medications.join(', ')}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Text(
                  AppStrings.of(context, 'selectPdfSections'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                VeyaCard(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Column(
                    children: [
                      CheckboxListTile(
                        value: _includeTests,
                        onChanged: (v) =>
                            setState(() => _includeTests = v ?? true),
                        title: Text('${AppStrings.of(context, 'testRecordsItem')} (${tests.length})'),
                      ),
                      const Divider(),
                      CheckboxListTile(
                        value: _includeSymptoms,
                        onChanged: (v) =>
                            setState(() => _includeSymptoms = v ?? true),
                        title: Text('${AppStrings.of(context, 'symptomHistoryItem')} (${symptoms.length})'),
                      ),
                      const Divider(),
                      CheckboxListTile(
                        value: _includeReports,
                        onChanged: (v) =>
                            setState(() => _includeReports = v ?? true),
                        title: Text('${AppStrings.of(context, 'uploadedReportsItem')} (${reports.length})'),
                      ),
                      const Divider(),
                      CheckboxListTile(
                        value: _includeConsultations,
                        onChanged: (v) =>
                            setState(() => _includeConsultations = v ?? true),
                        title: Text(
                            '${AppStrings.of(context, 'consultationNotesItem')} (${consultations.length})'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _explicitShareConsent,
                  onChanged: (v) =>
                      setState(() => _explicitShareConsent = v ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    AppStrings.of(context, 'pdfShareConsent'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                const SizedBox(height: 12),

                ElevatedButton.icon(
                  onPressed: _exporting ? null : _exportPdf,
                  icon: _exporting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.picture_as_pdf_outlined),
                  label: Text(
                    _exporting
                        ? AppStrings.of(context, 'generatingPdf')
                        : AppStrings.of(context, 'exportPdfBtn'),
                  ),
                ),
                const SizedBox(height: 24),

                SectionHeader(
                  title: AppStrings.of(context, 'consultationNotesItem'),
                  actionLabel: AppStrings.of(context, 'addNote'),
                  onAction: _addConsultationNote,
                ),
                const SizedBox(height: 10),
                if (consultations.isEmpty)
                  const EmptyStateView(
                    icon: Icons.medical_services_outlined,
                    title: 'No consultation notes yet',
                    subtitle: 'Save takeaways from gynecologist visits here.',
                  )
                else
                  ...consultations.map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: VeyaCard(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    c.clinicianName,
                                    style: Theme.of(context).textTheme.titleSmall,
                                  ),
                                ),
                                Text(
                                  DateFormat('d MMM yyyy').format(c.date),
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                              ],
                            ),
                            Text(
                              c.specialty,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              c.notes,
                              style: Theme.of(context).textTheme.bodyMedium,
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
}
