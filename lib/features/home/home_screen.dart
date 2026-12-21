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
import '../../data/models/user_profile.dart';
import '../../data/providers/veya_providers.dart';
import '../../data/repositories/demo_data.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greeting(String lang) {
    final hour = DateTime.now().hour;
    if (hour < 12) return AppStrings.get('goodMorning', lang);
    if (hour < 17) return AppStrings.get('goodAfternoon', lang);
    return AppStrings.get('goodEvening', lang);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final profile = session.profile;
    final lang = ref.watch(languageProvider);
    final tests = ref.watch(testRecordsProvider);
    final timeline = ref.watch(healthTimelineProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final latestTest = tests.isNotEmpty ? tests.first : null;
    final dateFmt = DateFormat('EEE, d MMM');

    // Personalized article recommendations based on user's selected focus
    final recommended = DemoData.articles.where((a) {
      if (profile.primaryInterest == HealthInterest.pcos) {
        return a.category == 'PCOS' || a.category == 'Understanding Hormones';
      }
      if (profile.primaryInterest == HealthInterest.perimenopause) {
        return a.category == 'Perimenopause' ||
            a.category == 'Understanding Hormones';
      }
      return true;
    }).take(3).toList();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: ResponsiveContainer(
                padding: EdgeInsets.fromLTRB(
                  Responsive.horizontalPadding(context),
                  14,
                  Responsive.horizontalPadding(context),
                  28,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Greeting header
                    FadeSlideIn(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  dateFmt.format(DateTime.now()).toUpperCase(),
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                        letterSpacing: 1.0,
                                        color: AppColors.textMuted(context),
                                      ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${_greeting(lang)}, ${profile.firstName}',
                                  style: Theme.of(context).textTheme.headlineLarge,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => _showNotificationsSheet(context),
                            tooltip: 'Notifications',
                            icon: Badge(
                              smallSize: 7,
                              backgroundColor:
                                  isDark ? AppColors.darkRose : AppColors.roseDeep,
                              child: const Icon(Icons.notifications_none_rounded),
                            ),
                          ),
                          const SizedBox(width: 4),
                          InkWell(
                            onTap: () => context.push('/profile'),
                            borderRadius: BorderRadius.circular(24),
                            child: CircleAvatar(
                              radius: 20,
                              backgroundColor: AppColors.softLavender(context),
                              child: Text(
                                profile.initials,
                                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                      color: isDark
                                          ? AppColors.darkPrimary
                                          : AppColors.secondary,
                                    ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Health Overview Hero Card
                    FadeSlideIn(
                      delayMs: 60,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: isDark
                                ? [
                                    AppColors.darkPrimarySoft,
                                    AppColors.darkSurface,
                                  ]
                                : [
                                    const Color(0xFFEDE4F7),
                                    const Color(0xFFFBF8FE),
                                  ],
                          ),
                          border: Border.all(color: AppColors.borderColor(context)),
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    AppStrings.get('healthOverview', lang),
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                                const DemoDataBadge(compact: true),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        latestTest != null
                                            ? '${latestTest.biomarkerCode} · ${latestTest.formattedResult}'
                                            : AppStrings.get('noTestsYet', lang),
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineLarge
                                            ?.copyWith(
                                              color: isDark
                                                  ? AppColors.darkPrimary
                                                  : AppColors.secondary,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        latestTest != null
                                            ? '${latestTest.testName}\n${AppStrings.get('recordedOn', lang)} ${DateFormat('d MMM yyyy').format(latestTest.timestamp)}'
                                            : AppStrings.get('testingHeroSub', lang),
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const TestStripIllustration(
                                  width: 34,
                                  height: 92,
                                  showLabels: false,
                                  testLineIntensity: 0.62,
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            const Divider(),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${AppStrings.get('focusLabel', lang)}: ${AppStrings.interestLabel(profile.primaryInterest, lang)} · ${AppStrings.get('nonDiagnosticTracking', lang)}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                InkWell(
                                  onTap: () => context.push('/test-history'),
                                  borderRadius: BorderRadius.circular(10),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 4,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          AppStrings.get('viewHistory', lang),
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelMedium
                                              ?.copyWith(
                                                color: isDark
                                                    ? AppColors.darkPrimary
                                                    : AppColors.secondary,
                                              ),
                                        ),
                                        Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 15,
                                          color: isDark
                                              ? AppColors.darkPrimary
                                              : AppColors.secondary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Quick Actions Grid
                    FadeSlideIn(
                      delayMs: 110,
                      child: SectionHeader(
                        title: AppStrings.get('quickActions', lang),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FadeSlideIn(
                      delayMs: 140,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = constraints.maxWidth >= 600 ? 4 : 2;
                          final spacing = 12.0;
                          final itemWidth =
                              (constraints.maxWidth - spacing * (cols - 1)) / cols;
                          return Wrap(
                            spacing: spacing,
                            runSpacing: spacing,
                            children: [
                              _QuickActionCard(
                                width: itemWidth,
                                title: AppStrings.get('scanTest', lang),
                                subtitle: AppStrings.get('scanTestSub', lang),
                                icon: Icons.document_scanner_outlined,
                                bg: AppColors.softLavender(context),
                                accent: AppColors.testingAccent(isDark),
                                onTap: () => context.go('/test'),
                              ),
                              _QuickActionCard(
                                width: itemWidth,
                                title: AppStrings.get('addReport', lang),
                                subtitle: AppStrings.get('addReportSub', lang),
                                icon: Icons.upload_file_outlined,
                                bg: AppColors.softRose(context),
                                accent: AppColors.reportsAccent(isDark),
                                onTap: () => context.push('/reports'),
                              ),
                              _QuickActionCard(
                                width: itemWidth,
                                title: AppStrings.get('logSymptoms', lang),
                                subtitle: AppStrings.get('logSymptomsSub', lang),
                                icon: Icons.edit_note_rounded,
                                bg: isDark
                                    ? AppColors.darkSurfaceAlt
                                    : AppColors.secondarySoft,
                                accent: AppColors.insightsAccent(isDark),
                                onTap: () => _showQuickSymptomSheet(context, ref),
                              ),
                              _QuickActionCard(
                                width: itemWidth,
                                title: AppStrings.get('healthLibrary', lang),
                                subtitle: AppStrings.get('healthLibrarySub', lang),
                                icon: Icons.menu_book_outlined,
                                bg: AppColors.softSage(context),
                                accent: AppColors.learnAccent(isDark),
                                onTap: () => context.go('/learn'),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Veya Assist invitation banner
                    FadeSlideIn(
                      delayMs: 170,
                      child: VeyaCard(
                        onTap: () => context.push('/assistant'),
                        color: isDark ? AppColors.darkSageSoft : AppColors.sageSoft,
                        borderColor:
                            (isDark ? AppColors.darkSage : AppColors.sageDeep)
                                .withValues(alpha: 0.25),
                        child: Row(
                          children: [
                            FeatureIconBadge(
                              icon: Icons.auto_awesome_outlined,
                              backgroundColor:
                                  AppColors.cardSurface(context).withValues(alpha: 0.7),
                              iconColor: AppColors.learnAccent(isDark),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppStrings.get('haveQuestion', lang),
                                    style: Theme.of(context).textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    AppStrings.get('haveQuestionSub', lang),
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Recent Activity
                    SectionHeader(
                      title: AppStrings.get('recentActivity', lang),
                      actionLabel: AppStrings.get('viewAll', lang),
                      onAction: () => context.go('/insights'),
                    ),
                    const SizedBox(height: 10),
                    ...timeline.take(4).map((ev) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _TimelineMiniTile(
                            event: ev,
                            onTap: () {
                              if (ev.type == HealthEventType.test) {
                                context.push('/test-history');
                              } else if (ev.type == HealthEventType.report) {
                                context.push('/reports');
                              } else {
                                context.go('/insights');
                              }
                            },
                          ),
                        )),
                    const SizedBox(height: 20),

                    // Personalized educational reading
                    SectionHeader(
                      title: AppStrings.get('forYou', lang),
                      subtitle:
                          '${AppStrings.get('curatedFor', lang)} ${AppStrings.interestLabel(profile.primaryInterest, lang)}',
                      actionLabel: AppStrings.get('viewAll', lang),
                      onAction: () => context.go('/learn'),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: (166 * MediaQuery.textScalerOf(context).scale(1.0))
                          .clamp(166.0, 236.0),
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: recommended.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, idx) {
                          final article = recommended[idx];
                          return SizedBox(
                            width: 248,
                            child: VeyaCard(
                              onTap: () => context.push('/article/${article.id}'),
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  VeyaPillTag(
                                    label: AppStrings.articleCategory(
                                        article.category, lang),
                                    backgroundColor: AppColors.softSage(context),
                                    color: AppColors.learnAccent(isDark),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    article.title,
                                    style: Theme.of(context).textTheme.titleSmall,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const Spacer(),
                                  Text(
                                    '${article.readTimeMinutes} ${AppStrings.get('minRead', lang)} · ${AppStrings.get('sampleEditorialNote', lang)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                    SoftInfoBanner(
                      icon: Icons.info_outline_rounded,
                      text: AppStrings.get('demoDisclaimer', lang),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showNotificationsSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 6, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.of(ctx, 'notificationsTitle'),
                style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 14),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.science_outlined),
              title: Text(AppStrings.of(ctx, 'demoDataLabel')),
              subtitle: Text(AppStrings.of(ctx, 'demoDisclaimer')),
            ),
          ],
        ),
      ),
    );
  }

  void _showQuickSymptomSheet(BuildContext context, WidgetRef ref) {
    final options = [
      ...DemoData.pcosSymptomOptions.take(4),
      ...DemoData.perimenopauseSymptomOptions.take(4),
    ];
    String selected = options.first;
    double severity = 2;
    final noteCtrl = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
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
                Text(AppStrings.of(ctx, 'quickSymptomLog'),
                    style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: options.map((s) {
                    return ChoiceChip(
                      label: Text(s),
                      selected: selected == s,
                      onSelected: (_) => setModalState(() => selected = s),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Text(
                  '${AppStrings.of(ctx, 'intensityLabel')}: ${severity.round()} / 5',
                  style: Theme.of(ctx).textTheme.titleSmall,
                ),
                Slider(
                  value: severity,
                  min: 1,
                  max: 5,
                  divisions: 4,
                  onChanged: (v) => setModalState(() => severity = v),
                ),
                TextField(
                  controller: noteCtrl,
                  decoration: InputDecoration(
                    labelText: AppStrings.of(ctx, 'optionalNote'),
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () async {
                    await ref.read(symptomsProvider.notifier).addSymptom(
                          SymptomEntry(
                            id: 'sym-${DateTime.now().millisecondsSinceEpoch}',
                            domain: DemoData.perimenopauseSymptomOptions
                                    .contains(selected)
                                ? SymptomDomain.perimenopause
                                : SymptomDomain.pcos,
                            symptom: selected,
                            severity: severity.round(),
                            timestamp: DateTime.now(),
                            notes: noteCtrl.text.trim(),
                            isDemoData: false,
                          ),
                        );
                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('"$selected"')),
                      );
                    }
                  },
                  child: Text(AppStrings.of(ctx, 'saveSymptomBtn')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.width,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.bg,
    required this.accent,
    required this.onTap,
  });

  final double width;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color bg;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: VeyaCard(
        onTap: onTap,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FeatureIconBadge(
              icon: icon,
              backgroundColor: bg,
              iconColor: accent,
              size: 42,
              radius: 13,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineMiniTile extends StatelessWidget {
  const _TimelineMiniTile({required this.event, required this.onTap});

  final HealthEvent event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    late final IconData icon;
    late final Color bg;
    late final Color fg;

    switch (event.type) {
      case HealthEventType.test:
        icon = Icons.biotech_outlined;
        bg = AppColors.softLavender(context);
        fg = AppColors.testingAccent(isDark);
      case HealthEventType.symptom:
        icon = Icons.edit_note_rounded;
        bg = isDark ? AppColors.darkSurfaceAlt : AppColors.secondarySoft;
        fg = AppColors.insightsAccent(isDark);
      case HealthEventType.report:
        icon = Icons.description_outlined;
        bg = AppColors.softRose(context);
        fg = AppColors.reportsAccent(isDark);
      case HealthEventType.consultation:
        icon = Icons.medical_services_outlined;
        bg = AppColors.softSage(context);
        fg = AppColors.learnAccent(isDark);
      case HealthEventType.note:
        icon = Icons.sticky_note_2_outlined;
        bg = AppColors.subtleSurface(context);
        fg = AppColors.textMuted(context);
    }

    return VeyaCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          FeatureIconBadge(icon: icon, backgroundColor: bg, iconColor: fg, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        event.title,
                        style: Theme.of(context).textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (event.isDemoData) ...[
                      const SizedBox(width: 6),
                      const DemoDataBadge(compact: true),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  event.subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            DateFormat('d MMM').format(event.timestamp),
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
