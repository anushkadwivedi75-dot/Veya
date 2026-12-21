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
import '../../data/models/test_models.dart';
import '../../data/providers/veya_providers.dart';
import '../../data/repositories/demo_data.dart';

class TestingScreen extends ConsumerWidget {
  const TestingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tests = ref.watch(testRecordsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.of(context, 'hormoneTesting')),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/test-history'),
            icon: const Icon(Icons.history_rounded, size: 18),
            label: Text(AppStrings.of(context, 'history')),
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
                FadeSlideIn(
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isDark
                            ? [AppColors.darkPrimarySoft, AppColors.darkSurface]
                            : [AppColors.primarySoft, Colors.white],
                      ),
                      border: Border.all(color: AppColors.borderColor(context)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const DemoDataBadge(compact: true),
                              const SizedBox(height: 10),
                              Text(
                                AppStrings.of(context, 'smartStripScanner'),
                                style: Theme.of(context).textTheme.headlineMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                AppStrings.of(context, 'testingHeroSub'),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        const TestStripIllustration(
                          width: 38,
                          height: 108,
                          showLabels: true,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                Text(
                  AppStrings.of(context, 'chooseCategory'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),

                ...DemoData.testTypes.map(
                  (testType) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _TestCategoryCard(testType: testType),
                  ),
                ),

                const SizedBox(height: 8),
                SectionHeader(
                  title: AppStrings.of(context, 'recentTestLogs'),
                  actionLabel: AppStrings.of(context, 'seeAll'),
                  onAction: () => context.push('/test-history'),
                ),
                const SizedBox(height: 10),
                if (tests.isEmpty)
                  const EmptyStateView(
                    icon: Icons.biotech_outlined,
                    title: 'No tests logged yet',
                    subtitle: 'Launch the scanner above to create a demo strip reading.',
                  )
                else
                  ...tests.take(3).map(
                        (record) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: VeyaCard(
                            onTap: () => context.push('/test-result', extra: record),
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                FeatureIconBadge(
                                  icon: Icons.science_outlined,
                                  backgroundColor:
                                      record.category == TestCategory.pcos
                                          ? AppColors.softLavender(context)
                                          : AppColors.softRose(context),
                                  iconColor: record.category == TestCategory.pcos
                                      ? AppColors.testingAccent(isDark)
                                      : AppColors.reportsAccent(isDark),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${record.biomarkerCode} · ${record.formattedResult}',
                                        style: Theme.of(context).textTheme.titleSmall,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        DateFormat('d MMM yyyy · h:mm a')
                                            .format(record.timestamp),
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                if (record.isDemoData) const DemoDataBadge(compact: true),
                              ],
                            ),
                          ),
                        ),
                      ),
                const SizedBox(height: 12),
                SoftInfoBanner(
                  icon: Icons.medical_information_outlined,
                  title: AppStrings.of(context, 'importantLimitation'),
                  text: AppStrings.of(context, 'testingLimitationBody'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TestCategoryCard extends StatelessWidget {
  const _TestCategoryCard({required this.testType});
  final TestType testType;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPcos = testType.category == TestCategory.pcos;
    final accent =
        isPcos ? AppColors.testingAccent(isDark) : AppColors.reportsAccent(isDark);
    final softBg = isPcos ? AppColors.softLavender(context) : AppColors.softRose(context);

    return VeyaCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FeatureIconBadge(
                icon: isPcos ? Icons.spa_outlined : Icons.air_rounded,
                backgroundColor: softBg,
                iconColor: accent,
                size: 46,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      testType.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      testType.subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ...testType.biomarkers.map(
                (bm) => VeyaPillTag(
                  label: '${bm.code} · ${bm.name}',
                  backgroundColor: softBg,
                  color: accent,
                ),
              ),
              VeyaPillTag(
                label: 'Read: ${testType.readWindowMinutes}',
                icon: Icons.timer_outlined,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            testType.description,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _showTestInfoSheet(context, testType),
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46)),
                  child: Text(AppStrings.of(context, 'guideAndLimits')),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => context.push('/scanner/${testType.id}'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    minimumSize: const Size(0, 46),
                  ),
                  icon: const Icon(Icons.document_scanner_outlined, size: 18),
                  label: Text(AppStrings.of(context, 'scanStrip')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showTestInfoSheet(BuildContext context, TestType type) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        maxChildSize: 0.92,
        builder: (ctx, scrollCtrl) => ListView(
          controller: scrollCtrl,
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 28),
          children: [
            Text(type.title, style: Theme.of(ctx).textTheme.headlineMedium),
            const SizedBox(height: 12),
            Text('Markers measured', style: Theme.of(ctx).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...type.biomarkers.map(
              (bm) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: VeyaCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${bm.code} — ${bm.name}',
                        style: Theme.of(ctx).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(bm.whatItRepresents, style: Theme.of(ctx).textTheme.bodySmall),
                      const SizedBox(height: 6),
                      Text(
                        'Reference note: ${bm.referenceNote}',
                        style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                              fontStyle: FontStyle.italic,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text('Preparation guidance', style: Theme.of(ctx).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...type.preparationSteps.map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle_outline_rounded, size: 17),
                    const SizedBox(width: 8),
                    Expanded(child: Text(s, style: Theme.of(ctx).textTheme.bodyMedium)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text('Limitations', style: Theme.of(ctx).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...type.limitations.map(
              (l) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline_rounded, size: 17),
                    const SizedBox(width: 8),
                    Expanded(child: Text(l, style: Theme.of(ctx).textTheme.bodyMedium)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                context.push('/scanner/${type.id}');
              },
              icon: const Icon(Icons.document_scanner_outlined),
              label: const Text('Launch Smart Strip Scanner'),
            ),
          ],
        ),
      ),
    );
  }
}
