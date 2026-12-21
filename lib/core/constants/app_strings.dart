import 'package:flutter/material.dart';
import '../../data/models/test_models.dart';
import '../../data/models/user_profile.dart';

/// InheritedWidget placed at the root of [VeyaApp] so any widget (including
/// reusable badges, banners, dialogs, and non-Consumer screens) can read the
/// active language code cleanly and rebuild immediately on change.
class VeyaLangScope extends InheritedWidget {
  const VeyaLangScope({
    super.key,
    required this.languageCode,
    required super.child,
  });

  final String languageCode;

  static String of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<VeyaLangScope>();
    return scope?.languageCode ?? 'en';
  }

  @override
  bool updateShouldNotify(VeyaLangScope oldWidget) =>
      oldWidget.languageCode != languageCode;
}

/// Complete EN / HI / MR localization dictionary for VEYA.
/// Additional Indian languages (Tamil, Telugu, Bengali, Kannada, etc.)
/// can be added directly to [_localizedValues].
class AppStrings {
  AppStrings._();

  static const List<SupportedLanguage> supportedLanguages = [
    SupportedLanguage(code: 'en', name: 'English', nativeName: 'English'),
    SupportedLanguage(code: 'hi', name: 'Hindi', nativeName: 'हिन्दी'),
    SupportedLanguage(code: 'mr', name: 'Marathi', nativeName: 'मराठी'),
  ];

  static String get(String key, String languageCode) {
    final langMap = _localizedValues[languageCode] ?? _localizedValues['en']!;
    return langMap[key] ?? _localizedValues['en']![key] ?? key;
  }

  static String of(BuildContext context, String key) {
    return get(key, VeyaLangScope.of(context));
  }

  static String interestLabel(HealthInterest interest, String lang) {
    switch (interest) {
      case HealthInterest.pcos:
        return get('interestPcos', lang);
      case HealthInterest.perimenopause:
        return get('interestPeri', lang);
      case HealthInterest.general:
        return get('interestGeneral', lang);
    }
  }

  static String testCategoryLabel(TestCategory cat, String lang) {
    switch (cat) {
      case TestCategory.pcos:
        return get('catPcosRelated', lang);
      case TestCategory.perimenopause:
        return get('catPeriRelated', lang);
    }
  }

  static String articleCategory(String englishCat, String lang) {
    final key = 'artCat_$englishCat';
    final val = get(key, lang);
    return val == key ? englishCat : val;
  }

  static String langNativeName(String code) {
    return supportedLanguages
        .firstWhere(
          (l) => l.code == code,
          orElse: () => supportedLanguages.first,
        )
        .nativeName;
  }

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      // Brand & General
      'appName': 'VEYA',
      'tagline': 'Clarity for every hormonal chapter',
      'demoDataLabel': 'DEMO DATA',
      'sampleEditorial': 'SAMPLE EDITORIAL',
      'sampleEditorialNote': 'Sample editorial content',
      'prototypeBadge': 'PROTOTYPE · INDIA-FIRST FEMTECH',
      'demoDisclaimer':
          'Simulated reading for prototype demonstration. Not a medical measurement or diagnosis.',
      'medicalDisclaimer':
          'VEYA provides educational information and record tracking only. It does not diagnose PCOS, perimenopause, or any medical condition.',
      'cancel': 'Cancel',
      'save': 'Save',
      'done': 'Done',
      'close': 'Close',
      'delete': 'Delete',
      'adjust': 'Adjust',
      'skip': 'Skip',
      'continueBtn': 'Continue',
      'back': 'Back',
      'add': 'Add',
      'seeAll': 'See all',
      'viewAll': 'View all',
      'viewHistory': 'Full history',
      'minRead': 'min read',

      // Bottom Nav
      'navHome': 'Home',
      'navTest': 'Test',
      'navInsights': 'Insights',
      'navLearn': 'Learn',
      'navHealth': 'My Health',

      // Health Interests & Categories
      'interestPcos': 'PCOS',
      'interestPeri': 'Perimenopause',
      'interestGeneral': 'General Hormonal Health',
      'catPcosRelated': 'PCOS-Related',
      'catPeriRelated': 'Perimenopause-Related',

      // Article Categories
      'artCat_All': 'All',
      'artCat_Understanding Hormones': 'Understanding Hormones',
      'artCat_PCOS': 'PCOS',
      'artCat_Perimenopause': 'Perimenopause',
      'artCat_Diagnostic Tests': 'Diagnostic Tests',
      'artCat_Understanding Medical Reports': 'Understanding Medical Reports',
      'artCat_Reproductive Health': 'Reproductive Health',
      'artCat_FAQ': 'FAQ',

      // Accessibility
      'a11yTitle': 'Accessibility Setup',
      'a11ySubtitle':
          'Adapt the entire app immediately. Change anytime in Settings.',
      'a11yOptions': 'Accessibility Options',
      'a11yOptionsSub': 'Tremor control & blind accessibility',
      'a11ySection': 'Accessibility',
      'tremorTitle': 'Tremor Control',
      'tremorSub':
          'Larger targets, extra spacing, tap stabilization & calm motion.',
      'tremorBanner': 'Tremor Control',
      'blindTitle': 'Blind / Screen-Reader Mode',
      'blindSub':
          'High contrast, larger bold text, spoken labels & chart tables.',
      'blindBanner': 'Screen-Reader & High Contrast',
      'a11yOnboardTitle': 'Accessibility & comfort',
      'a11yOnboardSub':
          'Tailor VEYA for steady tapping or screen-reader clarity. Turning either option on adapts the entire app right away.',
      'a11yActiveNote':
          'Active now! Controls, contrast, and text adapt immediately. You can adjust this anytime in Profile & Settings.',
      'a11yOptionalNote':
          'Both options are optional and can be toggled anytime from Profile & Settings.',
      'a11yTableTitle': 'Screen-Reader Data Summary',
      'tremorScannerTitle': 'Tremor Control Guidance',
      'tremorScannerBody':
          'Rest your elbows or phone on a flat book/table for steady framing. Capture buttons are enlarged with double-tap protection.',
      'blindScannerTitle': 'Screen-Reader Framing Assistance',
      'blindScannerBody':
          'Center the strip vertically inside the guide frame under bright indoor light, then tap the large Capture Strip button below. Quality checks will be announced after capture.',

      // Welcome & Auth
      'welcomeSubtitle':
          'Understand your hormones with guided at-home strip scanning, longitudinal records, and clinician-ready insights.',
      'pillPcos': 'PCOS Context',
      'pillPeri': 'Perimenopause Support',
      'pillScanner': 'At-Home Strip Scanner',
      'getStarted': 'Get Started',
      'login': 'Log In',
      'exploreDemo': 'Explore with Demo Profile',
      'welcomeBack': 'Welcome back',
      'loginSubtitle':
          'Sign in to access your hormone records, strip scans, and health library.',
      'email': 'Email',
      'password': 'Password',
      'forgotPassword': 'Forgot password?',
      'useDemoAccount': 'Use Demo Account (Ananya)',
      'newToVeya': 'New to VEYA?',
      'createAccount': 'Create account',
      'beginClarity': 'Begin with clarity',
      'registerSubtitle':
          'Passwords are cryptographically hashed locally — never stored in plain text.',
      'fullName': 'Full name',
      'privacyConsentCheck':
          'I understand VEYA stores sensitive health notes privately and does not provide medical diagnosis.',
      'continueOnboarding': 'Continue to personalization',
      'alreadyAccount': 'Already have an account?',
      'resetPassword': 'Reset password',
      'sendResetLink': 'Send reset link',

