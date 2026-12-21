import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/accessibility_helpers.dart';
import '../../core/widgets/veya_components.dart';
import '../../data/models/user_profile.dart';
import '../../data/providers/veya_providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  static const int _totalSteps = 5;

  String _ageGroup = '25-34';
  String _language = 'en';
  HealthInterest _interest = HealthInterest.pcos;
  final Set<String> _symptoms = {};
  final _diagnosisCtrl = TextEditingController();
  final _medicationCtrl = TextEditingController();
  bool _consentGranted = true;

  static const _ageGroups = ['18-24', '25-34', '35-44', '45-54', '55+'];
  static const _symptomChoices = [
    'Irregular cycle spacing',
    'Fatigue / low energy',
    'Hormonal acne',
    'Hot flushes',
    'Night sweats',
    'Restless sleep',
    'Mood changes',
    'Hair thinning',
    'Weight changes',
    'Brain fog',
  ];

  @override
  void initState() {
    super.initState();
    _language = ref.read(languageProvider);
  }

  @override
  void dispose() {
    _diagnosisCtrl.dispose();
    _medicationCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final current = ref.read(sessionProvider).profile;
    final meds = _medicationCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final updated = current.copyWith(
      ageGroup: _ageGroup,
      preferredLanguage: _language,
      primaryInterest: _interest,
      reportedSymptoms: _symptoms.toList(),
      clinicianConfirmedDiagnosis: _diagnosisCtrl.text.trim(),
      medications: meds,
      healthDataConsent: _consentGranted,
      onboardingCompleted: true,
    );
    await ref.read(sessionProvider.notifier).completeOnboarding(updated);
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = (_step + 1) / _totalSteps;

    return Scaffold(
      appBar: AppBar(
        leading: _step > 0
            ? IconButton(
                onPressed: () => setState(() => _step--),
                icon: const Icon(Icons.arrow_back_rounded),
              )
            : null,
        title: Text(
          '${AppStrings.of(context, 'stepOf')} ${_step + 1} ${AppStrings.of(context, 'ofWord')} $_totalSteps',
        ),
        actions: [
          TextButton(
            onPressed: _finish,
            child: Text(AppStrings.of(context, 'skip')),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 5,
                  backgroundColor: AppColors.subtleSurface(context),
                  color: isDark ? AppColors.darkPrimary : AppColors.secondary,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: ResponsiveContainer(
                  maxWidth: 560,
                  padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 260),
                    child: _buildCurrentStep(context, isDark),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                22,
                10,
                22,
                MediaQuery.paddingOf(context).bottom + 18,
              ),
              child: ResponsiveContainer(
                maxWidth: 560,
                padding: EdgeInsets.zero,
                child: ElevatedButton(
                  onPressed: () {
                    if (_step < _totalSteps - 1) {
                      setState(() => _step++);
                    } else {
                      _finish();
                    }
                  },
                  child: Text(
                    _step < _totalSteps - 1
                        ? AppStrings.of(context, 'continueBtn')
                        : AppStrings.of(context, 'finishOpenVeya'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentStep(BuildContext context, bool isDark) {
    final a11y = ref.watch(accessibilityProvider);
    switch (_step) {
      case 0:
        return Column(
          key: const ValueKey('step-a11y'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.of(context, 'a11yOnboardTitle'),
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 6),
            Text(
              AppStrings.of(context, 'a11yOnboardSub'),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 22),
            VeyaCard(
              borderColor: a11y.tremorControl
                  ? (isDark ? AppColors.darkPrimary : AppColors.secondary)
                  : AppColors.borderColor(context),
              color: a11y.tremorControl
                  ? AppColors.softLavender(context)
                  : AppColors.cardSurface(context),
              padding: const EdgeInsets.all(6),
              child: SwitchListTile(
                secondary: FeatureIconBadge(
                  icon: Icons.pan_tool_outlined,
                  backgroundColor: AppColors.softLavender(context),
                  iconColor: isDark ? AppColors.darkPrimary : AppColors.secondary,
                ),
                title: Text(
                  AppStrings.of(context, 'tremorTitle'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: Text(
                  AppStrings.of(context, 'tremorSub'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                value: a11y.tremorControl,
                onChanged: (v) {
                  ref.read(accessibilityProvider.notifier).setTremorControl(v);
                  announceForAccessibility(context, AppStrings.of(context, 'tremorTitle'));
                },
              ),
            ),
            const SizedBox(height: 14),
            VeyaCard(
              borderColor: a11y.blindAccessibility
                  ? (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary)
                  : AppColors.borderColor(context),
              color: a11y.blindAccessibility
                  ? AppColors.softSage(context)
                  : AppColors.cardSurface(context),
              padding: const EdgeInsets.all(6),
              child: SwitchListTile(
                secondary: FeatureIconBadge(
                  icon: Icons.visibility_off_outlined,
                  backgroundColor: AppColors.softSage(context),
                  iconColor: isDark ? AppColors.darkSage : AppColors.sageDeep,
                ),
                title: Text(
                  AppStrings.of(context, 'blindTitle'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: Text(
                  AppStrings.of(context, 'blindSub'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                value: a11y.blindAccessibility,
                onChanged: (v) {
                  ref
                      .read(accessibilityProvider.notifier)
                      .setBlindAccessibility(v);
                  announceForAccessibility(context, AppStrings.of(context, 'blindTitle'));
                },
              ),
            ),
            const SizedBox(height: 18),
            SoftInfoBanner(
              icon: Icons.check_circle_outline_rounded,
              text: a11y.anyEnabled
                  ? AppStrings.of(context, 'a11yActiveNote')
                  : AppStrings.of(context, 'a11yOptionalNote'),
            ),
          ],
        );
      case 1:
        return Column(
          key: const ValueKey('step-0'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.of(context, 'aboutYou'),
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 6),
            Text(
              AppStrings.of(context, 'aboutYouSub'),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Text(AppStrings.of(context, 'ageGroup'),
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _ageGroups.map((age) {
                final selected = _ageGroup == age;
                return ChoiceChip(
                  label: Text(age),
                  selected: selected,
                  onSelected: (_) => setState(() => _ageGroup = age),
                );
              }).toList(),
            ),
            const SizedBox(height: 26),
            Text(AppStrings.of(context, 'preferredLanguage'),
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...AppStrings.supportedLanguages.map((lang) {
              final selected = _language == lang.code;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: VeyaCard(
                  onTap: () {
                    setState(() => _language = lang.code);
                    ref.read(languageProvider.notifier).setLanguage(lang.code);
                  },
                  color: selected
                      ? AppColors.softLavender(context)
                      : AppColors.cardSurface(context),
                  borderColor: selected
                      ? (isDark ? AppColors.darkPrimary : AppColors.secondary)
                      : AppColors.borderColor(context),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${lang.nativeName} · ${lang.name}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      if (selected)
                        Icon(
                          Icons.check_circle_rounded,
                          color: isDark ? AppColors.darkPrimary : AppColors.secondary,
                        ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      case 2:
        return Column(
          key: const ValueKey('step-1'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.of(context, 'whatBringsYou'),
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 6),
            Text(
              AppStrings.of(context, 'whatBringsYouSub'),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 22),
            _interestCard(
              context,
              interest: HealthInterest.pcos,
              title: AppStrings.of(context, 'pcosSupportTitle'),
              subtitle: AppStrings.of(context, 'pcosSupportSub'),
              icon: Icons.spa_outlined,
              tint: AppColors.softLavender(context),
              accent: isDark ? AppColors.darkPrimary : AppColors.secondary,
            ),
            const SizedBox(height: 12),
            _interestCard(
              context,
              interest: HealthInterest.perimenopause,
              title: AppStrings.of(context, 'periSupportTitle'),
              subtitle: AppStrings.of(context, 'periSupportSub'),
              icon: Icons.air_rounded,
              tint: AppColors.softRose(context),
              accent: isDark ? AppColors.darkRose : AppColors.roseDeep,
            ),
            const SizedBox(height: 12),
            _interestCard(
              context,
              interest: HealthInterest.general,
              title: AppStrings.of(context, 'generalSupportTitle'),
              subtitle: AppStrings.of(context, 'generalSupportSub'),
              icon: Icons.auto_awesome_outlined,
              tint: AppColors.softSage(context),
              accent: isDark ? AppColors.darkSage : AppColors.sageDeep,
            ),
          ],
        );
      case 3:
        return Column(
          key: const ValueKey('step-2'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.of(context, 'relevantSymptoms'),
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 6),
            Text(
              AppStrings.of(context, 'relevantSymptomsSub'),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 9,
              runSpacing: 9,
              children: _symptomChoices.map((s) {
                final selected = _symptoms.contains(s);
                return FilterChip(
                  label: Text(s),
                  selected: selected,
                  onSelected: (v) {
                    setState(() {
                      if (v) {
                        _symptoms.add(s);
                      } else {
                        _symptoms.remove(s);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ],
        );
      default:
        return Column(
          key: const ValueKey('step-3'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.of(context, 'medicalContextTitle'),
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 6),
            Text(
              AppStrings.of(context, 'medicalContextSub'),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _diagnosisCtrl,
              decoration: InputDecoration(
                labelText: AppStrings.of(context, 'diagnosisLabel'),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _medicationCtrl,
              decoration: InputDecoration(
                labelText: AppStrings.of(context, 'medicationsLabel'),
              ),
            ),
            const SizedBox(height: 22),
            SoftInfoBanner(
              title: AppStrings.of(context, 'whySensitiveTitle'),
              icon: Icons.privacy_tip_outlined,
              text: AppStrings.of(context, 'whySensitiveBody'),
            ),
            const SizedBox(height: 14),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _consentGranted,
              onChanged: (v) => setState(() => _consentGranted = v),
              title: Text(
                AppStrings.of(context, 'consentToggleTitle'),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              subtitle: Text(
                AppStrings.of(context, 'consentToggleSub'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        );
    }
  }

  Widget _interestCard(
    BuildContext context, {
    required HealthInterest interest,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color tint,
    required Color accent,
  }) {
    final selected = _interest == interest;
    return VeyaCard(
      onTap: () => setState(() => _interest = interest),
      borderColor: selected ? accent : AppColors.borderColor(context),
      color: selected ? tint.withValues(alpha: 0.72) : AppColors.cardSurface(context),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FeatureIconBadge(icon: icon, backgroundColor: tint, iconColor: accent),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            margin: const EdgeInsets.only(top: 4),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? accent : Colors.transparent,
              border: Border.all(
                color: selected ? accent : AppColors.borderColor(context),
                width: 1.6,
              ),
            ),
            child: selected
                ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                : null,
          ),
        ],
      ),
    );
  }
}
