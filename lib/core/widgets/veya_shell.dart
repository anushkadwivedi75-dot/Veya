import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/providers/veya_providers.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import 'accessibility_helpers.dart';

/// Persistent 5-section bottom navigation shell preserving state across tabs
/// and adapting gracefully to small phones, tablets, tremor control, and
/// blind/screen-reader accessibility modes.
class VeyaShell extends ConsumerWidget {
  const VeyaShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;
  static final TremorTapGuard _navTapGuard = TremorTapGuard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final a11y = ref.watch(accessibilityProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentIndex = navigationShell.currentIndex;

    final items = [
      _NavItem(
        label: AppStrings.get('navHome', lang),
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        accent: isDark ? AppColors.darkPrimary : AppColors.secondary,
      ),
      _NavItem(
        label: AppStrings.get('navTest', lang),
        icon: Icons.center_focus_weak_rounded,
        activeIcon: Icons.document_scanner_rounded,
        accent: AppColors.testingAccent(isDark),
      ),
      _NavItem(
        label: AppStrings.get('navInsights', lang),
        icon: Icons.auto_graph_outlined,
        activeIcon: Icons.auto_graph_rounded,
        accent: AppColors.insightsAccent(isDark),
      ),
      _NavItem(
        label: AppStrings.get('navLearn', lang),
        icon: Icons.menu_book_outlined,
        activeIcon: Icons.menu_book_rounded,
        accent: AppColors.learnAccent(isDark),
      ),
      _NavItem(
        label: AppStrings.get('navHealth', lang),
        icon: Icons.favorite_outline_rounded,
        activeIcon: Icons.favorite_rounded,
        accent: AppColors.reportsAccent(isDark),
      ),
    ];

    void onSelect(int index) {
      navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      );
      if (a11y.blindAccessibility) {
        announceForAccessibility(context, 'Switched to ${items[index].label} tab');
      }
    }

    final navHeight = a11y.tremorControl ? 80.0 : (a11y.blindAccessibility ? 74.0 : 66.0);
    final borderWidth = a11y.blindAccessibility ? 2.0 : 1.0;

    return Scaffold(
      body: Column(
        children: [
          ActiveAccessibilityBanner(
            prefs: a11y,
            onConfigure: () => context.push('/profile'),
          ),
          Expanded(child: navigationShell),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.cardSurface(context),
          border: Border(
            top: BorderSide(
              color: a11y.blindAccessibility
                  ? (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary)
                  : AppColors.borderColor(context),
              width: borderWidth,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: navHeight,
            child: Row(
              children: List.generate(items.length, (i) {
                final item = items[i];
                final selected = i == currentIndex;
                return Expanded(
                  child: Semantics(
                    button: true,
                    selected: selected,
                    label: '${item.label} tab${selected ? ', selected' : ''}',
                    child: InkWell(
                      onTap: _navTapGuard.wrap(
                        () => onSelect(i),
                        enabled: a11y.tremorControl,
                        minInterval: const Duration(milliseconds: 350),
                      ),
                      splashColor: item.accent.withValues(alpha: 0.1),
                      highlightColor: Colors.transparent,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: a11y.tremorControl ? 8 : 6,
                          horizontal: 2,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedContainer(
                              duration: a11y.tremorControl
                                  ? Duration.zero
                                  : const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              padding: EdgeInsets.symmetric(
                                horizontal: selected ? 14 : 8,
                                vertical: a11y.tremorControl ? 6 : 4,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? item.accent.withValues(
                                        alpha: a11y.blindAccessibility
                                            ? 0.25
                                            : (isDark ? 0.22 : 0.13),
                                      )
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                                border: selected && a11y.blindAccessibility
                                    ? Border.all(
                                        color: isDark
                                            ? AppColors.darkTextPrimary
                                            : AppColors.textPrimary,
                                        width: 1.5,
                                      )
                                    : null,
                              ),
                              child: Icon(
                                selected ? item.activeIcon : item.icon,
                                size: a11y.tremorControl ? 26 : 22,
                                color: selected
                                    ? (a11y.blindAccessibility
                                        ? AppColors.textMain(context)
                                        : item.accent)
                                    : AppColors.textMuted(context),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    fontSize: a11y.blindAccessibility ? 11.5 : 10.5,
                                    fontWeight: selected || a11y.blindAccessibility
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: selected
                                        ? (a11y.blindAccessibility
                                            ? AppColors.textMain(context)
                                            : item.accent)
                                        : AppColors.textMuted(context),
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.accent,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final Color accent;
}
