import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/veya_components.dart';
import '../../data/providers/veya_providers.dart';

/// Hub screen for the 5th bottom tab ("My Health").
class MyHealthHubScreen extends ConsumerWidget {
  const MyHealthHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(sessionProvider).profile;
    final tests = ref.watch(testRecordsProvider);
    final reports = ref.watch(reportsProvider);
    final symptoms = ref.watch(symptomsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.of(context, 'myHealth')),
        actions: [
          IconButton(
            tooltip: AppStrings.of(context, 'profileSettings'),
            onPressed: () => context.push('/profile'),
            icon: const Icon(Icons.settings_outlined),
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
                // Profile summary card
                VeyaCard(
                  onTap: () => context.push('/profile'),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: AppColors.softLavender(context),
                        child: Text(
                          profile.initials,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: isDark
                                    ? AppColors.darkPrimary
                                    : AppColors.secondary,
                              ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(profile.name,
                                style: Theme.of(context).textTheme.titleMedium),
                            Text(
                              '${profile.ageGroup} · ${profile.email}',
                              style: Theme.of(context).textTheme.bodySmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Record count overview
                Row(
                  children: [
                    _CountChip(
                      label: AppStrings.of(context, 'testsLabel'),
                      count: tests.length,
                      color: AppColors.testingAccent(isDark),
                      onTap: () => context.push('/test-history'),
                    ),
                    const SizedBox(width: 10),
                    _CountChip(
                      label: AppStrings.of(context, 'symptomsLabel'),
                      count: symptoms.length,
                      color: AppColors.insightsAccent(isDark),
                      onTap: () => context.go('/insights'),
                    ),
                    const SizedBox(width: 10),
                    _CountChip(
                      label: AppStrings.of(context, 'reportsLabel'),
                      count: reports.length,
                      color: AppColors.reportsAccent(isDark),
                      onTap: () => context.push('/reports'),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                Text(AppStrings.of(context, 'passportAndCare'),
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                _HubMenuTile(
                  icon: Icons.badge_outlined,
                  title: AppStrings.of(context, 'passportPdfTitle'),
                  subtitle: AppStrings.of(context, 'passportPdfSub'),
                  bg: AppColors.softLavender(context),
                  fg: AppColors.testingAccent(isDark),
                  onTap: () => context.push('/passport'),
                ),
                const SizedBox(height: 10),
                _HubMenuTile(
                  icon: Icons.upload_file_outlined,
                  title: AppStrings.of(context, 'reportAnalyzerTitle'),
                  subtitle: AppStrings.of(context, 'reportAnalyzerSub'),
                  bg: AppColors.softRose(context),
                  fg: AppColors.reportsAccent(isDark),
                  onTap: () => context.push('/reports'),
                ),
                const SizedBox(height: 22),

                Text(AppStrings.of(context, 'dedicatedJourneys'),
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                _HubMenuTile(
                  icon: Icons.spa_outlined,
                  title: AppStrings.of(context, 'pcosCompanionFull'),
                  subtitle: AppStrings.of(context, 'symptomsAndPrep'),
                  bg: AppColors.softLavender(context),
                  fg: AppColors.testingAccent(isDark),
                  onTap: () => context.push('/pcos'),
                ),
                const SizedBox(height: 10),
                _HubMenuTile(
                  icon: Icons.air_rounded,
                  title: AppStrings.of(context, 'periCompanionFull'),
                  subtitle: AppStrings.of(context, 'sleepWarmthLog'),
                  bg: AppColors.softRose(context),
                  fg: AppColors.reportsAccent(isDark),
                  onTap: () => context.push('/perimenopause'),
                ),
                const SizedBox(height: 22),

                Text(AppStrings.of(context, 'supportAndSettings'),
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                _HubMenuTile(
                  icon: Icons.auto_awesome_outlined,
                  title: AppStrings.of(context, 'veyaAssist'),
                  subtitle: AppStrings.of(context, 'veyaAssistSub'),
                  bg: AppColors.softSage(context),
                  fg: AppColors.learnAccent(isDark),
                  onTap: () => context.push('/assistant'),
                ),
                const SizedBox(height: 10),
                _HubMenuTile(
                  icon: Icons.tune_rounded,
                  title: AppStrings.of(context, 'profilePrivacyTitle'),
                  subtitle: AppStrings.of(context, 'profilePrivacySub'),
                  bg: AppColors.subtleSurface(context),
                  fg: AppColors.textMain(context),
                  onTap: () => context.push('/profile'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CountChip extends StatelessWidget {
  const _CountChip({
    required this.label,
    required this.count,
    required this.color,
    required this.onTap,
  });

  final String label;
  final int count;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: VeyaCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        child: Column(
          children: [
            Text(
              '$count',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(color: color),
            ),
            const SizedBox(height: 2),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _HubMenuTile extends StatelessWidget {
  const _HubMenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.bg,
    required this.fg,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return VeyaCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          FeatureIconBadge(icon: icon, backgroundColor: bg, iconColor: fg),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
