import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/accessibility_helpers.dart';
import '../../core/widgets/veya_components.dart';
import '../../core/widgets/veya_illustrations.dart';
import '../../data/providers/veya_providers.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  void _showAccessibilitySheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final a11y = ref.watch(accessibilityProvider);
          return SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 6, 22, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Accessibility Setup',
                    style: Theme.of(ctx).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Adapt the entire app immediately. Change anytime in Settings.',
                    style: Theme.of(ctx).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 14),
                  VeyaCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        SwitchListTile(
                          secondary: const Icon(Icons.pan_tool_outlined),
                          title: const Text('Tremor Control'),
                          subtitle: const Text(
                            'Larger targets, extra spacing, tap stabilization & calm motion.',
                          ),
                          value: a11y.tremorControl,
                          onChanged: (v) {
                            ref
                                .read(accessibilityProvider.notifier)
                                .setTremorControl(v);
                            announceForAccessibility(
                              ctx,
                              v
                                  ? 'Tremor Control enabled. Larger buttons and tap stabilization are now active.'
                                  : 'Tremor Control disabled.',
                            );
                          },
                        ),
                        const Divider(),
                        SwitchListTile(
                          secondary: const Icon(Icons.visibility_off_outlined),
                          title: const Text('Blind / Screen-Reader Mode'),
                          subtitle: const Text(
                            'High contrast, larger bold text, spoken labels & chart tables.',
                          ),
                          value: a11y.blindAccessibility,
                          onChanged: (v) {
                            ref
                                .read(accessibilityProvider.notifier)
                                .setBlindAccessibility(v);
                            announceForAccessibility(
                              ctx,
                              v
                                  ? 'Blind and screen-reader accessibility enabled. High contrast and larger text are now active.'
                                  : 'Blind and screen-reader accessibility disabled.',
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Done'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final a11y = ref.watch(accessibilityProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: 540,
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top brand & language switcher row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const VeyaLogoMark(size: 36, showWordmark: true),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Semantics(
                          button: true,
                          label: 'Accessibility options: tremor control and blind accessibility',
                          child: IconButton(
                            onPressed: () => _showAccessibilitySheet(context, ref),
                            tooltip: 'Accessibility',
                            icon: Badge(
                              isLabelVisible: a11y.anyEnabled,
                              backgroundColor: isDark
                                  ? AppColors.darkSage
                                  : AppColors.sageDeep,
                              child: const Icon(Icons.accessibility_new_rounded),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        PopupMenuButton<String>(
                          initialValue: lang,
                          onSelected: (code) => ref
                              .read(languageProvider.notifier)
                              .setLanguage(code),
                          itemBuilder: (context) => AppStrings.supportedLanguages
                              .map(
                                (l) => PopupMenuItem<String>(
                                  value: l.code,
                                  child: Text('${l.nativeName} (${l.name})'),
                                ),
                              )
                              .toList(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.subtleSurface(context),
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusPill),
                              border: Border.all(
                                color: AppColors.borderColor(context),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.translate_rounded,
                                  size: 15,
                                  color: AppColors.textMuted(context),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  lang.toUpperCase(),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.textMain(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Hero illustration card
                FadeSlideIn(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isDark
                            ? [
                                AppColors.darkSurface,
                                AppColors.darkPrimarySoft.withValues(alpha: 0.9),
                              ]
                            : [
                                AppColors.primarySoft,
                                AppColors.sageSoft.withValues(alpha: 0.65),
                              ],
                      ),
                      border: Border.all(color: AppColors.borderColor(context)),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                    child: const HormoneMoleculeArtwork(
                      height: 230,
                      variant: ArtworkVariant.welcome,
                    ),
                  ),
                ),
                const SizedBox(height: 26),

                FadeSlideIn(
                  delayMs: 80,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const DemoDataBadge(label: 'PROTOTYPE · INDIA-FIRST FEMTECH'),
                      const SizedBox(height: 14),
                      Text(
                        AppStrings.get('tagline', lang),
                        style: theme.textTheme.displayMedium,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        AppStrings.get('welcomeSubtitle', lang),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: AppColors.textMuted(context),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Three calm feature highlights
                FadeSlideIn(
                  delayMs: 140,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: const [
                      VeyaPillTag(
                        label: 'PCOS Context',
                        icon: Icons.spa_outlined,
                      ),
                      VeyaPillTag(
                        label: 'Perimenopause Support',
                        icon: Icons.air_rounded,
                      ),
                      VeyaPillTag(
                        label: 'At-Home Strip Scanner',
                        icon: Icons.document_scanner_outlined,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Direct Accessibility Selection Card on Welcome Screen
                VeyaCard(
                  onTap: () => _showAccessibilitySheet(context, ref),
                  color: a11y.anyEnabled
                      ? AppColors.softSage(context)
                      : AppColors.cardSurface(context),
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      FeatureIconBadge(
                        icon: Icons.accessibility_new_rounded,
                        backgroundColor: AppColors.softLavender(context),
                        iconColor: isDark
                            ? AppColors.darkPrimary
                            : AppColors.secondary,
                        size: 40,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Accessibility Options',
                              style: theme.textTheme.titleSmall,
                            ),
                            Text(
                              a11y.anyEnabled
                                  ? [
                                      if (a11y.tremorControl) 'Tremor Control ON',
                                      if (a11y.blindAccessibility)
                                        'Blind / High-Contrast ON',
                                    ].join(' · ')
                                  : 'Tremor control & blind accessibility',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.tune_rounded, size: 20),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                FadeSlideIn(
                  delayMs: 200,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ElevatedButton(
                        onPressed: () => context.push('/register'),
                        child: Text(AppStrings.get('getStarted', lang)),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () => context.push('/login'),
                        child: Text(AppStrings.get('login', lang)),
                      ),
                      const SizedBox(height: 12),
                      TextButton.icon(
                        onPressed: () async {
                          await ref.read(sessionProvider.notifier).signInAsDemo();
                          if (context.mounted) context.go('/home');
                        },
                        icon: const Icon(Icons.explore_outlined, size: 18),
                        label: const Text('Explore with Demo Profile'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                SoftInfoBanner(
                  icon: Icons.health_and_safety_outlined,
                  text: AppStrings.get('medicalDisclaimer', lang),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
