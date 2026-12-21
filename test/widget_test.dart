import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:veya/core/services/insights_engine.dart';
import 'package:veya/core/services/pdf_export_service.dart';
import 'package:veya/data/providers/veya_providers.dart';
import 'package:veya/data/repositories/demo_data.dart';
import 'package:veya/main.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('VEYA renders Welcome screen and enters 5-tab shell via Demo Mode',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(null),
        ],
        child: const VeyaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('VEYA'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Explore with Demo Profile'), findsOneWidget);

    await tester.ensureVisible(find.text('Explore with Demo Profile'));
    await tester.tap(find.text('Explore with Demo Profile'));
    await tester.pumpAndSettle();

    // Verify all 5 persistent bottom navigation destinations exist
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Test'), findsOneWidget);
    expect(find.text('Insights'), findsOneWidget);
    expect(find.text('Learn'), findsOneWidget);
    expect(find.text('My Health'), findsOneWidget);
    expect(find.text('DEMO DATA'), findsWidgets);

    // Switch through major tabs to verify zero build/layout exceptions
    for (final tab in ['Test', 'Insights', 'Learn', 'My Health']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
    }
    expect(find.text('Health Passport & PDF Export'), findsOneWidget);
  });

  test('InsightsEngine produces non-diagnostic observations from demo records', () {
    final insights = InsightsEngine.generate(
      tests: DemoData.initialTestRecords(),
      symptoms: DemoData.initialSymptoms(),
      reports: DemoData.initialReports(),
    );
    expect(insights, isNotEmpty);
    expect(
      insights.any((i) => i.title.toLowerCase().contains('lh')),
      isTrue,
    );
  });

  test('PdfExportService builds a valid non-empty PDF document', () async {
    final bytes = await PdfExportService.buildHealthPassportPdf(
      profile: DemoData.demoUser,
      tests: DemoData.initialTestRecords(),
      symptoms: DemoData.initialSymptoms(),
      reports: DemoData.initialReports(),
      consultations: DemoData.initialConsultations(),
    );
    expect(bytes.length, greaterThan(500));
  });
}
