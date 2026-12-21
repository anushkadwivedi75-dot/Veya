import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/providers/veya_providers.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';

/// Persistent 5-section bottom navigation shell preserving state across tabs
/// and adapting gracefully to small phones and tablets.
class VeyaShell extends ConsumerWidget {
  const VeyaShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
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
    }

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.cardSurface(context),
          border: Border(
            top: BorderSide(color: AppColors.borderColor(context), width: 1),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 66,
            child: Row(
              children: List.generate(items.length, (i) {
                final item = items[i];
                final selected = i == currentIndex;
                return Expanded(
                  child: InkWell(
                    onTap: () => onSelect(i),
                    splashColor: item.accent.withValues(alpha: 0.1),
                    highlightColor: Colors.transparent,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            padding: EdgeInsets.symmetric(
                              horizontal: selected ? 14 : 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? item.accent.withValues(alpha: isDark ? 0.22 : 0.13)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              selected ? item.activeIcon : item.icon,
                              size: 22,
                              color: selected
                                  ? item.accent
                                  : AppColors.textMuted(context),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  fontSize: 10.5,
                                  fontWeight:
                                      selected ? FontWeight.w700 : FontWeight.w500,
                                  color: selected
                                      ? item.accent
                                      : AppColors.textMuted(context),
                                ),
                          ),
                        ],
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