      // Onboarding
      'stepOf': 'Step',
      'ofWord': 'of',
      'finishOpenVeya': 'Finish & open VEYA',
      'aboutYou': 'A little about you',
      'aboutYouSub':
          'Used only to tailor educational articles and context. You can skip or change these anytime.',
      'ageGroup': 'Age group',
      'preferredLanguage': 'Preferred language',
      'whatBringsYou': 'What brings you to VEYA?',
      'whatBringsYouSub':
          'Choose your primary focus — you can always explore both PCOS and perimenopause modules.',
      'pcosSupportTitle': 'PCOS Support',
      'pcosSupportSub':
          'Explore ovulatory markers, insulin resistance education, symptom patterns, and clinician prep.',
      'periSupportTitle': 'Perimenopause Support',
      'periSupportSub':
          'Understand hot flushes, sleep shifts, mood, FSH/E3G trends, and midlife health.',
      'generalSupportTitle': 'General Hormonal Health',
      'generalSupportSub':
          'Keep structured lab records, learn hormone basics, and explore at your own pace.',
      'relevantSymptoms': 'Relevant symptoms (optional)',
      'relevantSymptomsSub':
          'Selecting symptoms helps organize your journal. VEYA never infers a diagnosis from these answers.',
      'medicalContextTitle': 'Medical context & consent',
      'medicalContextSub':
          'Both fields below are completely optional. Providing them keeps your Health Passport ready for clinic visits.',
      'diagnosisLabel': 'Existing clinician-confirmed diagnosis (optional)',
      'medicationsLabel': 'Current medications / supplements (optional)',
      'whySensitiveTitle': 'Why we ask for sensitive health data',
      'whySensitiveBody':
          'Your health details are stored locally on this device to personalize your educational library and Health Passport PDF. VEYA does not sell health data or make automatic diagnoses.',
      'consentToggleTitle': 'Consent to store health preferences',
      'consentToggleSub':
          'You can withdraw consent or delete all records anytime in Profile & Settings.',

      // Home
      'goodMorning': 'Good morning',
      'goodAfternoon': 'Good afternoon',
      'goodEvening': 'Good evening',
      'healthOverview': 'Health Overview',
      'focusLabel': 'Focus',
      'nonDiagnosticTracking': 'Non-diagnostic tracking',
      'recordedOn': 'Recorded',
      'noTestsYet': 'No tests recorded yet',
      'quickActions': 'Quick Actions',
      'scanTest': 'Scan a Test',
      'scanTestSub': 'Guided strip camera',
      'addReport': 'Add Record',
      'addReportSub': 'PDF or lab photo',
      'logSymptoms': 'Log Symptoms',
      'logSymptomsSub': 'Daily check-in',
      'healthLibrary': 'Health Library',
      'healthLibrarySub': 'Simple hormone guides',
      'haveQuestion': 'Have a question about hormones?',
      'haveQuestionSub':
          'Ask Veya Assist to explain lab terms, PCOS vs PCOD, or perimenopause.',
      'recentActivity': 'Recent Activity',
      'forYou': 'Recommended Reading',
      'curatedFor': 'Curated for',
      'notificationsTitle': 'Updates & Reminders',
      'quickSymptomLog': 'Quick symptom log',
      'intensityLabel': 'Intensity',
      'optionalNote': 'Optional note',
      'saveSymptomBtn': 'Save symptom entry',

      // Testing & Scanner
      'hormoneTesting': 'Hormone Testing',
      'history': 'History',
      'smartStripScanner': 'Smart Strip Scanner',
      'testingHeroSub':
          'Select a compatible test category below to review marker details, preparation steps, and launch the prototype scanner.',
      'chooseCategory': 'Choose a test category',
      'recentTestLogs': 'Recent Test Logs',
      'guideAndLimits': 'Guide & limits',
      'scanStrip': 'Scan strip',
      'importantLimitation': 'Important limitation',
      'testingLimitationBody':
          'Neither PCOS nor perimenopause can be diagnosed by a single urine test strip. Prototype readings generated by the scanner are simulated DEMO DATA.',
      'selectBiomarkerStrip': 'Select biomarker strip',
      'scanningInstructions': 'Scanning instructions',
      'scanningInstructionsBody':
          'Place the strip flat on a light, non-glossy surface. Align the C and T lines inside the vertical frame. Avoid shadows and direct flash.',
      'gallery': 'Gallery',
      'captureStrip': 'Capture strip',
      'simulateScan': 'Simulate scan',
      'retake': 'Retake',
      'generateDemoResult': 'Generate demo result',
      'analyzing': 'Analyzing...',
      'recordedResult': 'Recorded Result',
      'testAndMarker': 'Test & Marker',
      'resultExplanation': 'Result Explanation',
      'manufacturerRefNote': 'Manufacturer Reference Note',
      'limitationsUncertainty': 'Limitations & uncertainty',
      'learnMore': 'Learn more',
      'viewTrends': 'View trends',
      'openFullHistory': 'Open full test history',
      'testHistory': 'Test History',
      'searchMarkerHint': 'Search marker or test name...',
      'noMatchingTests': 'No matching test records',

      // Insights
      'hormoneInsights': 'Hormone Insights',
      'hormoneHistory': 'Hormone history',
      'unitLabel': 'Unit',
      'longitudinalEntries': 'Longitudinal entries',
      'pcosCompanion': 'PCOS Companion',
      'symptomsAndPrep': 'Symptoms & prep',
      'perimenopauseCompanion': 'Perimenopause',
      'sleepWarmthLog': 'Sleep & warmth log',
      'contextualInsights': 'Contextual Insights',
      'observationsOnlySub': 'Observations only — never diagnostic predictions',
      'healthTimeline': 'Health Timeline',
      'healthTimelineSub': 'Tests, symptoms, reports & consultations combined',

      // PCOS & Perimenopause
      'pcosCompanionFull': 'PCOS Health Companion',
      'periCompanionFull': 'Perimenopause Companion',
      'logCheckIn': 'Log check-in',
      'logTransition': 'Log transition',
      'beyondCycleCounting': 'Beyond cycle counting',
      'keyPillars': 'Key pillars to understand',
      'androgenBalance': 'Androgen Balance',
      'insulinResistance': 'Insulin Resistance',
      'ovulatoryHealth': 'Ovulatory Health',
      'symptomNotes': 'Symptom & irregularity notes',
      'relatedTestsReports': 'Related Tests & Reports',
      'consultationPrep': 'Consultation preparation',
      'navigatingTransition': 'Navigating the broader transition',
      'avgLoggedSleep': 'Avg logged sleep',
      'hotFlushJournal': 'Hot flush, sleep & mood journal',
      'clinicSummary': 'Clinic Summary',

      // Reports
      'medicalReports': 'Medical Reports',
      'ocrPrototypeTitle': 'OCR Analyzer Prototype',
      'ocrPrototypeBody':
          'No external OCR or AI API is connected yet. Uploaded reports are stored with editable fields — VEYA never invents clinical values or treats a report as a standalone diagnosis.',
      'uploadPdf': 'Upload PDF',
      'uploadPhoto': 'Upload Photo',
      'storedReports': 'Stored Reports',
      'manualEntry': 'Manual entry',
      'needsReview': 'Needs review',
      'fieldsLabel': 'fields',
      'plainLangSummary': 'Plain-language summary',
      'extractedFields': 'Extracted fields (tap to correct)',

