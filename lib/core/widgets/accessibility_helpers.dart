import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// User-selectable accessibility preferences applied globally across VEYA.
class AccessibilityPreferences {
  const AccessibilityPreferences({
    this.tremorControl = false,
    this.blindAccessibility = false,
  });

  /// Enables larger touch targets, extra control spacing, accidental
  /// double-tap debounce protection, larger slider thumbs, steady-frame
  /// scanner cues, and reduced motion.
  final bool tremorControl;

  /// Enables high-contrast borders/text, larger scalable typography,
  /// rich screen-reader Semantics labels, live announcements, keyboard
  /// focus highlights, and text-table alternatives for charts.
  final bool blindAccessibility;

  bool get anyEnabled => tremorControl || blindAccessibility;

  AccessibilityPreferences copyWith({
    bool? tremorControl,
    bool? blindAccessibility,
  }) {
    return AccessibilityPreferences(
      tremorControl: tremorControl ?? this.tremorControl,
      blindAccessibility: blindAccessibility ?? this.blindAccessibility,
    );
  }

  Map<String, dynamic> toJson() => {
        'tremorControl': tremorControl,
        'blindAccessibility': blindAccessibility,
      };

  factory AccessibilityPreferences.fromJson(Map<String, dynamic> json) =>
      AccessibilityPreferences(
        tremorControl: json['tremorControl'] as bool? ?? false,
        blindAccessibility: json['blindAccessibility'] as bool? ?? false,
      );
}

/// Announces important UI state changes to VoiceOver / TalkBack / ARIA readers.
void announceForAccessibility(BuildContext context, String message) {
  final view = View.maybeOf(context);
  if (view == null) return;
  SemanticsService.sendAnnouncement(view, message, TextDirection.ltr);
}

/// Debounce guard that ignores accidental rapid micro-taps caused by tremor
/// and optionally triggers light tactile confirmation.
class TremorTapGuard {
  DateTime? _lastTap;

  VoidCallback? wrap(
    VoidCallback? onTap, {
    required bool enabled,
    Duration minInterval = const Duration(milliseconds: 500),
  }) {
    if (onTap == null) return null;
    if (!enabled) return onTap;
    return () {
      final now = DateTime.now();
      if (_lastTap != null && now.difference(_lastTap!) < minInterval) {
        return;
      }
      _lastTap = now;
      HapticFeedback.selectionClick();
      onTap();
    };
  }
}

/// Slim high-visibility banner shown at the top of the shell when an
/// accessibility mode is active, confirming the adaptation and allowing
/// one-tap adjustment.
class ActiveAccessibilityBanner extends StatelessWidget {
  const ActiveAccessibilityBanner({
    super.key,
    required this.prefs,
    required this.onConfigure,
  });

  final AccessibilityPreferences prefs;
  final VoidCallback onConfigure;

  @override
  Widget build(BuildContext context) {
    if (!prefs.anyEnabled) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = prefs.blindAccessibility
        ? (isDark ? const Color(0xFFFFFFFF) : const Color(0xFF1A1624))
        : (isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft);
    final fg = prefs.blindAccessibility
        ? (isDark ? const Color(0xFF14111A) : Colors.white)
        : (isDark ? AppColors.darkPrimary : AppColors.secondary);

    final parts = <String>[
      if (prefs.tremorControl) AppStrings.of(context, 'tremorBanner'),
      if (prefs.blindAccessibility) AppStrings.of(context, 'blindBanner'),
    ];

    return Semantics(
      button: true,
      label: 'Active accessibility modes: ${parts.join(', ')}. Tap to adjust.',
      child: Material(
        color: bg,
        child: InkWell(
          onTap: onConfigure,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Row(
                children: [
                  Icon(
                    prefs.blindAccessibility
                        ? Icons.visibility_off_outlined
                        : Icons.pan_tool_outlined,
                    size: 16,
                    color: fg,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      parts.join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
                  ),
                  Text(
                    AppStrings.of(context, 'adjust'),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: fg,
                      decoration: TextDecoration.underline,
                      decorationColor: fg,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Text-table alternative rendered alongside charts when Blind / Screen-Reader
/// accessibility mode is active so every reading is fully readable non-visually.
class AccessibleDataRow {
  const AccessibleDataRow({
    required this.dateLabel,
    required this.valueLabel,
    required this.note,
  });

  final String dateLabel;
  final String valueLabel;
  final String note;
}

class AccessibleChartSummaryTable extends StatelessWidget {
  const AccessibleChartSummaryTable({
    super.key,
    required this.title,
    required this.rows,
  });

  final String title;
  final List<AccessibleDataRow> rows;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

    return Semantics(
      container: true,
      label: 'Accessible text table for $title with ${rows.length} entries.',
      child: Container(
        margin: const EdgeInsets.only(top: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cardSurface(context),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: borderColor.withValues(alpha: 0.45), width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.table_rows_outlined,
                  size: 18,
                  color: AppColors.textMain(context),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${AppStrings.of(context, 'a11yTableTitle')}: $title',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...rows.map(
              (r) => Semantics(
                label: '${r.dateLabel}: ${r.valueLabel}. ${r.note}',
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 84,
                        child: Text(
                          r.dateLabel,
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: AppColors.textMain(context),
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          '${r.valueLabel} — ${r.note}',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.textMain(context),
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
