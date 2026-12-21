import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/veya_components.dart';
import '../../core/widgets/veya_illustrations.dart';
import '../../data/providers/veya_providers.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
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
                    PopupMenuButton<String>(
                      initialValue: lang,
                      onSelected: (code) =>
                          ref.read(languageProvider.notifier).setLanguage(code),
                      itemBuilder: (context) => AppStrings.supportedLanguages
                          .map(
                            (l) => PopupMenuItem<String>(
                              value: l.code,
                              child: Text('${l.nativeName} (${l.name})'),
                            ),
                          )
                          .toList(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.subtleSurface(context),
                          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                          border: Border.all(color: AppColors.borderColor(context)),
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
                const SizedBox(height: 28),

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
