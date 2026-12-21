import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/veya_components.dart';
import '../../core/widgets/veya_illustrations.dart';
import '../../data/models/health_records.dart';
import '../../data/models/test_models.dart';
import '../../data/providers/veya_providers.dart';
import '../../data/repositories/demo_data.dart';

class PcosCompanionScreen extends ConsumerWidget {
  const PcosCompanionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = AppColors.testingAccent(isDark);
    final symptoms = ref
        .watch(symptomsProvider)
        .where((s) => s.domain == SymptomDomain.pcos)
        .toList();
    final tests = ref
        .watch(testRecordsProvider)
        .where((t) => t.category == TestCategory.pcos)
        .toList();
    final reports = ref.watch(reportsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.of(context, 'pcosCompanionFull'))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showPcosLogSheet(context, ref),
        backgroundColor: accent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(AppStrings.of(context, 'logCheckIn')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            padding: EdgeInsets.fromLTRB(
              Responsive.horizontalPadding(context),
              8,
              Responsive.horizontalPadding(context),
              96,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero banner
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                    gradient: LinearGradient(
                      colors: isDark
                          ? [AppColors.darkPrimarySoft, AppColors.darkSurface]
                          : [AppColors.primarySoft, Colors.white],
                    ),
                    border: Border.all(color: AppColors.borderColor(context)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const HormoneMoleculeArtwork(
                        height: 118,
                        variant: ArtworkVariant.pcos,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        AppStrings.of(context, 'beyondCycleCounting'),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Organize metabolic wellness, androgen-related symptoms, ovulatory hormone tests, lab panels, and doctor questions in one calm space.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                Text(
                  AppStrings.of(context, 'keyPillars'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                _pillarCard(
                  context,
                  AppStrings.of(context, 'androgenBalance'),
                  'Skin flares, hair thinning, or excess hair growth can reflect androgen signaling — clinicians evaluate these alongside blood panels.',
                  Icons.wb_twilight_rounded,
                  accent,
                ),
                const SizedBox(height: 10),
                _pillarCard(
                  context,
                  AppStrings.of(context, 'insulinResistance'),
                  'Afternoon energy dips and cravings can be worth discussing with your doctor alongside fasting glucose or HbA1c checks.',
                  Icons.bolt_outlined,
                  accent,
                ),
                const SizedBox(height: 10),
                _pillarCard(
                  context,
                  AppStrings.of(context, 'ovulatoryHealth'),
                  'Longer or unpredictable cycle spacing relates to ovulation patterns rather than just calendar dates.',
                  Icons.autorenew_rounded,
                  accent,
                ),
                const SizedBox(height: 22),

                SectionHeader(
                  title: AppStrings.of(context, 'symptomNotes'),
                  actionLabel: AppStrings.of(context, 'add'),
                  onAction: () => _showPcosLogSheet(context, ref),
                ),
                const SizedBox(height: 10),
                if (symptoms.isEmpty)
                  const EmptyStateView(
                    icon: Icons.edit_note_rounded,
                    title: 'No PCOS check-ins yet',
                    subtitle: 'Tap "Log check-in" to capture symptoms or cycle spacing notes.',
                  )
                else
                  ...symptoms.take(5).map(
                        (s) => Padding(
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
                                        s.symptom,
                                        style: Theme.of(context).textTheme.titleSmall,
                                      ),
                                    ),
                                    Text(
                                      DateFormat('d MMM').format(s.timestamp),
                                      style: Theme.of(context).textTheme.labelSmall,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Severity ${s.severity}/5${s.cycleNote != null ? ' · ${s.cycleNote}' : ''}${s.notes.isNotEmpty ? '\n${s.notes}' : ''}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                const SizedBox(height: 20),

                SectionHeader(
                  title: AppStrings.of(context, 'relatedTestsReports'),
                  actionLabel: AppStrings.of(context, 'scanStrip'),
                  onAction: () => context.push('/scanner/test-pcos-panel'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: VeyaCard(
                        onTap: () => context.push('/test-history'),
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${tests.length}',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(color: accent),
                            ),
                            Text('LH / PdG Logs',
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: VeyaCard(
                        onTap: () => context.push('/reports'),
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${reports.length}',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(color: AppColors.reportsAccent(isDark)),
                            ),
                            Text('Lab Reports',
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                VeyaCard(
                  onTap: () => context.push('/passport'),
                  color: AppColors.softSage(context),
                  child: Row(
                    children: [
                      FeatureIconBadge(
                        icon: Icons.assignment_outlined,
                        backgroundColor: AppColors.cardSurface(context),
                        iconColor: AppColors.learnAccent(isDark),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(AppStrings.of(context, 'consultationPrep'),
                                style: Theme.of(context).textTheme.titleSmall),
                            Text(
                              'Export a Health Passport PDF before your next gynecologist visit.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pillarCard(
    BuildContext context,
    String title,
    String body,
    IconData icon,
    Color accent,
  ) {
    return VeyaCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FeatureIconBadge(
            icon: icon,
            backgroundColor: AppColors.softLavender(context),
            iconColor: accent,
            size: 40,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 3),
                Text(body, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showPcosLogSheet(BuildContext context, WidgetRef ref) {
    String selected = DemoData.pcosSymptomOptions.first;
    double severity = 3;
    final cycleCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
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
                Text('PCOS symptom check-in',
                    style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: DemoData.pcosSymptomOptions
                      .map((s) => ChoiceChip(
                            label: Text(s),
                            selected: selected == s,
                            onSelected: (_) => setState(() => selected = s),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 14),
                Text('Severity: ${severity.round()} / 5',
                    style: Theme.of(ctx).textTheme.titleSmall),
                Slider(
                  value: severity,
                  min: 1,
                  max: 5,
                  divisions: 4,
                  onChanged: (v) => setState(() => severity = v),
                ),
                TextField(
                  controller: cycleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Cycle spacing note (optional)',
                    hintText: 'e.g., 38 days since last bleed',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () async {
                    await ref.read(symptomsProvider.notifier).addSymptom(
                          SymptomEntry(
                            id: 'pcos-${DateTime.now().millisecondsSinceEpoch}',
                            domain: SymptomDomain.pcos,
                            symptom: selected,
                            severity: severity.round(),
                            timestamp: DateTime.now(),
                            cycleNote: cycleCtrl.text.trim().isEmpty
                                ? null
                                : cycleCtrl.text.trim(),
                            notes: noteCtrl.text.trim(),
                          ),
                        );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Save entry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
