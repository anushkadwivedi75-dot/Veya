import '../../data/models/health_records.dart';
import '../../data/models/test_models.dart';

class ContextualInsight {
  const ContextualInsight({
    required this.id,
    required this.title,
    required this.observation,
    required this.educationalContext,
    required this.category,
    this.isDemoBased = true,
  });

  final String id;
  final String title;
  final String observation;
  final String educationalContext;
  final String category; // Comparison, Symptoms, Timeline, Education
  final bool isDemoBased;
}

/// Rules-based contextual insight engine.
/// Strictly distinguishes recorded observations from clinical conclusions.
class InsightsEngine {
  InsightsEngine._();

  static List<ContextualInsight> generate({
    required List<TestRecord> tests,
    required List<SymptomEntry> symptoms,
    required List<MedicalReport> reports,
  }) {
    final insights = <ContextualInsight>[];

    // 1. Compare comparable LH records if at least 2 exist
    final lhTests = tests
        .where((t) => t.biomarkerCode == 'LH' && t.recordedValue != null)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    if (lhTests.length >= 2) {
      final latest = lhTests.first;
      final prev = lhTests[1];
      final diff = latest.recordedValue! - prev.recordedValue!;
      final direction = diff >= 0 ? 'higher' : 'lower';
      insights.add(
        ContextualInsight(
          id: 'ins-lh-compare',
          title: 'LH reading comparison',
          observation:
              'Your latest recorded LH entry (${latest.formattedResult}) is ${diff.abs().toStringAsFixed(1)} ${latest.unit} $direction than the prior comparable entry (${prev.formattedResult}).',
          educationalContext:
              'Observation only: LH changes naturally with cycle timing, hydration, and day-to-day variation. A single comparison does not indicate a medical condition.',
          category: 'Comparison',
          isDemoBased: latest.isDemoData || prev.isDemoData,
        ),
      );
    }

    // 2. Compare comparable FSH records if at least 2 exist
    final fshTests = tests
        .where((t) => t.biomarkerCode == 'FSH' && t.recordedValue != null)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    if (fshTests.length >= 2) {
      final latest = fshTests.first;
      final prev = fshTests[1];
      insights.add(
        ContextualInsight(
          id: 'ins-fsh-compare',
          title: 'FSH pattern note',
          observation:
              'Two recent FSH entries span from ${prev.formattedResult} to ${latest.formattedResult}.',
          educationalContext:
              'FSH fluctuates frequently, especially during perimenopause. Clinicians typically pair symptoms and medical history rather than reading FSH in isolation.',
          category: 'Comparison',
          isDemoBased: latest.isDemoData || prev.isDemoData,
        ),
      );
    }

    // 3. Frequent symptom observation
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    final recentSymptoms =
        symptoms.where((s) => s.timestamp.isAfter(thirtyDaysAgo)).toList();
    if (recentSymptoms.isNotEmpty) {
      final countMap = <String, int>{};
      for (final s in recentSymptoms) {
        countMap[s.symptom] = (countMap[s.symptom] ?? 0) + 1;
      }
      final topEntry = countMap.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      insights.add(
        ContextualInsight(
          id: 'ins-sym-freq',
          title: 'Recent symptom check-in',
          observation:
              '${recentSymptoms.length} symptom note${recentSymptoms.length == 1 ? '' : 's'} logged in the past 30 days (most recent highlight: "${topEntry.first.key}").',
          educationalContext:
              'Consistent symptom journaling gives your gynecologist concrete timing context beyond memory alone.',
          category: 'Symptoms',
          isDemoBased: recentSymptoms.any((s) => s.isDemoData),
        ),
      );
    }

    // 4. Reports needing manual review
    final reviewCount = reports
        .expand((r) => r.extractedFields)
        .where((f) => f.needsReview)
        .length;
    if (reviewCount > 0) {
      insights.add(
        ContextualInsight(
          id: 'ins-missing-ocr',
          title: 'Timeline items awaiting review',
          observation:
              '$reviewCount laboratory report field${reviewCount == 1 ? '' : 's'} are marked for manual verification.',
          educationalContext:
              'Completing missing values from your original lab printout keeps your Health Passport export accurate before consultations.',
          category: 'Timeline',
          isDemoBased: true,
        ),
      );
    } else if (insights.isEmpty) {
      insights.add(
        const ContextualInsight(
          id: 'ins-empty',
          title: 'Build your baseline calmly',
          observation:
              'Add test scans, symptom entries, or lab reports to unlock contextual comparisons here.',
          educationalContext:
              'VEYA highlights trends strictly as observations — never as diagnostic predictions.',
          category: 'Education',
          isDemoBased: false,
        ),
      );
    }

    return insights;
  }
}
