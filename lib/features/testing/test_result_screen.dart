import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/veya_components.dart';
import '../../core/widgets/veya_illustrations.dart';
import '../../data/models/test_models.dart';

class TestResultScreen extends StatelessWidget {
  const TestResultScreen({super.key, required this.record});

  final TestRecord record;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = switch (record.tone) {
      ReadingTone.calm => AppColors.success,
      ReadingTone.watch => AppColors.warning,
      ReadingTone.neutral => isDark ? AppColors.darkPrimary : AppColors.secondary,
    };

    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.of(context, 'recordedResult'))),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: 620,
            padding: EdgeInsets.fromLTRB(
              Responsive.horizontalPadding(context),
              10,
              Responsive.horizontalPadding(context),
              30,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FadeSlideIn(
                  child: Container(
                    padding: const EdgeInsets.all(22),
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
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            VeyaPillTag(
                              label: AppStrings.testCategoryLabel(
                                record.category,
                                VeyaLangScope.of(context),
                              ),
                              color: accent,
                              backgroundColor: accent.withValues(alpha: 0.14),
                            ),
                            if (record.isDemoData) const DemoDataBadge(),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TestStripIllustration(
                              width: 48,
                              height: 138,
                              testLineIntensity: record.lineIntensity,
                              accentColor: accent,
                            ),
                            const SizedBox(width: 24),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    record.biomarkerCode,
                                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                          color: AppColors.textMuted(context),
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    record.formattedResult,
                                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                          color: accent,
                                        ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    record.qualitativeLabel,
                                    style: Theme.of(context).textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    DateFormat('d MMM yyyy · h:mm a')
                                        .format(record.timestamp),
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                _DetailBlock(
                  title: AppStrings.of(context, 'testAndMarker'),
                  body: '${record.testName}\n${record.biomarkerName} (${record.biomarkerCode})',
                  icon: Icons.biotech_outlined,
                ),
                const SizedBox(height: 12),
                _DetailBlock(
                  title: AppStrings.of(context, 'resultExplanation'),
                  body: record.interpretation,
                  icon: Icons.lightbulb_outline_rounded,
                ),
                const SizedBox(height: 12),
                _DetailBlock(
                  title: AppStrings.of(context, 'manufacturerRefNote'),
                  body: record.referenceInfo,
                  icon: Icons.menu_book_outlined,
                ),
                const SizedBox(height: 12),
                SoftInfoBanner(
                  icon: Icons.warning_amber_rounded,
                  title: AppStrings.of(context, 'limitationsUncertainty'),
                  text: record.limitations,
                  backgroundColor: isDark
                      ? AppColors.darkWarningSoft
                      : AppColors.warningSoft,
                  foregroundColor: AppColors.warning,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => context.go('/learn'),
                        icon: const Icon(Icons.menu_book_outlined, size: 18),
                        label: Text(AppStrings.of(context, 'learnMore')),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => context.go('/insights'),
                        icon: const Icon(Icons.auto_graph_rounded, size: 18),
                        label: Text(AppStrings.of(context, 'viewTrends')),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => context.push('/test-history'),
                  child: Text(AppStrings.of(context, 'openFullHistory')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailBlock extends StatelessWidget {
  const _DetailBlock({
    required this.title,
    required this.body,
    required this.icon,
  });

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return VeyaCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FeatureIconBadge(
            icon: icon,
            backgroundColor: AppColors.subtleSurface(context),
            iconColor: isDark ? AppColors.darkPrimary : AppColors.secondary,
            size: 38,
            radius: 11,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(body, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
