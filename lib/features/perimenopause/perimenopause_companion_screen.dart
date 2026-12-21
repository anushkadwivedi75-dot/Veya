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

class PerimenopauseCompanionScreen extends ConsumerWidget {
  const PerimenopauseCompanionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = AppColors.reportsAccent(isDark);
    final symptoms = ref
        .watch(symptomsProvider)
        .where((s) => s.domain == SymptomDomain.perimenopause)
        .toList();
    final tests = ref
        .watch(testRecordsProvider)
        .where((t) => t.category == TestCategory.perimenopause)
        .toList();

    final sleepEntries =
        symptoms.where((s) => s.sleepHours != null).map((s) => s.sleepHours!).toList();
    final avgSleep = sleepEntries.isEmpty
        ? null
        : sleepEntries.reduce((a, b) => a + b) / sleepEntries.length;

    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.of(context, 'periCompanionFull'))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showPerimenopauseLogSheet(context, ref),
        backgroundColor: accent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(AppStrings.of(context, 'logTransition')),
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
                // Dusty rose hero banner
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                    gradient: LinearGradient(
                      colors: isDark
                          ? [AppColors.darkRoseSoft, AppColors.darkSurface]
                          : [AppColors.roseSoft, Colors.white],
                    ),
                    border: Border.all(color: AppColors.borderColor(context)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const HormoneMoleculeArtwork(
                        height: 118,
                        variant: ArtworkVariant.perimenopause,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        AppStrings.of(context, 'navigatingTransition'),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Record hot flushes, sleep quality, mood, energy, and shifting patterns alongside FSH and E3G test history.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Quick overview stats (strictly from logged entries)
                Row(
                  children: [
                    Expanded(
                      child: VeyaCard(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              avgSleep != null
                                  ? '${avgSleep.toStringAsFixed(1)} hrs'
                                  : '--',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(color: accent),
                            ),
                            Text(AppStrings.of(context, 'avgLoggedSleep'),
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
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
                                  ?.copyWith(color: AppColors.testingAccent(isDark)),
                            ),
                            Text('FSH / E3G Logs',
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                SectionHeader(
                  title: AppStrings.of(context, 'hotFlushJournal'),
                  actionLabel: AppStrings.of(context, 'add'),
                  onAction: () => _showPerimenopauseLogSheet(context, ref),
                ),
                const SizedBox(height: 10),
                if (symptoms.isEmpty)
                  const EmptyStateView(
                    icon: Icons.bedtime_outlined,
                    title: 'No entries yet',
                    subtitle: 'Track hot flushes, sleep hours, mood, or energy dips here.',
                  )
                else
                  ...symptoms.take(6).map(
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
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    VeyaPillTag(
                                      label: 'Intensity ${s.severity}/5',
                                      backgroundColor: AppColors.softRose(context),
                                      color: accent,
                                    ),
                                    if (s.sleepHours != null)
                                      VeyaPillTag(
                                        label: '${s.sleepHours!.toStringAsFixed(1)}h sleep',
                                        icon: Icons.bedtime_outlined,
                                      ),
                                    if (s.moodLabel != null && s.moodLabel!.isNotEmpty)
                                      VeyaPillTag(label: 'Mood: ${s.moodLabel}'),
                                    if (s.energyLevel != null)
                                      VeyaPillTag(label: 'Energy ${s.energyLevel}/5'),
                                  ],
                                ),
                                if (s.notes.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(s.notes,
                                      style: Theme.of(context).textTheme.bodySmall),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                const SizedBox(height: 18),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            context.push('/scanner/test-peri-panel'),
                        icon: const Icon(Icons.document_scanner_outlined, size: 18),
                        label: const Text('Scan FSH/E3G'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => context.push('/passport'),
                        style: ElevatedButton.styleFrom(backgroundColor: accent),
                        icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                        label: Text(AppStrings.of(context, 'clinicSummary')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showPerimenopauseLogSheet(BuildContext context, WidgetRef ref) {
    String selected = DemoData.perimenopauseSymptomOptions.first;
    double severity = 2;
    double sleepHours = 6.5;
    double energy = 3;
    String mood = 'Calm';
    final noteCtrl = TextEditingController();
    const moods = ['Calm', 'Tired', 'Reflective', 'Irritable', 'Focused'];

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
                Text('Perimenopause check-in',
                    style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: DemoData.perimenopauseSymptomOptions
                      .map((s) => ChoiceChip(
                            label: Text(s),
                            selected: selected == s,
                            onSelected: (_) => setState(() => selected = s),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 14),
                Text('Intensity: ${severity.round()} / 5',
                    style: Theme.of(ctx).textTheme.titleSmall),
                Slider(
                  value: severity,
                  min: 1,
                  max: 5,
                  divisions: 4,
                  onChanged: (v) => setState(() => severity = v),
                ),
                Text('Sleep duration: ${sleepHours.toStringAsFixed(1)} hours',
                    style: Theme.of(ctx).textTheme.titleSmall),
                Slider(
                  value: sleepHours,
                  min: 2,
                  max: 11,
                  divisions: 18,
                  onChanged: (v) => setState(() => sleepHours = v),
                ),
                Text('Energy level: ${energy.round()} / 5',
                    style: Theme.of(ctx).textTheme.titleSmall),
                Slider(
                  value: energy,
                  min: 1,
                  max: 5,
                  divisions: 4,
                  onChanged: (v) => setState(() => energy = v),
                ),
                Text('Mood', style: Theme.of(ctx).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: moods
                      .map((m) => ChoiceChip(
                            label: Text(m),
                            selected: mood == m,
                            onSelected: (_) => setState(() => mood = m),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Notes / menstrual pattern changes (optional)',
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () async {
                    await ref.read(symptomsProvider.notifier).addSymptom(
                          SymptomEntry(
                            id: 'peri-${DateTime.now().millisecondsSinceEpoch}',
                            domain: SymptomDomain.perimenopause,
                            symptom: selected,
                            severity: severity.round(),
                            sleepHours: sleepHours,
                            energyLevel: energy.round(),
                            moodLabel: mood,
                            timestamp: DateTime.now(),
                            notes: noteCtrl.text.trim(),
                          ),
                        );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Save check-in'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
