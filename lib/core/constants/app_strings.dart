/// Localization-ready string resources for India-first accessibility.
///
/// Supports English (`en`), Hindi (`hi`), and Marathi (`mr`).
/// Additional Indian languages (e.g., Tamil, Telugu, Bengali, Kannada)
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

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'appName': 'VEYA',
      'tagline': 'Clarity for every hormonal chapter',
      'navHome': 'Home',
      'navTest': 'Test',
      'navInsights': 'Insights',
      'navLearn': 'Learn',
      'navHealth': 'My Health',
      'demoDataLabel': 'DEMO DATA',
      'demoDisclaimer':
          'Simulated reading for prototype demonstration. Not a medical measurement or diagnosis.',
      'medicalDisclaimer':
          'VEYA provides educational information and record tracking only. It does not diagnose PCOS, perimenopause, or any medical condition.',
      'scanTest': 'Scan a Test',
      'addReport': 'Add Record',
      'logSymptoms': 'Log Symptoms',
      'healthLibrary': 'Health Library',
      'welcomeSubtitle':
          'Understand your hormones with guided at-home strip scanning, longitudinal records, and clinician-ready insights.',
      'getStarted': 'Get Started',
      'login': 'Log In',
      'goodMorning': 'Good morning',
      'goodAfternoon': 'Good afternoon',
      'goodEvening': 'Good evening',
      'healthOverview': 'Health Overview',
      'quickActions': 'Quick Actions',
      'recentActivity': 'Recent Activity',
      'forYou': 'Recommended Reading',
      'viewAll': 'View all',
      'viewHistory': 'Full history',
      'pcosCompanion': 'PCOS Companion',
      'perimenopauseCompanion': 'Perimenopause Companion',
      'veyaAssist': 'Veya Assist',
      'healthPassport': 'Health Passport',
      'profileSettings': 'Profile & Settings',
      'darkMode': 'Dark mode',
      'language': 'Language',
      'askAnything': 'Ask about hormone health, tests, or lab terms...',
    },
    'hi': {
      'appName': 'VEYA',
      'tagline': 'हर हार्मोनल चरण के लिए स्पष्टता',
      'navHome': 'होम',
      'navTest': 'टेस्ट',
      'navInsights': 'इनसाइट्स',
      'navLearn': 'जानें',
      'navHealth': 'मेरा स्वास्थ्य',
      'demoDataLabel': 'डेमो डेटा',
      'demoDisclaimer':
          'प्रोटोटाइप प्रदर्शन के लिए सिम्युलेटेड रीडिंग। यह चिकित्सकीय माप या निदान नहीं है।',
      'medicalDisclaimer':
          'VEYA केवल शैक्षिक जानकारी और रिकॉर्ड ट्रैकिंग प्रदान करता है। यह PCOS, पेरीमेनोपॉज़ या किसी भी बीमारी का निदान नहीं करता।',
      'scanTest': 'टेस्ट स्कैन करें',
      'addReport': 'रिकॉर्ड जोड़ें',
      'logSymptoms': 'लक्षण दर्ज करें',
      'healthLibrary': 'स्वास्थ्य लाइब्रेरी',
      'welcomeSubtitle':
          'गाइडेड टेस्ट स्ट्रिप स्कैनिंग, स्वास्थ्य रिकॉर्ड और सरल शिक्षा के साथ अपने हार्मोन्स को समझें।',
      'getStarted': 'शुरू करें',
      'login': 'लॉग इन',
      'goodMorning': 'सुप्रभात',
      'goodAfternoon': 'नमस्कार',
      'goodEvening': 'शुभ संध्या',
      'healthOverview': 'स्वास्थ्य सारांश',
      'quickActions': 'त्वरित कार्य',
      'recentActivity': 'हाल की गतिविधि',
      'forYou': 'आपके लिए लेख',
      'viewAll': 'सभी देखें',
      'viewHistory': 'पूरा इतिहास',
      'pcosCompanion': 'PCOS साथी',
      'perimenopauseCompanion': 'पेरीमेनोपॉज़ साथी',
      'veyaAssist': 'वेया असिस्ट',
      'healthPassport': 'हेल्थ पासपोर्ट',
      'profileSettings': 'प्रोफ़ाइल और सेटिंग्स',
      'darkMode': 'डार्क मोड',
      'language': 'भाषा',
      'askAnything': 'हार्मोन स्वास्थ्य, टेस्ट या रिपोर्ट के बारे में पूछें...',
    },
    'mr': {
      'appName': 'VEYA',
      'tagline': 'प्रत्येक हार्मोनल टप्प्यासाठी स्पष्टता',
      'navHome': 'होम',
      'navTest': 'टेस्ट',
      'navInsights': 'इनसाइट्स',
      'navLearn': 'शिका',
      'navHealth': 'माझे आरोग्य',
      'demoDataLabel': 'डेमो डेटा',
      'demoDisclaimer':
          'प्रोटोटाइप प्रात्यक्षिकासाठी सिम्युलेटेड वाचन. हे वैद्यकीय मोजमाप किंवा निदान नाही.',
      'medicalDisclaimer':
          'VEYA फक्त शैक्षणिक माहिती आणि नोंदी ठेवण्यासाठी आहे. हे PCOS, पेरीमेनोपॉझ किंवा कोणत्याही आजाराचे निदान करत नाही.',
      'scanTest': 'टेस्ट स्कॅन करा',
      'addReport': 'नोंद जोडा',
      'logSymptoms': 'लक्षणे नोंदवा',
      'healthLibrary': 'आरोग्य ग्रंथालय',
      'welcomeSubtitle':
          'मार्गदर्शित टेस्ट स्ट्रिप स्कॅनिंग, आरोग्य नोंदी आणि सोप्या माहितीसह तुमचे हार्मोन्स समजून घ्या.',
      'getStarted': 'सुरू करा',
      'login': 'लॉग इन',
      'goodMorning': 'सुप्रभात',
      'goodAfternoon': 'नमस्कार',
      'goodEvening': 'शुभ संध्या',
      'healthOverview': 'आरोग्य आढावा',
      'quickActions': 'त्वरित कृती',
      'recentActivity': 'अलीकडील नोंदी',
      'forYou': 'तुमच्यासाठी लेख',
      'viewAll': 'सर्व पहा',
      'viewHistory': 'संपूर्ण इतिहास',
      'pcosCompanion': 'PCOS साथी',
      'perimenopauseCompanion': 'पेरीमेनोपॉझ साथी',
      'veyaAssist': 'वेया असिस्ट',
      'healthPassport': 'हेल्थ पासपोर्ट',
      'profileSettings': 'प्रोफाइल आणि सेटिंग्ज',
      'darkMode': 'डार्क मोड',
      'language': 'भाषा',
      'askAnything': 'हार्मोन आरोग्य, टेस्ट किंवा अहवालाविषयी विचारा...',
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
