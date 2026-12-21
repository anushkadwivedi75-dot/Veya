import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_strings.dart';
import '../../core/services/insights_engine.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/accessibility_helpers.dart';
import '../../core/widgets/veya_components.dart';
import '../../data/models/health_records.dart';
import '../../data/providers/veya_providers.dart';
import '../../data/repositories/demo_data.dart';

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  String _selectedMarker = 'LH';
  static const _markers = ['LH', 'PdG', 'FSH', 'E3G'];

  @override
  Widget build(BuildContext context) {
    final tests = ref.watch(testRecordsProvider);
    final symptoms = ref.watch(symptomsProvider);
    final reports = ref.watch(reportsProvider);
    final timeline = ref.watch(healthTimelineProvider);
    final a11y = ref.watch(accessibilityProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = AppColors.insightsAccent(isDark);

    final markerRecords = tests
        .where((t) => t.biomarkerCode == _selectedMarker && t.recordedValue != null)
        .toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    final biomarkerMeta = DemoData.biomarkers.firstWhere(
      (b) => b.code == _selectedMarker,
      orElse: () => DemoData.biomarkers.first,
    );

    final insights = InsightsEngine.generate(
      tests: tests,
      symptoms: symptoms,
      reports: reports,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.of(context, 'hormoneInsights')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: DemoDataBadge(compact: true)),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            padding: EdgeInsets.fromLTRB(
              Responsive.horizontalPadding(context),
              8,
              Responsive.horizontalPadding(context),
              28,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Marker selector
                Text(
                  AppStrings.of(context, 'hormoneHistory'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _markers.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, idx) {
                      final m = _markers[idx];
                      return ChoiceChip(
                        label: Text(m),
                        selected: _selectedMarker == m,
                        onSelected: (_) => setState(() => _selectedMarker = m),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),

                // Chart Card
                FadeSlideIn(
                  child: VeyaCard(
                    padding: const EdgeInsets.fromLTRB(16, 18, 18, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${biomarkerMeta.name} (${biomarkerMeta.code})',
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${AppStrings.of(context, 'unitLabel')}: ${biomarkerMeta.defaultUnit} · ${AppStrings.of(context, 'longitudinalEntries')}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            if (markerRecords.any((r) => r.isDemoData))
                              const DemoDataBadge(compact: true),
                          ],
                        ),
                        const SizedBox(height: 18),
                        if (markerRecords.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 28),
                            child: Center(
                              child: Text('No quantitative entries for this marker yet.'),
                            ),
                          )
                        else if (markerRecords.length == 1)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                              child: Column(
                                children: [
                                  Text(
                                    markerRecords.first.formattedResult,
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayMedium
                                        ?.copyWith(color: accent),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Recorded ${DateFormat('d MMM yyyy').format(markerRecords.first.timestamp)}. Add one more entry to draw a trend line.',
                                    style: Theme.of(context).textTheme.bodySmall,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          SizedBox(
                            height: 210,
                            child: LineChart(
                              LineChartData(
                                gridData: FlGridData(
                                  show: true,
                                  drawVerticalLine: false,
                                  getDrawingHorizontalLine: (v) => FlLine(
                                    color: AppColors.borderColor(context),
                                    strokeWidth: 1,
                                    dashArray: [4, 4],
                                  ),
                                ),
                                borderData: FlBorderData(show: false),
                                titlesData: FlTitlesData(
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 38,
                                      getTitlesWidget: (val, meta) => Text(
                                        val.toStringAsFixed(0),
                                        style: Theme.of(context).textTheme.labelSmall,
                                      ),
                                    ),
                                  ),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      interval: 1,
                                      reservedSize: 28,
                                      getTitlesWidget: (val, meta) {
                                        final i = val.round();
                                        if (i < 0 || i >= markerRecords.length) {
                                          return const SizedBox.shrink();
                                        }
                                        return Padding(
                                          padding: const EdgeInsets.only(top: 6),
                                          child: Text(
                                            DateFormat('d MMM').format(
                                              markerRecords[i].timestamp,
                                            ),
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall
                                                ?.copyWith(fontSize: 10),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                minY: (markerRecords
                                            .map((e) => e.recordedValue!)
                                            .reduce((a, b) => a < b ? a : b) *
                                        0.75)
                                    .floorToDouble(),
                                maxY: (markerRecords
                                            .map((e) => e.recordedValue!)
                                            .reduce((a, b) => a > b ? a : b) *
                                        1.2)
                                    .ceilToDouble(),
                                lineBarsData: [
                                  LineChartBarData(
                                    isCurved: true,
                                    curveSmoothness: 0.28,
                                    color: accent,
                                    barWidth: 3,
                                    dotData: FlDotData(
                                      show: true,
                                      getDotPainter: (spot, p, bar, i) =>
                                          FlDotCirclePainter(
                                        radius: 5,
                                        color: AppColors.cardSurface(context),
                                        strokeWidth: 2.5,
                                        strokeColor: accent,
                                      ),
                                    ),
                                    belowBarData: BarAreaData(
                                      show: true,
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          accent.withValues(alpha: 0.22),
                                          accent.withValues(alpha: 0.01),
                                        ],
                                      ),
                                    ),
                                    spots: List.generate(
                                      markerRecords.length,
                                      (i) => FlSpot(
                                        i.toDouble(),
                                        markerRecords[i].recordedValue!,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              duration: const Duration(milliseconds: 450),
                            ),
                          ),
                        const SizedBox(height: 12),
                        Text(
                          biomarkerMeta.referenceNote,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        if (a11y.blindAccessibility && markerRecords.isNotEmpty)
                          AccessibleChartSummaryTable(
                            title: '${biomarkerMeta.code} (${biomarkerMeta.name})',
                            rows: markerRecords
                                .map(
                                  (r) => AccessibleDataRow(
                                    dateLabel: DateFormat('d MMM yyyy').format(r.timestamp),
                                    valueLabel: r.formattedResult,
                                    note: r.isDemoData
                                        ? '${r.qualitativeLabel} (DEMO DATA)'
                                        : r.qualitativeLabel,
                                  ),
                                )
                                .toList(),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Dedicated journey shortcuts
                Row(
                  children: [
                    Expanded(
                      child: VeyaCard(
                        onTap: () => context.push('/pcos'),
                        color: AppColors.softLavender(context),
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.spa_outlined,
                                color: AppColors.testingAccent(isDark)),
                            const SizedBox(height: 8),
                            Text(AppStrings.of(context, 'pcosCompanion'),
                                style: Theme.of(context).textTheme.titleSmall),
                            Text(AppStrings.of(context, 'symptomsAndPrep'),
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: VeyaCard(
                        onTap: () => context.push('/perimenopause'),
                        color: AppColors.softRose(context),
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.air_rounded,
                                color: AppColors.reportsAccent(isDark)),
                            const SizedBox(height: 8),
                            Text(AppStrings.of(context, 'perimenopauseCompanion'),
                                style: Theme.of(context).textTheme.titleSmall),
                            Text(AppStrings.of(context, 'sleepWarmthLog'),
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Rules-based Contextual Insights
                SectionHeader(
                  title: AppStrings.of(context, 'contextualInsights'),
                  subtitle: AppStrings.of(context, 'observationsOnlySub'),
                ),
                const SizedBox(height: 12),
                ...insights.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: VeyaCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              VeyaPillTag(
                                label: item.category,
                                backgroundColor: AppColors.softLavender(context),
                                color: accent,
                              ),
                              const Spacer(),
                              if (item.isDemoBased)
                                const DemoDataBadge(compact: true),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            item.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.observation,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.educationalContext,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  fontStyle: FontStyle.italic,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Chronological Health Timeline
                SectionHeader(
                  title: AppStrings.of(context, 'healthTimeline'),
                  subtitle: AppStrings.of(context, 'healthTimelineSub'),
                ),
                const SizedBox(height: 12),
                ...timeline.take(10).map((ev) {
                  final color = switch (ev.type) {
                    HealthEventType.test => AppColors.testingAccent(isDark),
                    HealthEventType.symptom => AppColors.insightsAccent(isDark),
                    HealthEventType.report => AppColors.reportsAccent(isDark),
                    HealthEventType.consultation => AppColors.learnAccent(isDark),
                    HealthEventType.note => AppColors.textMuted(context),
                  };
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 24,
                          child: Column(
                            children: [
                              Container(
                                margin: const EdgeInsets.only(top: 14),
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  width: 1.5,
                                  color: AppColors.borderColor(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: VeyaCard(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          ev.title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall,
                                        ),
                                      ),
                                      Text(
                                        DateFormat('d MMM').format(ev.timestamp),
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    ev.subtitle,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