      // Library
      'searchLibraryHint': 'Search PCOS, FSH, lab reports...',
      'askVeyaAssist': 'Ask Veya Assist',
      'askVeyaAssistSub': 'Plain-language answers on hormones & lab terms',
      'sourceReviewNote': 'Source & review note',
      'askFollowUp': 'Ask Veya Assist a follow-up question',

      // My Health Hub & Passport
      'myHealth': 'My Health',
      'testsLabel': 'Tests',
      'symptomsLabel': 'Symptoms',
      'reportsLabel': 'Reports',
      'passportAndCare': 'Health Passport & Care',
      'passportPdfTitle': 'Health Passport & PDF Export',
      'passportPdfSub': 'Export selected records cleanly for your clinician',
      'reportAnalyzerTitle': 'Medical Report Analyzer',
      'reportAnalyzerSub': 'PDF/photo lab reports with manual OCR verification',
      'dedicatedJourneys': 'Dedicated Journeys',
      'supportAndSettings': 'Support & Settings',
      'veyaAssist': 'Veya Assist',
      'veyaAssistSub': 'Educational hormone & report terminology guide',
      'profilePrivacyTitle': 'Profile, Privacy & Settings',
      'profilePrivacySub': 'Theme, language (EN/HI/MR), consent & data controls',
      'healthPassport': 'Health Passport',
      'selectPdfSections': 'Select sections to include in PDF',
      'testRecordsItem': 'Test records',
      'symptomHistoryItem': 'Symptom history',
      'uploadedReportsItem': 'Uploaded lab reports',
      'consultationNotesItem': 'Consultation notes',
      'pdfShareConsent':
          'I explicitly consent to export these selected health records as a PDF for personal review or sharing with my clinician.',
      'exportPdfBtn': 'Export Health Passport PDF',
      'generatingPdf': 'Generating PDF...',
      'addNote': 'Add note',

