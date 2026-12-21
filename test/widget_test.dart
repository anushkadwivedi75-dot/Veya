import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:veya/core/routing/app_router.dart';
import 'package:veya/core/services/assistant_service.dart';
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

  testWidgets('Tremor Control and Blind Accessibility reflect immediately across app',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(null),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const VeyaApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Open Accessibility sheet from Welcome screen and toggle both options
    expect(find.text('Accessibility Options'), findsOneWidget);
    await tester.ensureVisible(find.text('Accessibility Options'));
    await tester.tap(find.text('Accessibility Options'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tremor Control'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Blind / Screen-Reader Mode'));
    await tester.pumpAndSettle();

    expect(container.read(accessibilityProvider).tremorControl, isTrue);
    expect(container.read(accessibilityProvider).blindAccessibility, isTrue);

    await tester.ensureVisible(find.text('Done'));
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    // Enter Demo Mode and verify active banner + accessible Insights table
    await tester.ensureVisible(find.text('Explore with Demo Profile'));
    await tester.tap(find.text('Explore with Demo Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Tremor Control · Screen-Reader & High Contrast'), findsOneWidget);

    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Screen-Reader Data Summary: LH'),
      findsOneWidget,
    );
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

  test('AssistantService switches full chat to Hindi/Marathi and explains hormone levels',
      () async {
    final assistant = LocalEducationalAssistantService();

    // Hindi welcome + suggestions + numeric FSH query
    final hiWelcome = assistant.buildWelcomeMessage('hi');
    expect(hiWelcome.text, contains('नमस्ते'));
    expect(assistant.suggestedQuestions('hi').first, contains('FSH का स्तर'));
    final hiReply = await assistant.ask(question: 'FSH 25', languageCode: 'hi');
    expect(hiReply.text, contains('पाठ्यपुस्तक'));
    expect(hiReply.text, contains('25'));

    // Marathi welcome + suggestions + LH query
    final mrWelcome = assistant.buildWelcomeMessage('mr');
    expect(mrWelcome.text, contains('नमस्कार'));
    expect(assistant.suggestedQuestions('mr').first, contains('FSH ची पातळी'));
    final mrReply = await assistant.ask(question: 'high LH', languageCode: 'mr');
    expect(mrReply.text, contains('पाठ्यपुस्तक'));
    expect(mrReply.text, contains('LH'));

    // English textbook answer for TSH & Prolactin levels
    final enReply = await assistant.ask(
      question: 'what does high TSH signify?',
      languageCode: 'en',
    );
    expect(enReply.text.toLowerCase(), contains('hypothyroidism'));
    expect(enReply.text.toLowerCase(), contains('textbook'));
  });

  testWidgets('Switching language uniformly translates app UI and accessibility banner',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(null),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const VeyaApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Switch to Hindi & enable both accessibility modes
    await container.read(languageProvider.notifier).setLanguage('hi');
    await container.read(accessibilityProvider.notifier).setTremorControl(true);
    await container.read(accessibilityProvider.notifier).setBlindAccessibility(true);
    await container.read(sessionProvider.notifier).signInAsDemo();
    await tester.pumpAndSettle();

    // Enter home tab
    final router = container.read(appRouterProvider);
    router.go('/home');
    await tester.pumpAndSettle();

    // Verify uniform Hindi UI (nav, banner, demo badge, quick actions)
    expect(find.text('होम'), findsOneWidget);
    expect(find.text('मेरा स्वास्थ्य'), findsOneWidget);
    expect(find.text('ट्रेमर नियंत्रण · स्क्रीन-रीडर और उच्च कॉन्ट्रास्ट'), findsOneWidget);
    expect(find.text('डेमो डेटा'), findsWidgets);
    expect(find.text('टेस्ट स्कैन करें'), findsOneWidget);

    // Switch to Marathi and verify uniform Marathi UI
    await container.read(languageProvider.notifier).setLanguage('mr');
    await tester.pumpAndSettle();
    expect(find.text('शिका'), findsOneWidget);
    expect(find.text('माझे आरोग्य'), findsOneWidget);
    expect(find.text('कंपन नियंत्रण · स्क्रीन-रीडर आणि उच्च कॉन्ट्रास्ट'), findsOneWidget);
    expect(find.text('टेस्ट स्कॅन करा'), findsOneWidget);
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
