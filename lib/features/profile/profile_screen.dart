import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/accessibility_helpers.dart';
import '../../core/widgets/veya_components.dart';
import '../../core/widgets/veya_illustrations.dart';
import '../../data/models/user_profile.dart';
import '../../data/providers/veya_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final profile = session.profile;
    final themeMode = ref.watch(themeModeProvider);
    final lang = ref.watch(languageProvider);
    final a11y = ref.watch(accessibilityProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            padding: EdgeInsets.fromLTRB(
              Responsive.horizontalPadding(context),
              8,
              Responsive.horizontalPadding(context),
              36,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Profile Card
                VeyaCard(
                  onTap: () => _showEditProfileSheet(context, ref, profile),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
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
                            Text(profile.email,
                                style: Theme.of(context).textTheme.bodySmall),
                            const SizedBox(height: 4),
                            VeyaPillTag(
                              label:
                                  '${profile.ageGroup} · ${profile.primaryInterest.label}',
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.edit_outlined, size: 20),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                Text('Preferences',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                VeyaCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      SwitchListTile(
                        secondary: const Icon(Icons.dark_mode_outlined),
                        title: const Text('Dark mode'),
                        subtitle: const Text('Deep plum & muted lavender palette'),
                        value: isDark,
                        onChanged: (_) =>
                            ref.read(themeModeProvider.notifier).toggle(),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.translate_rounded),
                        title: const Text('Language'),
                        subtitle: Text(
                          AppStrings.supportedLanguages
                              .firstWhere(
                                (l) => l.code == lang,
                                orElse: () => AppStrings.supportedLanguages.first,
                              )
                              .nativeName,
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _showLanguageSheet(context, ref, lang),
                      ),
                      const Divider(),
                      SwitchListTile(
                        secondary: const Icon(Icons.notifications_none_rounded),
                        title: const Text('Test & check-in reminders'),
                        subtitle: const Text('FCM-ready notification preferences'),
                        value: profile.notificationsEnabled,
                        onChanged: (v) async {
                          await ref.read(sessionProvider.notifier).updateProfile(
                                profile.copyWith(notificationsEnabled: v),
                              );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                Text('Accessibility',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                VeyaCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      SwitchListTile(
                        secondary: const Icon(Icons.pan_tool_outlined),
                        title: const Text('Tremor Control'),
                        subtitle: const Text(
                          'Larger touch targets, tap stabilization, bigger sliders & reduced motion',
                        ),
                        value: a11y.tremorControl,
                        onChanged: (v) {
                          ref
                              .read(accessibilityProvider.notifier)
                              .setTremorControl(v);
                          announceForAccessibility(
                            context,
                            v
                                ? 'Tremor Control enabled.'
                                : 'Tremor Control disabled.',
                          );
                        },
                      ),
                      const Divider(),
                      SwitchListTile(
                        secondary: const Icon(Icons.visibility_off_outlined),
                        title: const Text('Blind / Screen-Reader Mode'),
                        subtitle: const Text(
                          'High contrast, larger bold text, spoken labels & chart data tables',
                        ),
                        value: a11y.blindAccessibility,
                        onChanged: (v) {
                          ref
                              .read(accessibilityProvider.notifier)
                              .setBlindAccessibility(v);
                          announceForAccessibility(
                            context,
                            v
                                ? 'Blind and screen-reader mode enabled.'
                                : 'Blind and screen-reader mode disabled.',
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                Text('Privacy & Consent',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                VeyaCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: List.generate(session.consents.length, (i) {
                      final consent = session.consents[i];
                      return Column(
                        children: [
                          if (i > 0) const Divider(),
                          SwitchListTile(
                            title: Text(consent.type,
                                style: Theme.of(context).textTheme.titleSmall),
                            subtitle: Text(consent.description,
                                style: Theme.of(context).textTheme.bodySmall),
                            value: consent.granted,
                            onChanged: (v) => ref
                                .read(sessionProvider.notifier)
                                .toggleConsent(consent.id, v),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 22),

                Text('Account & Data',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                VeyaCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.picture_as_pdf_outlined),
                        title: const Text('Export Health Passport PDF'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push('/passport'),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.lock_reset_rounded),
                        title: const Text('Change password'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _showPasswordSheet(context, ref, profile),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.info_outline_rounded),
                        title: const Text('About VEYA'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _showAboutDialog(context),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.help_outline_rounded),
                        title: const Text('Help & support'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push('/assistant'),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.delete_forever_outlined,
                            color: AppColors.error),
                        title: const Text(
                          'Delete all local data & reset',
                          style: TextStyle(color: AppColors.error),
                        ),
                        onTap: () => _confirmReset(context, ref),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  onPressed: () async {
                    await ref.read(sessionProvider.notifier).logout();
                    if (context.mounted) context.go('/welcome');
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Log out'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditProfileSheet(
    BuildContext context,
    WidgetRef ref,
    UserProfile profile,
  ) {
    final nameCtrl = TextEditingController(text: profile.name);
    final medsCtrl = TextEditingController(text: profile.medications.join(', '));
    final dxCtrl =
        TextEditingController(text: profile.clinicianConfirmedDiagnosis);
    HealthInterest interest = profile.primaryInterest;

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
                Text('Edit profile', style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full name'),
                ),
                const SizedBox(height: 12),
                Text('Primary health focus',
                    style: Theme.of(ctx).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: HealthInterest.values
                      .map((i) => ChoiceChip(
                            label: Text(i.label),
                            selected: interest == i,
                            onSelected: (_) => setState(() => interest = i),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: dxCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Clinician-confirmed diagnosis (optional)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: medsCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Medications / supplements (comma-separated)',
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () async {
                    final meds = medsCtrl.text
                        .split(',')
                        .map((e) => e.trim())
                        .where((e) => e.isNotEmpty)
                        .toList();
                    await ref.read(sessionProvider.notifier).updateProfile(
                          profile.copyWith(
                            name: nameCtrl.text.trim(),
                            primaryInterest: interest,
                            clinicianConfirmedDiagnosis: dxCtrl.text.trim(),
                            medications: meds,
                          ),
                        );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Save changes'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLanguageSheet(
    BuildContext context,
    WidgetRef ref,
    String currentCode,
  ) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 6, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Choose language', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 10),
            ...AppStrings.supportedLanguages.map(
              (l) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.nativeName),
                subtitle: Text(l.name),
                trailing: currentCode == l.code
                    ? const Icon(Icons.check_circle_rounded)
                    : null,
                onTap: () async {
                  await ref.read(languageProvider.notifier).setLanguage(l.code);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPasswordSheet(
    BuildContext context,
    WidgetRef ref,
    UserProfile profile,
  ) {
    final passCtrl = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          22,
          6,
          22,
          MediaQuery.viewInsetsOf(ctx).bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Update password', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextField(
              controller: passCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'New password (min 6 characters)',
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                if (passCtrl.text.length < 6) return;
                await ref.read(authServiceProvider).changePassword(
                      email: profile.email,
                      newPassword: passCtrl.text,
                    );
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Password hash updated locally.'),
                    ),
                  );
                }
              },
              child: const Text('Update password'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const VeyaLogoMark(size: 30, showWordmark: true),
        content: const Text(
          'VEYA v1.0.0 (Prototype)\n\n'
          'An India-focused women\'s hormonal health and at-home diagnostics platform prototype supporting PCOS and perimenopause education.\n\n'
          'All simulated test strip results are explicitly labeled DEMO DATA. VEYA does not diagnose medical conditions.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _confirmReset(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete all local data?'),
        content: const Text(
          'This clears saved profile changes, locally added logs, and returns you to the welcome screen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () async {
              await ref.read(sessionProvider.notifier).resetAllUserData();
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) context.go('/welcome');
            },
            child: const Text('Delete & Reset'),
          ),
        ],
      ),
    );
  }
}