      // Profile & Settings
      'profileSettings': 'Profile & Settings',
      'preferences': 'Preferences',
      'darkMode': 'Dark mode',
      'darkModeSub': 'Deep plum & muted lavender palette',
      'language': 'Language',
      'chooseLanguage': 'Choose language',
      'remindersTitle': 'Test & check-in reminders',
      'remindersSub': 'FCM-ready notification preferences',
      'privacyConsent': 'Privacy & Consent',
      'accountAndData': 'Account & Data',
      'changePassword': 'Change password',
      'aboutVeya': 'About VEYA',
      'helpSupport': 'Help & support',
      'deleteAllReset': 'Delete all local data & reset',
      'logout': 'Log out',
      'editProfile': 'Edit profile',
      'saveChanges': 'Save changes',
      'primaryHealthFocus': 'Primary health focus',
    },
    'hi': {
      // Brand & General
      'appName': 'VEYA',
      'tagline': 'हर हार्मोनल चरण के लिए स्पष्टता',
      'demoDataLabel': 'डेमो डेटा',
      'sampleEditorial': 'नमूना लेख',
      'sampleEditorialNote': 'नमूना शैक्षिक सामग्री',
      'prototypeBadge': 'प्रोटोटाइप · भारत-केंद्रित फेमटेक',
      'demoDisclaimer':
          'प्रोटोटाइप प्रदर्शन के लिए सिम्युलेटेड रीडिंग। यह चिकित्सकीय माप या निदान नहीं है।',
      'medicalDisclaimer':
          'VEYA केवल शैक्षिक जानकारी और रिकॉर्ड ट्रैकिंग प्रदान करता है। यह PCOS, पेरीमेनोपॉज़ या किसी भी बीमारी का निदान नहीं करता।',
      'cancel': 'रद्द करें',
      'save': 'सहेजें',
      'done': 'पूर्ण',
      'close': 'बंद करें',
      'delete': 'हटाएँ',
      'adjust': 'बदलें',
      'skip': 'छोड़ें',
      'continueBtn': 'आगे बढ़ें',
      'back': 'वापस',
      'add': 'जोड़ें',
      'seeAll': 'सभी देखें',
      'viewAll': 'सभी देखें',
      'viewHistory': 'पूरा इतिहास',
      'minRead': 'मिनट पढ़ें',

      // Bottom Nav
      'navHome': 'होम',
      'navTest': 'टेस्ट',
      'navInsights': 'इनसाइट्स',
      'navLearn': 'जानें',
      'navHealth': 'मेरा स्वास्थ्य',

      // Health Interests & Categories
      'interestPcos': 'PCOS',
      'interestPeri': 'पेरीमेनोपॉज़',
      'interestGeneral': 'सामान्य हार्मोन स्वास्थ्य',
      'catPcosRelated': 'PCOS संबंधी',
      'catPeriRelated': 'पेरीमेनोपॉज़ संबंधी',

      // Article Categories
      'artCat_All': 'सभी',
      'artCat_Understanding Hormones': 'हार्मोन्स को समझें',
      'artCat_PCOS': 'PCOS',
      'artCat_Perimenopause': 'पेरीमेनोपॉज़',
      'artCat_Diagnostic Tests': 'डायग्नोस्टिक टेस्ट',
      'artCat_Understanding Medical Reports': 'मेडिकल रिपोर्ट समझें',
      'artCat_Reproductive Health': 'प्रजनन स्वास्थ्य',
      'artCat_FAQ': 'सामान्य प्रश्न',

      // Accessibility
      'a11yTitle': 'सुगम्यता सेटिंग्स',
      'a11ySubtitle':
          'पूरा ऐप तुरंत अनुकूलित करें। कभी भी सेटिंग्स में बदलें।',
      'a11yOptions': 'सुगम्यता विकल्प',
      'a11yOptionsSub': 'ट्रेमर नियंत्रण और दृष्टिबाधित सहायता',
      'a11ySection': 'सुगम्यता',
      'tremorTitle': 'ट्रेमर नियंत्रण',
      'tremorSub':
          'बड़े बटन, अतिरिक्त दूरी, स्थिर टैप सुरक्षा और शांत एनीमेशन।',
      'tremorBanner': 'ट्रेमर नियंत्रण',
      'blindTitle': 'दृष्टिबाधित / स्क्रीन-रीडर मोड',
      'blindSub':
          'उच्च कॉन्ट्रास्ट, बड़ा बोल्ड टेक्स्ट, ऑडियो लेबल और चार्ट तालिका।',
      'blindBanner': 'स्क्रीन-रीडर और उच्च कॉन्ट्रास्ट',
      'a11yOnboardTitle': 'सुगम्यता और सुविधा',
      'a11yOnboardSub':
          'स्थिर टैपिंग या स्क्रीन-रीडर स्पष्टता के लिए VEYA को अनुकूलित करें। किसी भी विकल्प को चुनते ही पूरा ऐप तुरंत बदल जाएगा।',
      'a11yActiveNote':
          'सक्रिय! नियंत्रण, कॉन्ट्रास्ट और टेक्स्ट तुरंत अनुकूलित हो गए हैं। आप इसे प्रोफ़ाइल और सेटिंग्स में कभी भी बदल सकते हैं।',
      'a11yOptionalNote':
          'दोनों विकल्प वैकल्पिक हैं और सेटिंग्स से कभी भी बदले जा सकते हैं।',
      'a11yTableTitle': 'स्क्रीन-रीडर डेटा सारांश',
      'tremorScannerTitle': 'ट्रेमर नियंत्रण मार्गदर्शन',
      'tremorScannerBody':
          'स्थिर फ़्रेम के लिए कोहनी या फ़ोन किसी मेज़/किताब पर रखें। कैप्चर बटन बड़े और सुरक्षित हैं।',
      'blindScannerTitle': 'स्क्रीन-रीडर फ़्रेम सहायता',
      'blindScannerBody':
          'रोशनी में स्ट्रिप को गाइड फ़्रेम के बीच सीधा रखें और नीचे बड़ा कैप्चर बटन दबाएँ। गुणवत्ता की सूचना आवाज़ में दी जाएगी।',

      // Welcome & Auth
      'welcomeSubtitle':
          'गाइडेड टेस्ट स्ट्रिप स्कैनिंग, स्वास्थ्य रिकॉर्ड और सरल शिक्षा के साथ अपने हार्मोन्स को समझें।',
      'pillPcos': 'PCOS जानकारी',
      'pillPeri': 'पेरीमेनोपॉज़ सहायता',
      'pillScanner': 'होम स्ट्रिप स्कैनर',
      'getStarted': 'शुरू करें',
      'login': 'लॉग इन',
      'exploreDemo': 'डेमो प्रोफ़ाइल से देखें',
      'welcomeBack': 'फिर से स्वागत है',
      'loginSubtitle':
          'अपने हार्मोन रिकॉर्ड, टेस्ट स्कैन और स्वास्थ्य लाइब्रेरी देखने के लिए लॉग इन करें।',
      'email': 'ईमेल',
      'password': 'पासवर्ड',
      'forgotPassword': 'पासवर्ड भूल गए?',
      'useDemoAccount': 'डेमो खाता उपयोग करें (अनन्या)',
      'newToVeya': 'VEYA पर नए हैं?',
      'createAccount': 'खाता बनाएँ',
      'beginClarity': 'स्पष्टता के साथ शुरुआत',
      'registerSubtitle':
          'पासवर्ड स्थानीय रूप से एन्क्रिप्ट (हैश) करके सुरक्षित रखे जाते हैं।',
      'fullName': 'पूरा नाम',
      'privacyConsentCheck':
          'मैं समझती हूँ कि VEYA संवेदनशील स्वास्थ्य जानकारी निजी रखता है और चिकित्सकीय निदान नहीं करता।',
      'continueOnboarding': 'व्यक्तिगत सेटअप पर जाएँ',
      'alreadyAccount': 'पहले से खाता है?',
      'resetPassword': 'पासवर्ड रीसेट करें',
      'sendResetLink': 'रीसेट लिंक भेजें',

      // Onboarding
      'stepOf': 'चरण',
      'ofWord': 'में से',
      'finishOpenVeya': 'पूरा करें और VEYA खोलें',
      'aboutYou': 'आपके बारे में थोड़ी जानकारी',
      'aboutYouSub':
          'केवल प्रासंगिक लेख दिखाने के लिए उपयोग। आप इसे कभी भी छोड़ या बदल सकती हैं।',
      'ageGroup': 'आयु वर्ग',
      'preferredLanguage': 'पसंदीदा भाषा',
      'whatBringsYou': 'आप VEYA का उपयोग किसलिए कर रही हैं?',
      'whatBringsYouSub':
          'अपना मुख्य फ़ोकस चुनें — आप दोनों मॉड्यूल कभी भी देख सकती हैं।',
      'pcosSupportTitle': 'PCOS सहायता',
      'pcosSupportSub':
          'ओव्यूलेशन मार्कर, इंसुलिन जानकारी, लक्षण और डॉक्टर की तैयारी।',
      'periSupportTitle': 'पेरीमेनोपॉज़ सहायता',
      'periSupportSub':
          'हॉट फ़्लश, नींद में बदलाव, मूड, FSH/E3G रुझान और स्वास्थ्य शिक्षा।',
      'generalSupportTitle': 'सामान्य हार्मोन स्वास्थ्य',
      'generalSupportSub':
          'लैब रिपोर्ट सुरक्षित रखें और अपनी गति से हार्मोन्स को समझें।',
      'relevantSymptoms': 'प्रासंगिक लक्षण (वैकल्पिक)',
      'relevantSymptomsSub':
          'लक्षण चुनने से जर्नल व्यवस्थित रहता है। VEYA इससे निदान नहीं निकालता।',
      'medicalContextTitle': 'मेडिकल संदर्भ और सहमति',
      'medicalContextSub':
          'नीचे के दोनों फ़ील्ड वैकल्पिक हैं। ये हेल्थ पासपोर्ट के लिए उपयोगी हैं।',
      'diagnosisLabel': 'डॉक्टर द्वारा पुष्ट पिछला निदान (वैकल्पिक)',
      'medicationsLabel': 'वर्तमान दवाएँ / सप्लीमेंट्स (वैकल्पिक)',
      'whySensitiveTitle': 'हम यह जानकारी क्यों पूछते हैं',
      'whySensitiveBody':
          'आपकी जानकारी केवल इस डिवाइस पर सुरक्षित रखी जाती है ताकि शिक्षा और PDF पासपोर्ट व्यक्तिगत बन सकें।',
      'consentToggleTitle': 'स्वास्थ्य प्राथमिकताएँ सहेजने की सहमति',
      'consentToggleSub':
          'आप सेटिंग्स में कभी भी सहमति वापस ले सकती हैं या डेटा हटा सकती हैं।',

      // Home
      'goodMorning': 'सुप्रभात',
      'goodAfternoon': 'नमस्कार',
      'goodEvening': 'शुभ संध्या',
      'healthOverview': 'स्वास्थ्य सारांश',
      'focusLabel': 'फ़ोकस',
      'nonDiagnosticTracking': 'गैर-निदान ट्रैकिंग',
      'recordedOn': 'दर्ज किया गया',
      'noTestsYet': 'अभी कोई टेस्ट दर्ज नहीं है',
      'quickActions': 'त्वरित कार्य',
      'scanTest': 'टेस्ट स्कैन करें',
      'scanTestSub': 'गाइडेड स्ट्रिप कैमरा',
      'addReport': 'रिकॉर्ड जोड़ें',
      'addReportSub': 'PDF या लैब फ़ोटो',
      'logSymptoms': 'लक्षण दर्ज करें',
      'logSymptomsSub': 'दैनिक चेक-इन',
      'healthLibrary': 'स्वास्थ्य लाइब्रेरी',
      'healthLibrarySub': 'सरल हार्मोन गाइड',
      'haveQuestion': 'हार्मोन्स के बारे में कोई सवाल है?',
      'haveQuestionSub':
          'वेया असिस्ट से लैब शब्द, PCOS बनाम PCOD या पेरीमेनोपॉज़ समझें।',
      'recentActivity': 'हाल की गतिविधि',
      'forYou': 'आपके लिए लेख',
      'curatedFor': 'चयनित:',
      'notificationsTitle': 'अपडेट और रिमाइंडर',
      'quickSymptomLog': 'त्वरित लक्षण लॉग',
      'intensityLabel': 'तीव्रता',
      'optionalNote': 'वैकल्पिक नोट',
      'saveSymptomBtn': 'लक्षण सहेजें',

      // Testing & Scanner
      'hormoneTesting': 'हार्मोन टेस्टिंग',
      'history': 'इतिहास',
      'smartStripScanner': 'स्मार्ट स्ट्रिप स्कैनर',
      'testingHeroSub':
          'मार्कर विवरण, तैयारी के चरण और प्रोटोटाइप स्कैनर खोलने के लिए टेस्ट श्रेणी चुनें।',
      'chooseCategory': 'टेस्ट श्रेणी चुनें',
      'recentTestLogs': 'हाल के टेस्ट रिकॉर्ड',
      'guideAndLimits': 'गाइड और सीमाएँ',
      'scanStrip': 'स्ट्रिप स्कैन करें',
      'importantLimitation': 'महत्वपूर्ण सीमा',
      'testingLimitationBody':
          'किसी एक यूरिन टेस्ट स्ट्रिप से PCOS या पेरीमेनोपॉज़ का निदान नहीं हो सकता। स्कैनर रीडिंग सिम्युलेटेड डेमो डेटा हैं।',
      'selectBiomarkerStrip': 'बायोमार्कर स्ट्रिप चुनें',
      'scanningInstructions': 'स्कैनिंग निर्देश',
      'scanningInstructionsBody':
          'स्ट्रिप को हल्की, बिना चमक वाली समतल सतह पर रखें। C और T रेखाएँ फ़्रेम के अंदर रखें।',
      'gallery': 'गैलरी',
      'captureStrip': 'स्ट्रिप कैप्चर करें',
      'simulateScan': 'सिम्युलेट स्कैन',
      'retake': 'दोबारा लें',
      'generateDemoResult': 'डेमो परिणाम बनाएँ',
      'analyzing': 'विश्लेषण जारी...',
      'recordedResult': 'दर्ज परिणाम',
      'testAndMarker': 'टेस्ट और मार्कर',
      'resultExplanation': 'परिणाम विवरण',
      'manufacturerRefNote': 'निर्माता रेफ़रेंस नोट',
      'limitationsUncertainty': 'सीमाएँ और अनिश्चितता',
      'learnMore': 'और जानें',
      'viewTrends': 'रुझान देखें',
      'openFullHistory': 'पूरा टेस्ट इतिहास खोलें',
      'testHistory': 'टेस्ट इतिहास',
      'searchMarkerHint': 'मार्कर या टेस्ट का नाम खोजें...',
      'noMatchingTests': 'कोई मिलता टेस्ट रिकॉर्ड नहीं मिला',

      // Insights
      'hormoneInsights': 'हार्मोन इनसाइट्स',
      'hormoneHistory': 'हार्मोन इतिहास',
      'unitLabel': 'यूनिट',
      'longitudinalEntries': 'समय के अनुसार रिकॉर्ड',
      'pcosCompanion': 'PCOS साथी',
      'symptomsAndPrep': 'लक्षण और तैयारी',
      'perimenopauseCompanion': 'पेरीमेनोपॉज़',
      'sleepWarmthLog': 'नींद और गर्मी लॉग',
      'contextualInsights': 'संदर्भित इनसाइट्स',
      'observationsOnlySub': 'केवल अवलोकन — निदान की भविष्यवाणी नहीं',
      'healthTimeline': 'स्वास्थ्य टाइमलाइन',
      'healthTimelineSub': 'टेस्ट, लक्षण, रिपोर्ट और परामर्श एक साथ',

      // PCOS & Perimenopause
      'pcosCompanionFull': 'PCOS स्वास्थ्य साथी',
      'periCompanionFull': 'पेरीमेनोपॉज़ साथी',
      'logCheckIn': 'चेक-इन दर्ज करें',
      'logTransition': 'बदलाव दर्ज करें',
      'beyondCycleCounting': 'पीरियड गिनती से आगे',
      'keyPillars': 'समझने योग्य मुख्य स्तंभ',
      'androgenBalance': 'एंड्रोजन संतुलन',
      'insulinResistance': 'इंसुलिन प्रतिरोध',
      'ovulatoryHealth': 'ओव्यूलेशन स्वास्थ्य',
      'symptomNotes': 'लक्षण और अनियमितता नोट्स',
      'relatedTestsReports': 'संबंधित टेस्ट और रिपोर्ट्स',
      'consultationPrep': 'परामर्श की तैयारी',
      'navigatingTransition': 'इस व्यापक बदलाव को समझें',
      'avgLoggedSleep': 'औसत दर्ज नींद',
      'hotFlushJournal': 'हॉट फ़्लश, नींद और मूड जर्नल',
      'clinicSummary': 'क्लिनिक सारांश',

      // Reports
      'medicalReports': 'मेडिकल रिपोर्ट्स',
      'ocrPrototypeTitle': 'OCR विश्लेषक प्रोटोटाइप',
      'ocrPrototypeBody':
          'बाहरी OCR/AI API अभी जुड़ा नहीं है। अपलोड रिपोर्ट्स के मान संपादन योग्य हैं — VEYA कोई भी मेडिकल अंक मन से नहीं बनाता।',
      'uploadPdf': 'PDF अपलोड करें',
      'uploadPhoto': 'फ़ोटो अपलोड करें',
      'storedReports': 'सुरक्षित रिपोर्ट्स',
      'manualEntry': 'मैनुअल प्रविष्टि',
      'needsReview': 'समीक्षा आवश्यक',
      'fieldsLabel': 'फ़ील्ड',
      'plainLangSummary': 'सरल भाषा सारांश',
      'extractedFields': 'निकाले गए फ़ील्ड (सुधारने के लिए टैप करें)',

      // Library
      'searchLibraryHint': 'PCOS, FSH, लैब रिपोर्ट खोजें...',
      'askVeyaAssist': 'वेया असिस्ट से पूछें',
      'askVeyaAssistSub': 'हार्मोन और लैब शब्दों के सरल उत्तर',
      'sourceReviewNote': 'स्रोत और समीक्षा नोट',
      'askFollowUp': 'वेया असिस्ट से अगला प्रश्न पूछें',

      // My Health Hub & Passport
      'myHealth': 'मेरा स्वास्थ्य',
      'testsLabel': 'टेस्ट',
      'symptomsLabel': 'लक्षण',
      'reportsLabel': 'रिपोर्ट्स',
      'passportAndCare': 'हेल्थ पासपोर्ट और देखभाल',
      'passportPdfTitle': 'हेल्थ पासपोर्ट और PDF निर्यात',
      'passportPdfSub': 'डॉक्टर के लिए चयनित रिकॉर्ड PDF में निकालें',
      'reportAnalyzerTitle': 'मेडिकल रिपोर्ट विश्लेषक',
      'reportAnalyzerSub': 'PDF/फ़ोटो रिपोर्ट और मैनुअल सत्यापन',
      'dedicatedJourneys': 'विशेष स्वास्थ्य यात्राएँ',
      'supportAndSettings': 'सहायता और सेटिंग्स',
      'veyaAssist': 'वेया असिस्ट',
      'veyaAssistSub': 'हार्मोन और रिपोर्ट शब्दावली गाइड',
      'profilePrivacyTitle': 'प्रोफ़ाइल, गोपनीयता और सेटिंग्स',
      'profilePrivacySub': 'थीम, भाषा (EN/HI/MR), सहमति और डेटा नियंत्रण',
      'healthPassport': 'हेल्थ पासपोर्ट',
      'selectPdfSections': 'PDF में शामिल करने के अनुभाग चुनें',
      'testRecordsItem': 'टेस्ट रिकॉर्ड',
      'symptomHistoryItem': 'लक्षण इतिहास',
      'uploadedReportsItem': 'अपलोड लैब रिपोर्ट्स',
      'consultationNotesItem': 'परामर्श नोट्स',
      'pdfShareConsent':
          'मैं इन चयनित स्वास्थ्य रिकॉर्ड्स को PDF के रूप में निर्यात करने की स्पष्ट सहमति देती हूँ।',
      'exportPdfBtn': 'हेल्थ पासपोर्ट PDF निर्यात करें',
      'generatingPdf': 'PDF बन रहा है...',
      'addNote': 'नोट जोड़ें',

      // Profile & Settings
      'profileSettings': 'प्रोफ़ाइल और सेटिंग्स',
      'preferences': 'प्राथमिकताएँ',
      'darkMode': 'डार्क मोड',
      'darkModeSub': 'गहरा प्लम और लैवेंडर रंग थीम',
      'language': 'भाषा',
      'chooseLanguage': 'भाषा चुनें',
      'remindersTitle': 'टेस्ट और चेक-इन रिमाइंडर',
      'remindersSub': 'FCM-तैयार सूचना प्राथमिकताएँ',
      'privacyConsent': 'गोपनीयता और सहमति',
      'accountAndData': 'खाता और डेटा',
      'changePassword': 'पासवर्ड बदलें',
      'aboutVeya': 'VEYA के बारे में',
      'helpSupport': 'सहायता और समर्थन',
      'deleteAllReset': 'सभी स्थानीय डेटा हटाएँ और रीसेट करें',
      'logout': 'लॉग आउट',
      'editProfile': 'प्रोफ़ाइल संपादित करें',
      'saveChanges': 'बदलाव सहेजें',
      'primaryHealthFocus': 'मुख्य स्वास्थ्य फ़ोकस',
    },
    'mr': {
      // Brand & General
      'appName': 'VEYA',
      'tagline': 'प्रत्येक हार्मोनल टप्प्यासाठी स्पष्टता',
      'demoDataLabel': 'डेमो डेटा',
      'sampleEditorial': 'नमुना लेख',
      'sampleEditorialNote': 'नमुना शैक्षणिक माहिती',
      'prototypeBadge': 'प्रोटोटाइप · भारत-केंद्रित फेमटेक',
      'demoDisclaimer':
          'प्रोटोटाइप प्रात्यक्षिकासाठी सिम्युलेटेड वाचन. हे वैद्यकीय मोजमाप किंवा निदान नाही.',
      'medicalDisclaimer':
          'VEYA फक्त शैक्षणिक माहिती आणि नोंदी ठेवण्यासाठी आहे. हे PCOS, पेरीमेनोपॉझ किंवा कोणत्याही आजाराचे निदान करत नाही.',
      'cancel': 'रद्द करा',
      'save': 'जतन करा',
      'done': 'पूर्ण',
      'close': 'बंद करा',
      'delete': 'हटवा',
      'adjust': 'बदला',
      'skip': 'वगळा',
      'continueBtn': 'पुढे जा',
      'back': 'मागे',
      'add': 'जोडा',
      'seeAll': 'सर्व पहा',
      'viewAll': 'सर्व पहा',
      'viewHistory': 'संपूर्ण इतिहास',
      'minRead': 'मिनिटे वाचन',

      // Bottom Nav
      'navHome': 'होम',
      'navTest': 'टेस्ट',
      'navInsights': 'इनसाइट्स',
      'navLearn': 'शिका',
      'navHealth': 'माझे आरोग्य',

      // Health Interests & Categories
      'interestPcos': 'PCOS',
      'interestPeri': 'पेरीमेनोपॉझ',
      'interestGeneral': 'सामान्य हार्मोन आरोग्य',
      'catPcosRelated': 'PCOS संबंधित',
      'catPeriRelated': 'पेरीमेनोपॉझ संबंधित',

      // Article Categories
      'artCat_All': 'सर्व',
      'artCat_Understanding Hormones': 'हार्मोन्स समजून घ्या',
      'artCat_PCOS': 'PCOS',
      'artCat_Perimenopause': 'पेरीमेनोपॉझ',
      'artCat_Diagnostic Tests': 'डायग्नोस्टिक टेस्ट',
      'artCat_Understanding Medical Reports': 'वैद्यकीय अहवाल समजून घ्या',
      'artCat_Reproductive Health': 'प्रजनन आरोग्य',
      'artCat_FAQ': 'नेहमीचे प्रश्न',

      // Accessibility
      'a11yTitle': 'सुलभता सेटिंग्ज',
      'a11ySubtitle':
          'संपूर्ण अ‍ॅप लगेच अनुकूल करा. सेटिंग्जमध्ये कधीही बदला.',
      'a11yOptions': 'सुलभता पर्याय',
      'a11yOptionsSub': 'कंपन नियंत्रण आणि अंध सुलभता',
      'a11ySection': 'सुलभता',
      'tremorTitle': 'कंपन (ट्रेमर) नियंत्रण',
      'tremorSub':
          'मोठी बटणे, जास्त अंतर, स्थिर टॅप सुरक्षा आणि शांत अ‍ॅनिमेशन.',
      'tremorBanner': 'कंपन नियंत्रण',
      'blindTitle': 'अंध / स्क्रीन-रीडर मोड',
      'blindSub':
          'उच्च कॉन्ट्रास्ट, मोठा ठळक मजकूर, ऑडिओ लेबल आणि चार्ट तक्ता.',
      'blindBanner': 'स्क्रीन-रीडर आणि उच्च कॉन्ट्रास्ट',
      'a11yOnboardTitle': 'सुलभता आणि सोय',
      'a11yOnboardSub':
          'स्थिर टॅपिंग किंवा स्क्रीन-रीडर स्पष्टतेसाठी VEYA अनुकूल करा. निवडताच संपूर्ण अ‍ॅप लगेच बदलते.',
      'a11yActiveNote':
          'सक्रिय! बटणे, कॉन्ट्रास्ट आणि मजकूर लगेच बदलले आहेत. तुम्ही हे सेटिंग्जमध्ये कधीही बदलू शकता.',
      'a11yOptionalNote':
          'दोन्ही पर्याय ऐच्छिक आहेत आणि सेटिंग्जमधून कधीही बदलता येतात.',
      'a11yTableTitle': 'स्क्रीन-रीडर डेटा सारांश',
      'tremorScannerTitle': 'कंपन नियंत्रण मार्गदर्शन',
      'tremorScannerBody':
          'स्थिर फोटोसाठी कोपर किंवा फोन सपाट जागेवर ठेवा. कॅप्चर बटणे मोठी व सुरक्षित आहेत.',
      'blindScannerTitle': 'स्क्रीन-रीडर फ्रेम मदत',
      'blindScannerBody':
          'प्रकाशात स्ट्रिप फ्रेमच्या मधोमध ठेवा आणि खालील मोठे कॅप्चर बटण दाबा. गुणवत्तेची माहिती बोलून सांगितली जाईल.',

      // Welcome & Auth
      'welcomeSubtitle':
          'मार्गदर्शित टेस्ट स्ट्रिप स्कॅनिंग, आरोग्य नोंदी आणि सोप्या माहितीसह तुमचे हार्मोन्स समजून घ्या.',
      'pillPcos': 'PCOS माहिती',
      'pillPeri': 'पेरीमेनोपॉझ मदत',
      'pillScanner': 'होम स्ट्रिप स्कॅनर',
      'getStarted': 'सुरू करा',
      'login': 'लॉग इन',
      'exploreDemo': 'डेमो प्रोफाइलने पहा',
      'welcomeBack': 'पुन्हा स्वागत आहे',
      'loginSubtitle':
          'तुमच्या हार्मोन नोंदी, स्कॅन आणि आरोग्य ग्रंथालय पाहण्यासाठी लॉग इन करा.',
      'email': 'ईमेल',
      'password': 'पासवर्ड',
      'forgotPassword': 'पासवर्ड विसरलात?',
      'useDemoAccount': 'डेमो खाते वापरा (अनन्या)',
      'newToVeya': 'VEYA वर नवीन आहात?',
      'createAccount': 'खाते तयार करा',
      'beginClarity': 'स्पष्टतेने सुरुवात करा',
      'registerSubtitle':
          'पासवर्ड स्थानिकरीत्या सुरक्षित हॅश स्वरूपात साठवले जातात.',
      'fullName': 'पूर्ण नाव',
      'privacyConsentCheck':
          'मला समजते की VEYA संवेदनशील आरोग्य माहिती खाजगी ठेवते आणि वैद्यकीय निदान करत नाही.',
      'continueOnboarding': 'वैयक्तिक सेटअपकडे जा',
      'alreadyAccount': 'आधीच खाते आहे?',
      'resetPassword': 'पासवर्ड रीसेट करा',
      'sendResetLink': 'रीसेट लिंक पाठवा',

      // Onboarding
      'stepOf': 'टप्पा',
      'ofWord': 'पैकी',
      'finishOpenVeya': 'पूर्ण करा आणि VEYA उघडा',
      'aboutYou': 'तुमच्याबद्दल थोडी माहिती',
      'aboutYouSub':
          'फक्त संबंधित लेख दाखवण्यासाठी वापरले जाते. तुम्ही हे वगळू किंवा बदलू शकता.',
      'ageGroup': 'वयोगट',
      'preferredLanguage': 'आवडती भाषा',
      'whatBringsYou': 'तुम्ही VEYA कशासाठी वापरत आहात?',
      'whatBringsYouSub':
          'तुमचा मुख्य विषय निवडा — तुम्ही दोन्ही विभाग कधीही पाहू शकता.',
      'pcosSupportTitle': 'PCOS मदत',
      'pcosSupportSub':
          'ओव्हुलेशन मार्कर्स, इन्सुलिन माहिती, लक्षणे आणि डॉक्टर भेटीची तयारी.',
      'periSupportTitle': 'पेरीमेनोपॉझ मदत',
      'periSupportSub':
          'हॉट फ्लश, झोपेतील बदल, मूड, FSH/E3G कल आणि आरोग्य माहिती.',
      'generalSupportTitle': 'सामान्य हार्मोन आरोग्य',
      'generalSupportSub':
          'लॅब अहवाल जतन करा आणि तुमच्या गतीने हार्मोन्स समजून घ्या.',
      'relevantSymptoms': 'संबंधित लक्षणे (ऐच्छिक)',
      'relevantSymptomsSub':
          'लक्षणे निवडल्यास नोंदी व्यवस्थित राहतात. VEYA यावरून निदान करत नाही.',
      'medicalContextTitle': 'वैद्यकीय संदर्भ आणि संमती',
      'medicalContextSub':
          'खालील दोन्ही माहिती ऐच्छिक आहेत. हेल्थ पासपोर्टसाठी त्या उपयुक्त ठरतात.',
      'diagnosisLabel': 'डॉक्टरांनी निश्चित केलेले पूर्वीचे निदान (ऐच्छिक)',
      'medicationsLabel': 'सध्याची औषधे / सप्लिमेंट्स (ऐच्छिक)',
      'whySensitiveTitle': 'आम्ही ही माहिती का विचारतो',
      'whySensitiveBody':
          'तुमची माहिती फक्त या डिव्हाइसवर सुरक्षित साठवली जाते जेणेकरून शैक्षणिक लेख व PDF पासपोर्ट वैयक्तिक असतील.',
      'consentToggleTitle': 'आरोग्य पसंती जतन करण्याची संमती',
      'consentToggleSub':
          'तुम्ही सेटिंग्जमध्ये कधीही संमती मागे घेऊ शकता किंवा डेटा हटवू शकता.',

      // Home
      'goodMorning': 'सुप्रभात',
      'goodAfternoon': 'नमस्कार',
      'goodEvening': 'शुभ संध्या',
      'healthOverview': 'आरोग्य आढावा',
      'focusLabel': 'मुख्य विषय',
      'nonDiagnosticTracking': 'गैर-निदान नोंद',
      'recordedOn': 'नोंदवले',
      'noTestsYet': 'अजून कोणतीही टेस्ट नोंद नाही',
      'quickActions': 'त्वरित कृती',
      'scanTest': 'टेस्ट स्कॅन करा',
      'scanTestSub': 'मार्गदर्शित कॅमेरा',
      'addReport': 'नोंद जोडा',
      'addReportSub': 'PDF किंवा फोटो',
      'logSymptoms': 'लक्षणे नोंदवा',
      'logSymptomsSub': 'दैनिक नोंद',
      'healthLibrary': 'आरोग्य ग्रंथालय',
      'healthLibrarySub': 'सोप्या हार्मोन मार्गदर्शिका',
      'haveQuestion': 'हार्मोन्सबद्दल काही प्रश्न आहे का?',
      'haveQuestionSub':
          'वेया असिस्टकडून लॅब शब्द, PCOS विरुद्ध PCOD किंवा पेरीमेनोपॉझ समजून घ्या.',
      'recentActivity': 'अलीकडील नोंदी',
      'forYou': 'तुमच्यासाठी लेख',
      'curatedFor': 'निवडलेले:',
      'notificationsTitle': 'अपडेट्स आणि स्मरणपत्रे',
      'quickSymptomLog': 'त्वरित लक्षण नोंद',
      'intensityLabel': 'तीव्रता',
      'optionalNote': 'ऐच्छिक टीप',
      'saveSymptomBtn': 'लक्षण जतन करा',

      // Testing & Scanner
      'hormoneTesting': 'हार्मोन टेस्टिंग',
      'history': 'इतिहास',
      'smartStripScanner': 'स्मार्ट स्ट्रिप स्कैनर',
      'testingHeroSub':
          'मार्कर माहिती, तयारी आणि स्कॅनर उघडण्यासाठी टेस्ट प्रकार निवडा.',
      'chooseCategory': 'टेस्ट प्रकार निवडा',
      'recentTestLogs': 'अलीकडील टेस्ट नोंदी',
      'guideAndLimits': 'मार्गदर्शक आणि मर्यादा',
      'scanStrip': 'स्ट्रिप स्कॅन करा',
      'importantLimitation': 'महत्त्वाची मर्यादा',
      'testingLimitationBody':
          'केवळ एका टेस्ट स्ट्रिपवरून PCOS किंवा पेरीमेनोपॉझचे निदान होऊ शकत नाही. स्कॅनर रीडिंग सिम्युलेटेड डेमो डेटा आहेत.',
      'selectBiomarkerStrip': 'बायोमार्कर स्ट्रिप निवडा',
      'scanningInstructions': 'स्कॅनिंग सूचना',
      'scanningInstructionsBody':
          'स्ट्रिप फिकट, सपाट पृष्ठभागावर ठेवा. C आणि T रेषा फ्रेममध्ये सरळ ठेवा.',
      'gallery': 'गॅलरी',
      'captureStrip': 'स्ट्रिप कॅप्चर करा',
      'simulateScan': 'सिम्युलेट स्कॅन',
      'retake': 'पुन्हा घ्या',
      'generateDemoResult': 'डेमो निकाल तयार करा',
      'analyzing': 'विश्लेषण सुरू...',
      'recordedResult': 'नोंदवलेला निकाल',
      'testAndMarker': 'टेस्ट आणि मार्कर',
      'resultExplanation': 'निकालाचे स्पष्टीकरण',
      'manufacturerRefNote': 'उत्पादक संदर्भ टीप',
      'limitationsUncertainty': 'मर्यादा आणि अनिश्चितता',
      'learnMore': 'अधिक जाणून घ्या',
      'viewTrends': 'कल पहा',
      'openFullHistory': 'संपूर्ण इतिहास उघडा',
      'testHistory': 'टेस्ट इतिहास',
      'searchMarkerHint': 'मार्कर किंवा टेस्टचे नाव शोधा...',
      'noMatchingTests': 'जुळणारी टेस्ट नोंद आढळली नाही',

      // Insights
      'hormoneInsights': 'हार्मोन इनसाइट्स',
      'hormoneHistory': 'हार्मोन इतिहास',
      'unitLabel': 'युनिट',
      'longitudinalEntries': 'वेळेनुसार नोंदी',
      'pcosCompanion': 'PCOS साथी',
      'symptomsAndPrep': 'लक्षणे आणि तयारी',
      'perimenopauseCompanion': 'पेरीमेनोपॉझ',
      'sleepWarmthLog': 'झोप आणि गरमी नोंद',
      'contextualInsights': 'संदर्भित निरीक्षण',
      'observationsOnlySub': 'फक्त निरीक्षणे — वैद्यकीय निदान नाही',
      'healthTimeline': 'आरोग्य टाइमलाइन',
      'healthTimelineSub': 'टेस्ट, लक्षणे, अहवाल आणि भेटी एकत्र',

      // PCOS & Perimenopause
      'pcosCompanionFull': 'PCOS आरोग्य साथी',
      'periCompanionFull': 'पेरीमेनोपॉझ साथी',
      'logCheckIn': 'नोंद जोडा',
      'logTransition': 'बदल नोंदवा',
      'beyondCycleCounting': 'फक्त पाळी मोजण्यापलीकडे',
      'keyPillars': 'समजून घेण्याचे मुख्य मुद्दे',
      'androgenBalance': 'अँड्रोजन संतुलन',
      'insulinResistance': 'इन्सुलिन रेझिस्टन्स',
      'ovulatoryHealth': 'ओव्हुलेशन आरोग्य',
      'symptomNotes': 'लक्षणे व अनियमिततेच्या नोंदी',
      'relatedTestsReports': 'संबंधित टेस्ट आणि अहवाल',
      'consultationPrep': 'डॉक्टर भेटीची तयारी',
      'navigatingTransition': 'या मोठ्या टप्प्याची समज',
      'avgLoggedSleep': 'सरासरी नोंदवलेली झोप',
      'hotFlushJournal': 'हॉट फ्लश, झोप आणि मूड नोंदवही',
      'clinicSummary': 'क्लिनिक सारांश',

      // Reports
      'medicalReports': 'वैद्यकीय अहवाल',
      'ocrPrototypeTitle': 'OCR विश्लेषक प्रोटोटाइप',
      'ocrPrototypeBody':
          'बाह्य OCR/AI API अद्याप जोडलेला नाही. अपलोड अहवालांची माहिती संपादित करता येते — VEYA बनावट वैद्यकीय मूल्ये तयार करत नाही.',
      'uploadPdf': 'PDF अपलोड करा',
      'uploadPhoto': 'फोटो अपलोड करा',
      'storedReports': 'जतन केलेले अहवाल',
      'manualEntry': 'मॅन्युअल नोंद',
      'needsReview': 'तपासणी आवश्यक',
      'fieldsLabel': 'नोंदी',
      'plainLangSummary': 'सोप्या भाषेतील सारांश',
      'extractedFields': 'काढलेल्या नोंदी (दुरुस्त करण्यासाठी टॅप करा)',

      // Library
      'searchLibraryHint': 'PCOS, FSH, अहवाल शोधा...',
      'askVeyaAssist': 'वेया असिस्टला विचारा',
      'askVeyaAssistSub': 'हार्मोन आणि लॅब शब्दांची सोपी उत्तरे',
      'sourceReviewNote': 'स्रोत आणि पुनरावलोकन टीप',
      'askFollowUp': 'वेया असिस्टला पुढचा प्रश्न विचारा',

      // My Health Hub & Passport
      'myHealth': 'माझे आरोग्य',
      'testsLabel': 'टेस्ट',
      'symptomsLabel': 'लक्षणे',
      'reportsLabel': 'अहवाल',
      'passportAndCare': 'हेल्थ पासपोर्ट आणि काळजी',
      'passportPdfTitle': 'हेल्थ पासपोर्ट आणि PDF निर्यात',
      'passportPdfSub': 'डॉक्टरांसाठी निवडक नोंदी PDF मध्ये काढा',
      'reportAnalyzerTitle': 'वैद्यकीय अहवाल विश्लेषक',
      'reportAnalyzerSub': 'PDF/फोटो अहवाल आणि मॅन्युअल पडताळणी',
      'dedicatedJourneys': 'विशेष आरोग्य प्रवास',
      'supportAndSettings': 'मदत आणि सेटिंग्ज',
      'veyaAssist': 'वेया असिस्ट',
      'veyaAssistSub': 'हार्मोन आणि अहवाल शब्द मार्गदर्शक',
      'profilePrivacyTitle': 'प्रोफाइल, गोपनीयता आणि सेटिंग्ज',
      'profilePrivacySub': 'थीम, भाषा (EN/HI/MR), संमती आणि डेटा नियंत्रण',
      'healthPassport': 'हेल्थ पासपोर्ट',
      'selectPdfSections': 'PDF मध्ये समाविष्ट करण्याचे भाग निवडा',
      'testRecordsItem': 'टेस्ट नोंदी',
      'symptomHistoryItem': 'लक्षण इतिहास',
      'uploadedReportsItem': 'अपलोड लॅब अहवाल',
      'consultationNotesItem': 'डॉक्टर भेट नोंदी',
      'pdfShareConsent':
          'मी या निवडक आरोग्य नोंदी PDF म्हणून निर्यात करण्यास स्पष्ट संमती देते.',
      'exportPdfBtn': 'हेल्थ पासपोर्ट PDF निर्यात करा',
      'generatingPdf': 'PDF तयार होत आहे...',
      'addNote': 'टीप जोडा',

      // Profile & Settings
      'profileSettings': 'प्रोफाइल आणि सेटिंग्ज',
      'preferences': 'प्राधान्ये',
      'darkMode': 'डार्क मोड',
      'darkModeSub': 'गडद प्लम आणि लॅव्हेंडर थीम',
      'language': 'भाषा',
      'chooseLanguage': 'भाषा निवडा',
      'remindersTitle': 'टेस्ट आणि नोंद स्मरणपत्रे',
      'remindersSub': 'FCM-सज्ज सूचना प्राधान्ये',
      'privacyConsent': 'गोपनीयता आणि संमती',
      'accountAndData': 'खाते आणि डेटा',
      'changePassword': 'पासवर्ड बदला',
      'aboutVeya': 'VEYA बद्दल',
      'helpSupport': 'मदत आणि समर्थन',
      'deleteAllReset': 'सर्व स्थानिक डेटा हटवा आणि रीसेट करा',
      'logout': 'लॉग आउट',
      'editProfile': 'प्रोफाइल संपादित करा',
      'saveChanges': 'बदल जतन करा',
      'primaryHealthFocus': 'मुख्य आरोग्य विषय',
    },
  };
}

class SupportedLanguage {
  const SupportedLanguage({
    required this.code,
    required this.name,
    required this.nativeName,
  });

  final String code;
  final String name;
  final String nativeName;
}
