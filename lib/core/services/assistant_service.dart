import '../../data/models/health_records.dart';

/// Modular AI educational assistant service abstraction.
/// Designed so a medically reviewed RAG backend or LLM API can replace
/// [LocalEducationalAssistantService] seamlessly.
abstract class AssistantService {
  Future<AssistantMessage> ask({
    required String question,
    required String languageCode,
  });

  AssistantMessage buildWelcomeMessage(String languageCode);
  List<String> suggestedQuestions(String languageCode);
  AssistantUiStrings uiStrings(String languageCode);
}

class AssistantUiStrings {
  const AssistantUiStrings({
    required this.title,
    required this.bannerText,
    required this.suggestedHeader,
    required this.disclaimer,
    required this.clearTooltip,
    required this.languageTooltip,
    required this.inputHint,
  });

  final String title;
  final String bannerText;
  final String suggestedHeader;
  final String disclaimer;
  final String clearTooltip;
  final String languageTooltip;
  final String inputHint;
}

class LocalEducationalAssistantService implements AssistantService {
  @override
  AssistantUiStrings uiStrings(String languageCode) {
    switch (languageCode) {
      case 'hi':
        return const AssistantUiStrings(
          title: 'वेया असिस्ट',
          bannerText:
              'वेया असिस्ट हार्मोन और उनके स्तर के बारे में पाठ्यपुस्तक (टेक्स्टबुक) आधारित शैक्षिक जानकारी देता है। यह व्यक्तिगत निदान या दवा का सुझाव नहीं है।',
          suggestedHeader: 'सुझाए गए प्रश्न',
          disclaimer:
              'पाठ्यपुस्तक आधारित शैक्षिक जानकारी — निदान या प्रिस्क्रिप्शन नहीं। सटीक मूल्यांकन के लिए अपनी लैब रिपोर्ट डॉक्टर को दिखाएँ।',
          clearTooltip: 'चैट साफ़ करें',
          languageTooltip: 'भाषा बदलें',
          inputHint: 'हार्मोन, उसके स्तर (जैसे FSH, LH, TSH) या PCOS के बारे में पूछें...',
        );
      case 'mr':
        return const AssistantUiStrings(
          title: 'वेया असिस्ट',
          bannerText:
              'वेया असिस्ट हार्मोन आणि त्यांच्या पातळीबद्दल पाठ्यपुस्तकावर आधारित शैक्षणिक माहिती देते. हे वैयक्तिक निदान किंवा औषधोपचार नाही.',
          suggestedHeader: 'सुचवलेले प्रश्न',
          disclaimer:
              'पाठ्यपुस्तकावर आधारित शैक्षणिक माहिती — निदान किंवा प्रिस्क्रिप्शन नाही. वैयक्तिक सल्ल्यासाठी डॉक्टरांशी संपर्क साधा.',
          clearTooltip: 'चॅट साफ करा',
          languageTooltip: 'भाषा बदला',
          inputHint: 'हार्मोन, पातळी (उदा. FSH, LH, TSH) किंवा PCOS बद्दल विचारा...',
        );
      default:
        return const AssistantUiStrings(
          title: 'Veya Assist',
          bannerText:
              'Veya Assist shares textbook-based educational explanations of hormones, what higher or lower levels generally signify, and lab terms — never a personal diagnosis or prescription.',
          suggestedHeader: 'Suggested questions',
          disclaimer:
              'Textbook educational overview only — not a personal diagnosis. Always review your printed lab range with a qualified clinician.',
          clearTooltip: 'Clear chat',
          languageTooltip: 'Switch language',
          inputHint: 'Ask about any hormone or level (e.g., high FSH, LH, TSH)...',
        );
    }
  }

  @override
  List<String> suggestedQuestions(String languageCode) {
    switch (languageCode) {
      case 'hi':
        return const [
          'FSH का स्तर बढ़ने या घटने का क्या अर्थ होता है?',
          'LH हार्मोन क्या करता है और बढ़ा हुआ LH क्या दर्शाता है?',
          'PCOS और PCOD में क्या अंतर है?',
          'पेरिमेनोपॉज़ क्या है और इसमें एस्ट्रोजन कैसे बदलता है?',
          'उच्च TSH या कम फेरिटिन का सामान्य अर्थ क्या है?',
          'गायनेकोलॉजिस्ट से क्या चर्चा करनी चाहिए?',
        ];
      case 'mr':
        return const [
          'FSH ची पातळी वाढण्याचा किंवा कमी होण्याचा काय अर्थ होतो?',
          'LH हार्मोन काय करतो आणि वाढलेला LH काय दर्शवतो?',
          'PCOS आणि PCOD मध्ये काय फरक आहे?',
          'पेरिमेनोपॉझ म्हणजे काय आणि त्यात इस्ट्रोजेन कसे बदलते?',
          'जास्त TSH किंवा कमी फेरिटिनचा सामान्य अर्थ काय आहे?',
          'स्त्रीरोगतज्ज्ञांशी काय चर्चा करावी?',
        ];
      default:
        return const [
          'What do high or low FSH levels signify?',
          'What does an elevated or low LH level mean?',
          'What is the difference between PCOS and PCOD?',
          'What does high TSH or low ferritin generally signify?',
          'What do testosterone, AMH, and prolactin indicate?',
          'What should I discuss with my gynecologist?',
        ];
    }
  }

  @override
  AssistantMessage buildWelcomeMessage(String languageCode) {
    final ui = uiStrings(languageCode);
    final suggestions = suggestedQuestions(languageCode).take(4).toList();
    switch (languageCode) {
      case 'hi':
        return AssistantMessage(
          id: 'welcome-hi',
          text:
              'नमस्ते, मैं वेया असिस्ट हूँ — आपकी हार्मोन स्वास्थ्य मार्गदर्शिका।\n\n'
              'आप मुझसे किसी भी हार्मोन (LH, FSH, PdG, एस्ट्रोजन, TSH, प्रोलैक्टिन, AMH, इंसुलिन, टेस्टोस्टेरोन, फेरिटिन) की भूमिका, उसके बढ़े या घटे स्तर का सामान्य पाठ्यपुस्तक अर्थ, PCOS बनाम PCOD, या पेरिमेनोपॉज़ के बारे में पूछ सकती हैं।',
          isUser: false,
          timestamp: DateTime.now(),
          followUpSuggestions: suggestions,
          disclaimer: ui.disclaimer,
        );
      case 'mr':
        return AssistantMessage(
          id: 'welcome-mr',
          text:
              'नमस्कार, मी वेया असिस्ट आहे — तुमची हार्मोन आरोग्य मार्गदर्शिका।\n\n'
              'तुम्ही मला कोणत्याही हार्मोनची भूमिका (LH, FSH, PdG, इस्ट्रोजेन, TSH, प्रोलॅक्टिन, AMH, इन्सुलिन, टेस्टोस्टेरॉन, फेरिटिन), त्याची वाढलेली किंवा कमी पातळी सामान्यतः काय दर्शवते, PCOS विरुद्ध PCOD, किंवा पेरीमेनोपॉझबद्दल विचारू शकता.',
          isUser: false,
          timestamp: DateTime.now(),
          followUpSuggestions: suggestions,
          disclaimer: ui.disclaimer,
        );
      default:
        return AssistantMessage(
          id: 'welcome-en',
          text:
              'Hello, I\'m Veya Assist — your calm hormonal health guide.\n\n'
              'Ask me about any hormone (LH, FSH, PdG, Estrogen/E3G, TSH, Prolactin, AMH, Testosterone, Insulin, Ferritin, Vitamin D), what textbook endocrinology says higher or lower levels generally signify, PCOS vs PCOD, or how to prepare for a doctor visit.',
          isUser: false,
          timestamp: DateTime.now(),
          followUpSuggestions: suggestions,
          disclaimer: ui.disclaimer,
        );
    }
  }

  @override
  Future<AssistantMessage> ask({
    required String question,
    required String languageCode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 380));
    final q = question.toLowerCase();
    final ui = uiStrings(languageCode);
    final numericMention = _extractNumber(q);
    final levelCue = _detectLevelCue(q);
    final reply = _resolveResponse(
      q: q,
      lang: languageCode,
      numericMention: numericMention,
      levelCue: levelCue,
    );

    return AssistantMessage(
      id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
      text: reply.body,
      isUser: false,
      timestamp: DateTime.now(),
      followUpSuggestions: reply.followUps,
      disclaimer: ui.disclaimer,
    );
  }

  String? _extractNumber(String q) {
    final match = RegExp(r'\b(\d+(?:\.\d+)?)\b').firstMatch(q);
    return match?.group(1);
  }

  /// Detects directional intent across English, Hindi, and Marathi.
  String _detectLevelCue(String q) {
    if (q.contains('high') ||
        q.contains('elevat') ||
        q.contains('surge') ||
        q.contains('spike') ||
        q.contains('उच्च') ||
        q.contains('बढ़') ||
        q.contains('ज़्यादा') ||
        q.contains('ज्यादा') ||
        q.contains('जास्त') ||
        q.contains('वाढ')) {
      return 'high';
    }
    if (q.contains('low') ||
        q.contains('drop') ||
        q.contains('decreas') ||
        q.contains('कम') ||
        q.contains('घट') ||
        q.contains('कमी')) {
      return 'low';
    }
    return 'general';
  }

  String _numericNote(String lang, String? numStr) {
    if (numStr == null) return '';
    switch (lang) {
      case 'hi':
        return '\n\n(आपने "$numStr" मान का उल्लेख किया है — अलग-अलग लैब और टेस्ट किट की यूनिट व रेफ़रेंस रेंज भिन्न हो सकती हैं, इसलिए इस अंक की सटीक तुलना अपनी प्रिंटेड रिपोर्ट में दी गई रेंज और चक्र के दिन के साथ डॉक्टर से ही करें।)';
      case 'mr':
        return '\n\n(तुम्ही "$numStr" या अंकाचा उल्लेख केला आहे — वेगवेगळ्या लॅब व किटची युनिट आणि रेफरन्स रेंज बदलू शकते, त्यामुळे अचूक अर्थ तुमच्या अहवालातील रेंज आणि चक्राच्या दिवसासह डॉक्टरांकडूनच तपासून घ्या.)';
      default:
        return '\n\n(You mentioned "$numStr" — because exact reference intervals vary across pathology labs, urine strip kits, units, and cycle day, compare that number strictly against your own printed report range with a clinician.)';
    }
  }

  _AssistantReply _resolveResponse({
    required String q,
    required String lang,
    required String? numericMention,
    required String levelCue,
  }) {
    final suffix = _numericNote(lang, numericMention);

    // 1. FSH
    if (q.contains('fsh') || q.contains('एफएसएच') || q.contains('फॉलिकल')) {
      return _fshReply(lang, levelCue, suffix);
    }

    // 2. LH
    if (RegExp(r'\blh\b').hasMatch(q) ||
        q.contains('luteinizing') ||
        q.contains('एलएच') ||
        q.contains('ल्यूटिनाइजिंग')) {
      return _lhReply(lang, levelCue, suffix);
    }

    // 3. PdG / Progesterone
    if (q.contains('pdg') ||
        q.contains('progesteron') ||
        q.contains('प्रोजेस्टेरोन') ||
        q.contains('प्रोजेस्टेरॉन') ||
        q.contains('पीडीजी')) {
      return _pdgReply(lang, suffix);
    }

    // 4. Estrogen / Estradiol / E3G
    if (q.contains('estrogen') ||
        q.contains('estradiol') ||
        q.contains('e3g') ||
        q.contains('एस्ट्रोजन') ||
        q.contains('इस्ट्रोजेन')) {
      return _estrogenReply(lang, suffix);
    }

    // 5. TSH / Thyroid
    if (q.contains('tsh') ||
        q.contains('thyroid') ||
        q.contains('टीएसएच') ||
        q.contains('थायरॉइड') ||
        q.contains('थायरॉईड')) {
      return _thyroidReply(lang, suffix);
    }

    // 6. Testosterone / Androgens / DHEA / SHBG
    if (q.contains('testosteron') ||
        q.contains('androgen') ||
        q.contains('dhea') ||
        q.contains('shbg') ||
        q.contains('टेस्टोस्टेरोन') ||
        q.contains('टेस्टोस्टेरॉन') ||
        q.contains('एंड्रोजन')) {
      return _androgenReply(lang, suffix);
    }

    // 7. AMH
    if (q.contains('amh') || q.contains('एएमएच')) {
      return _amhReply(lang, suffix);
    }

    // 8. Prolactin
    if (q.contains('prolactin') ||
        q.contains('प्रोलैक्टिन') ||
        q.contains('प्रोलॅक्टिन')) {
      return _prolactinReply(lang, suffix);
    }

    // 9. Insulin / HbA1c / Glucose / Sugar
    if (q.contains('insulin') ||
        q.contains('hba1c') ||
        q.contains('glucose') ||
        q.contains('homa') ||
        q.contains('इंसुलिन') ||
        q.contains('इन्सुलिन') ||
        q.contains('शुगर')) {
      return _metabolicReply(lang, suffix);
    }

    // 10. Ferritin / Iron / Vitamin D / B12
    if (q.contains('ferritin') ||
        q.contains('iron') ||
        q.contains('vitamin d') ||
        q.contains('b12') ||
        q.contains('फेरिटिन') ||
        q.contains('आयरन') ||
        q.contains('विटामिन') ||
        q.contains('जीवनसत्व')) {
      return _nutritionReply(lang, suffix);
    }

    // 11. PCOS vs PCOD
    if (q.contains('pcos') ||
        q.contains('pcod') ||
        q.contains('पीसीओएस') ||
        q.contains('पीसीओडी')) {
      return _pcosReply(lang);
    }

    // 12. Perimenopause / Menopause / Hot flush
    if (q.contains('perimenopaus') ||
        q.contains('menopaus') ||
        q.contains('hot flush') ||
        q.contains('night sweat') ||
        q.contains('पेरिमेनोपॉ') ||
        q.contains('मेनोपॉ') ||
        q.contains('रजोनिवृत्ति')) {
      return _perimenopauseReply(lang);
    }

    // 13. Fluctuation / Why levels change
    if (q.contains('fluctuat') ||
        q.contains('vary') ||
        q.contains('बदल') ||
        q.contains('उतार')) {
      return _fluctuationReply(lang);
    }

    // 14. Gynecologist / Doctor / Consultation
    if (q.contains('gynecolog') ||
        q.contains('doctor') ||
        q.contains('consult') ||
        q.contains('discuss') ||
        q.contains('डॉक्टर') ||
        q.contains('गायनेक') ||
        q.contains('स्त्रीरोग')) {
      return _doctorReply(lang);
    }

    // 15. General "what does a level signify / lab report"
    if (q.contains('level') ||
        q.contains('report') ||
        q.contains('range') ||
        q.contains('terminology') ||
        q.contains('स्तर') ||
        q.contains('पातळी') ||
        q.contains('रिपोर्ट') ||
        q.contains('अहवाल')) {
      return _labOverviewReply(lang, suffix);
    }

    // Friendly textbook menu fallback in active language
    return _defaultReply(lang);
  }

  _AssistantReply _fshReply(String lang, String cue, String suffix) {
    final f = suggestedQuestions(lang);
    if (lang == 'hi') {
      return _AssistantReply(
        body:
            'FSH (फॉलिकल-स्टिमुलेटिंग हार्मोन) — पाठ्यपुस्तक जानकारी:\n\n'
            '• मुख्य भूमिका: यह मस्तिष्क की पिट्यूटरी ग्रंथि से निकलकर अंडाशय (ओवरी) को फॉलिकल्स विकसित करने का संकेत देता है।\n'
            '• बढ़ा हुआ (High) FSH सामान्यतः क्या दर्शाता है: जब अंडाशय पहले की तुलना में धीमे प्रतिक्रिया देते हैं (जैसे पेरिमेनोपॉज़, मेनोपॉज़, या ओवेरियन रिज़र्व कम होने पर), तो मस्तिष्क अधिक FSH भेजता है। पेरिमेनोपॉज़ में यह सप्ताह-दर-सप्ताह बहुत उतार-चढ़ाव कर सकता है।\n'
            '• कम (Low) FSH सामान्यतः क्या दर्शाता है: पाठ्यपुस्तक के अनुसार कम FSH हार्मोनल गर्भनिरोधक दवाओं, अत्यधिक तनाव/कम वज़न, उच्च प्रोलैक्टिन, या हाइपोथैलेमिक-पिट्यूटरी संकेत कम होने से जुड़ सकता है।\n'
            '• महत्वपूर्ण बात: अकेला एक FSH मान पेरिमेनोपॉज़ या बांझपन की पुष्टि नहीं करता।$suffix',
        followUps: [f[1], f[3], f[5]],
      );
    }
    if (lang == 'mr') {
      return _AssistantReply(
        body:
            'FSH (फॉलिकल-स्टिम्युलेटिंग हार्मोन) — पाठ्यपुस्तक माहिती:\n\n'
            '• मुख्य भूमिका: मेंदूतील पिट्यूटरी ग्रंथीमधून स्रवणारा हा हार्मोन अंडाशयाला फॉलिकल्स वाढण्याचे संकेत देतो.\n'
            '• वाढलेला (High) FSH सामान्यतः काय दर्शवतो: जेव्हा अंडाशयाचा प्रतिसाद कमी होतो (उदा. पेरीमेनोपॉझ, मेनोपॉझ किंवा कमी ओव्हेरियन रिझर्व्ह), तेव्हा शरीर अधिक FSH तयार करते. पेरीमेनोपॉझमध्ये याची पातळी आठवड्यागणिक बदलू शकते.\n'
            '• कमी (Low) FSH सामान्यतः काय दर्शवतो: हार्मोनल औषधे/गर्भनिरोधक, जास्त ताण, कमी वजन, वाढलेला प्रोलॅक्टिन किंवा पिट्यूटरी ग्रंथीचे संकेत कमी असण्याशी हे जोडले जाऊ शकते.\n'
            '• लक्षात ठेवा: केवळ एका FSH वाचनावरून पेरीमेनोपॉझ किंवा आजाराचे निदान होत नाही.$suffix',
        followUps: [f[1], f[3], f[5]],
      );
    }
    final focus = cue == 'high'
        ? '\n(Focus on elevated FSH: textbooks highlight rising FSH as a classic compensatory signal when the ovaries respond less strongly — most commonly across perimenopause/menopause, though transient spikes occur.)'
        : cue == 'low'
            ? '\n(Focus on lower FSH: textbooks note suppressed FSH can reflect hormonal contraception, negative energy balance/high stress, elevated prolactin, or altered pituitary signaling.)'
            : '';
    return _AssistantReply(
      body:
          'FSH (Follicle-Stimulating Hormone) — Textbook Overview:$focus\n\n'
          '• Role: Released by the pituitary gland to signal the ovaries to grow egg-containing follicles each cycle.\n'
          '• What elevated (high) FSH generally signifies: Reduced ovarian feedback causes the brain to push harder with more FSH — commonly seen in perimenopause, menopause, or diminished ovarian reserve. Day-to-day swings are very common during the transition.\n'
          '• What lower (low) FSH generally signifies: Often associated with hormonal contraceptives, chronic stress or under-eating, high prolactin, pregnancy, or hypothalamic/pituitary suppression.\n'
          '• Context note: Cycle day matters greatly (clinicians typically check blood FSH early in the cycle) and one reading alone never confirms perimenopause.$suffix',
      followUps: [f[1], f[3], f[5]],
    );
  }

  _AssistantReply _lhReply(String lang, String cue, String suffix) {
    final f = suggestedQuestions(lang);
    if (lang == 'hi') {
      return _AssistantReply(
        body:
            'LH (ल्यूटिनाइजिंग हार्मोन) — पाठ्यपुस्तक जानकारी:\n\n'
            '• मुख्य भूमिका: चक्र के मध्य में LH में तेज़ उछाल (surge) ओव्यूलेशन को ट्रिगर करता है।\n'
            '• बढ़ा हुआ (High) LH सामान्यतः क्या दर्शाता है: (1) चक्र के मध्य में अस्थायी उछाल ओव्यूलेशन से ठीक पहले सामान्य है। (2) बिना उछाल के बार-बार बढ़ा रहना कुछ PCOS स्थितियों (कभी-कभी बढ़े LH:FSH अनुपात के साथ) या पेरिमेनोपॉज़/मेनोपॉज़ में देखा जाता है।\n'
            '• कम (Low) LH सामान्यतः क्या दर्शाता है: हार्मोनल दवाएँ, तनाव, कम शरीर भार या पिट्यूटरी/हाइपोथैलेमिक संकेत कम होने की ओर इशारा कर सकता है।\n'
            '• ध्यान दें: यूरिन स्ट्रिप पर पानी की मात्रा और समय से रीडिंग प्रभावित हो सकती है।$suffix',
        followUps: [f[0], f[2], f[5]],
      );
    }
    if (lang == 'mr') {
      return _AssistantReply(
        body:
            'LH (ल्यूटिनायझिंग हार्मोन) — पाठ्यपुस्तक माहिती:\n\n'
            '• मुख्य भूमिका: मासिक चक्राच्या मध्यभागी LH ची अचानक वाढ (surge) ओव्हुलेशन सुरू करते.\n'
            '• वाढलेला (High) LH सामान्यतः काय दर्शवतो: (1) चक्राच्या मध्यातील तात्पुरती वाढ ओव्हुलेशनपूर्वी नैसर्गिक असते. (2) काही PCOS प्रकरणांमध्ये (कधीकधी वाढलेल्या LH:FSH गुणोत्तरासह) किंवा पेरीमेनोपॉझमध्ये LH ची पातळी वारंवार जास्त आढळू शकते.\n'
            '• कमी (Low) LH सामान्यतः काय दर्शवतो: हार्मोनल गर्भनिरोधक, तीव्र ताण किंवा पिट्यूटरी ग्रंथीच्या कमी संकेतांशी हे संबंधित असू शकते.\n'
            '• नोंद: केवळ एका LH वाचनावरून PCOS चे निदान होत नाही.$suffix',
        followUps: [f[0], f[2], f[5]],
      );
    }
    return _AssistantReply(
      body:
          'LH (Luteinizing Hormone) — Textbook Overview:\n\n'
          '• Role: Works alongside FSH and triggers ovulation via a brief mid-cycle surge.\n'
          '• What elevated (high) LH generally signifies:\n'
          '  1. A short pre-ovulatory peak mid-cycle (expected physiological pattern).\n'
          '  2. Persistently elevated baseline LH (sometimes with an altered LH:FSH ratio) is frequently described in PCOS textbooks — though many people with PCOS have completely typical LH levels.\n'
          '  3. Rises steadily during perimenopause and menopause.\n'
          '• What lower (low) LH generally signifies: Commonly seen with hormonal contraception, pregnancy, high stress / low energy availability, or pituitary suppression.\n'
          '• Key caveat: Urine LH levels shift with hydration and timing; a single elevated strip never confirms PCOS.$suffix',
      followUps: [f[0], f[2], f[5]],
    );
  }

  _AssistantReply _pdgReply(String lang, String suffix) {
    final f = suggestedQuestions(lang);
    if (lang == 'hi') {
      return _AssistantReply(
        body:
            'PdG / प्रोजेस्टेरोन — पाठ्यपुस्तक जानकारी:\n\n'
            '• PdG (प्रेग्नेनडायोल ग्लूक्यूरोनाइड) यूरिन में मिलने वाला प्रोजेस्टेरोन का मेटाबोलाइट है।\n'
            '• बढ़ा स्तर (Elevated): सामान्यतः ओव्यूलेशन के बाद कॉर्पस ल्यूटियम के सक्रिय होने का संकेत देता है।\n'
            '• कम स्तर (Low): चक्र के शुरुआती (फॉलिक्युलर) हिस्से में स्वाभाविक है; यदि चक्र के दूसरे हिस्से में भी लगातार कम रहे, तो इसे एनओव्यूलेशन (ओव्यूलेशन न होना) या छोटे ल्यूटियल फ़ेज़ की संभावना के संदर्भ में देखा जाता है।$suffix',
        followUps: [f[1], f[2], f[5]],
      );
    }
    if (lang == 'mr') {
      return _AssistantReply(
        body:
            'PdG / प्रोजेस्टेरॉन — पाठ्यपुस्तक माहिती:\n\n'
            '• PdG हे लघवीमध्ये आढळणारे प्रोजेस्टेरॉनचे रूपांतरित रूप आहे.\n'
            '• वाढलेली पातळी: साधारणपणे ओव्हुलेशननंतर कॉर्पस ल्यूटियम सक्रिय झाल्याचे दर्शवते.\n'
            '• कमी पातळी: चक्राच्या सुरुवातीच्या टप्प्यात नैसर्गिक असते; मात्र दुसऱ्या टप्प्यात सतत कमी राहिल्यास ओव्हुलेशन न होण्याची शक्यता डॉक्टर तपासतात.$suffix',
        followUps: [f[1], f[2], f[5]],
      );
    }
    return _AssistantReply(
      body:
          'PdG (Pregnanediol Glucuronide) & Progesterone — Textbook Overview:\n\n'
          '• Role: Progesterone rises after ovulation to stabilize the uterine lining; PdG is its primary urinary metabolite.\n'
          '• Rising / elevated PdG: Generally signifies post-ovulatory activity (corpus luteum producing progesterone).\n'
          '• Low PdG: Expected before ovulation (follicular phase). If persistently low across the luteal window over multiple days, textbooks note clinicians may evaluate for anovulation or luteal-phase insufficiency.$suffix',
      followUps: [f[1], f[2], f[5]],
    );
  }

  _AssistantReply _estrogenReply(String lang, String suffix) {
    final f = suggestedQuestions(lang);
    if (lang == 'hi') {
      return _AssistantReply(
        body:
            'एस्ट्रोजन / E3G — पाठ्यपुस्तक जानकारी:\n\n'
            '• मुख्य भूमिका: यह प्रजनन स्वास्थ्य, हड्डियों की मज़बूती, नींद, मूड और त्वचा में भूमिका निभाता है।\n'
            '• उतार-चढ़ाव और उच्च स्तर: पेरिमेनोपॉज़ में एस्ट्रोजन सीधे घटने के बजाय अचानक बढ़ता और गिरता है, जिससे हॉट फ़्लश, रात में पसीना या भारी ब्लीडिंग हो सकती है।\n'
            '• कम स्तर (Low): मेनोपॉज़ के बाद, प्रसवोत्तर, अत्यधिक व्यायाम या कुछ दवाओं के कारण सामान्य रूप से कम पाया जाता है।$suffix',
        followUps: [f[0], f[3], f[5]],
      );
    }
    if (lang == 'mr') {
      return _AssistantReply(
        body:
            'इस्ट्रोजेन / E3G — पाठ्यपुस्तक माहिती:\n\n'
            '• मुख्य भूमिका: पुनरुत्पादक आरोग्य, हाडांचे आरोग्य, झोप आणि मनःस्थिती यांमध्ये इस्ट्रोजेन महत्त्वाची भूमिका बजावते.\n'
            '• चढ-उतार व जास्त पातळी: पेरीमेनोपॉझमध्ये इस्ट्रोजेन अचानक वाढते व कमी होते, त्यामुळे गरम वाटणे, रात्री घाम येणे किंवा अनियमित रक्तस्त्राव जाणवू शकतो.\n'
            '• कमी पातळी: मेनोपॉझनंतर किंवा काही औषधे, जास्त ताण व कमी वजनामुळे पातळी कमी असू शकते.$suffix',
        followUps: [f[0], f[3], f[5]],
      );
    }
    return _AssistantReply(
      body:
          'Estrogen (Estradiol / Urinary E3G) — Textbook Overview:\n\n'
          '• Role: Supports follicular development, uterine lining growth, bone density, thermoregulation, sleep, and mood.\n'
          '• Higher / erratic swings: In perimenopause, estrogen often swings unpredictably (high peaks followed by sudden drops), driving symptoms like hot flushes, breast tenderness, sleep disruption, and heavier cycles.\n'
          '• Lower levels: Expected early in the cycle, postpartum/breastfeeding, post-menopause, or with suppressed ovarian signaling (e.g., high stress or certain medications).$suffix',
      followUps: [f[0], f[3], f[5]],
    );
  }

  _AssistantReply _thyroidReply(String lang, String suffix) {
    final f = suggestedQuestions(lang);
    if (lang == 'hi') {
      return _AssistantReply(
        body:
            'TSH (थायरॉइड-स्टिमुलेटिंग हार्मोन) — पाठ्यपुस्तक जानकारी:\n\n'
            '• बढ़ा हुआ (High) TSH: सामान्यतः अंडरएक्टिव थायरॉइड (हाइपोथायरायडिज्म) की प्रवृत्ति दर्शाता है — इसके कारण थकान, अनियमित पीरियड्स, बाल झड़ना या वज़न बढ़ना हो सकता है।\n'
            '• कम (Low) TSH: सामान्यतः ओवरएक्टिव थायरॉइड (हाइपरथायरायडिज्म) या अधिक थायरॉइड दवा की ओर संकेत कर सकता है — घबराहट, धड़कन बढ़ना या हल्के पीरियड्स हो सकते हैं।\n'
            '• डॉक्टर अक्सर TSH के साथ Free T4 / T3 देखकर ही पूरा मूल्यांकन करते हैं।$suffix',
        followUps: [f[2], f[4], f[5]],
      );
    }
    if (lang == 'mr') {
      return _AssistantReply(
        body:
            'TSH (थायरॉईड-स्टिम्युलेटिंग हार्मोन) — पाठ्यपुस्तक माहिती:\n\n'
            '• वाढलेला (High) TSH: साधारणपणे हायपोथायरॉईडीझम (थायरॉईड कमी काम करणे) दर्शवतो — थकवा, अनियमित पाळी, केस गळणे किंवा वजन वाढणे दिसू शकते.\n'
            '• कमी (Low) TSH: साधारणपणे हायपरथायरॉईडीझम (जास्त सक्रिय थायरॉईड) किंवा औषधाच्या जास्त डोसशी जोडलेले असते.\n'
            '• अचूक निदानासाठी डॉक्टर TSH सोबत Free T4 / T3 देखील तपासतात.$suffix',
        followUps: [f[2], f[4], f[5]],
      );
    }
    return _AssistantReply(
      body:
          'TSH (Thyroid-Stimulating Hormone) — Textbook Overview:\n\n'
          '• Role: Released by the pituitary gland to regulate thyroid hormone (T3/T4) output — important because thyroid balance directly influences ovulation, cycles, energy, and mood.\n'
          '• Elevated (high) TSH: Generally signals an underactive thyroid pattern (hypothyroidism), because the pituitary sends more TSH when thyroid hormones run low.\n'
          '• Low TSH: Generally signals an overactive thyroid pattern (hyperthyroidism) or excess thyroid hormone replacement.\n'
          '• Note: Clinicians review TSH alongside Free T4/T3 and symptoms before deciding any treatment.$suffix',
      followUps: [f[2], f[4], f[5]],
    );
  }

  _AssistantReply _androgenReply(String lang, String suffix) {
    final f = suggestedQuestions(lang);
    if (lang == 'hi') {
      return _AssistantReply(
        body:
            'टेस्टोस्टेरोन और एंड्रोजन्स (DHEA-S / SHBG) — पाठ्यपुस्तक जानकारी:\n\n'
            '• महिलाओं में थोड़ी मात्रा में एंड्रोजन्स हड्डियों, ऊर्जा और मांसपेशियों के लिए सामान्य और ज़रूरी होते हैं।\n'
            '• बढ़ा स्तर (High): मुहाँसे, चेहरे/शरीर पर अधिक बाल, या अनियमित ओव्यूलेशन के संदर्भ में देखा जाता है — PCOS मूल्यांकन में डॉक्टर इसे देखते हैं (अन्य कारणों को अलग करके)।\n'
            '• कम SHBG: अक्सर इंसुलिन प्रतिरोध से जुड़ा होता है, जिससे "फ्री" टेस्टोस्टेरोन अधिक सक्रिय हो सकता है।$suffix',
        followUps: [f[2], f[4], f[5]],
      );
    }
    if (lang == 'mr') {
      return _AssistantReply(
        body:
            'टेस्टोस्टेरॉन आणि अँड्रोजेन्स (DHEA-S / SHBG) — पाठ्यपुस्तक माहिती:\n\n'
            '• स्त्रियांमध्ये थोड्या प्रमाणात अँड्रोजेन्स हाडे, ऊर्जा आणि स्नायूंसाठी नैसर्गिक व आवश्यक असतात.\n'
            '• वाढलेली पातळी: मुरुम, चेहऱ्यावर किंवा शरीरावर जास्त केस किंवा अनियमित ओव्हुलेशन यांसोबत PCOS च्या तपासणीत डॉक्टर याचा विचार करतात.\n'
            '• कमी SHBG: अनेकदा इन्सुलिन रेझिस्टन्सशी जोडलेले असते, ज्यामुळे सक्रिय (फ्री) टेस्टोस्टेरॉन वाढू शकते.$suffix',
        followUps: [f[2], f[4], f[5]],
      );
    }
    return _AssistantReply(
      body:
          'Testosterone, DHEA-S & SHBG — Textbook Overview:\n\n'
          '• Role: Women naturally produce small amounts of androgens supporting muscle, bone density, energy, and mood.\n'
          '• Elevated androgens: Clinically associated with hyperandrogenic signs such as persistent jawline acne, excess facial/body hair, scalp thinning, or irregular ovulation — a key part of PCOS assessment after ruling out adrenal/thyroid causes.\n'
          '• Low SHBG (Sex Hormone-Binding Globulin): Because SHBG binds testosterone, low SHBG (often linked with insulin resistance) leaves more "free" active testosterone available.$suffix',
      followUps: [f[2], f[4], f[5]],
    );
  }

  _AssistantReply _amhReply(String lang, String suffix) {
    final f = suggestedQuestions(lang);
    if (lang == 'hi') {
      return _AssistantReply(
        body:
            'AMH (एंटी-मुलेरियन हार्मोन) — पाठ्यपुस्तक जानकारी:\n\n'
            '• भूमिका: यह अंडाशय में मौजूद छोटे फॉलिकल्स की संख्या (ओवेरियन रिज़र्व) का अंदाज़ा देता है।\n'
            '• उच्च AMH: अधिक संख्या में छोटे फॉलिकल्स (अक्सर PCOS पैटर्न में देखा जाने वाला) दर्शा सकता है, लेकिन अकेले निदान नहीं है।\n'
            '• कम AMH: उम्र बढ़ने के साथ स्वाभाविक रूप से घटता है। यह केवल संख्या दर्शाता है, अंडे की गुणवत्ता या गर्भधारण की गारंटी नहीं।$suffix',
        followUps: [f[0], f[2], f[5]],
      );
    }
    if (lang == 'mr') {
      return _AssistantReply(
        body:
            'AMH (अँटी-मुलेरियन हार्मोन) — पाठ्यपुस्तक माहिती:\n\n'
            '• भूमिका: हा हार्मोन अंडाशयातील लहान फॉलिकल्सच्या संख्येचा (ओव्हेरियन रिझर्व्ह) अंदाज देतो.\n'
            '• जास्त AMH: अनेक लहान फॉलिकल्स (कधीकधी PCOS मध्ये दिसणारे) दर्शवू शकते, पण केवळ त्यावरून निदान होत नाही.\n'
            '• कमी AMH: वयानुसार नैसर्गिकरीत्या कमी होते. हे फक्त संख्येचे सूचक आहे, बीजाच्या गुणवत्तेचे किंवा गर्भधारणेचे अंतिम मोजमाप नाही.$suffix',
        followUps: [f[0], f[2], f[5]],
      );
    }
    return _AssistantReply(
      body:
          'AMH (Anti-Müllerian Hormone) — Textbook Overview:\n\n'
          '• Role: Produced by small developing follicles; used in textbooks as a marker of estimated ovarian follicle pool (quantity, not egg quality).\n'
          '• Higher AMH: Often seen when many small antral follicles are present — common in PCOS, though AMH alone is not a standalone diagnostic criterion.\n'
          '• Lower AMH: Naturally declines with age and approaching menopause, and does not automatically prevent natural conception.$suffix',
      followUps: [f[0], f[2], f[5]],
    );
  }

  _AssistantReply _prolactinReply(String lang, String suffix) {
    final f = suggestedQuestions(lang);
    if (lang == 'hi') {
      return _AssistantReply(
        body:
            'प्रोलैक्टिन (Prolactin) — पाठ्यपुस्तक जानकारी:\n\n'
            '• भूमिका: दूध उत्पादन के लिए मुख्य हार्मोन, परंतु यह ओव्यूलेशन चक्र को भी प्रभावित कर सकता है।\n'
            '• हल्का बढ़ा स्तर: तनाव, नींद की कमी, भारी व्यायाम या कुछ दवाओं से भी अस्थायी रूप से बढ़ सकता है।\n'
            '• लगातार उच्च स्तर: पीरियड्स रुकने या अनियमित होने (GnRH/LH/FSH दबाकर) से जुड़ सकता है, इसलिए डॉक्टर इसे दोबारा सुबह शांत स्थिति में जाँच सकते हैं।$suffix',
        followUps: [f[0], f[4], f[5]],
      );
    }
    if (lang == 'mr') {
      return _AssistantReply(
        body:
            'प्रोलॅक्टिन — पाठ्यपुस्तक माहिती:\n\n'
            '• भूमिका: हा हार्मोन दूध निर्मितीशी संबंधित असून मासिक चक्र व ओव्हुलेशनवर परिणाम करू शकतो.\n'
            '• किंचित वाढ: ताण, अपुरी झोप, व्यायाम किंवा काही औषधांमुळे तात्पुरती वाढ होऊ शकते.\n'
            '• सतत जास्त पातळी: अनियमित किंवा बंद पाळीशी संबंधित असू शकते; त्यामुळे डॉक्टर सकाळी शांत अवस्थेत पुन्हा तपासणी सुचवू शकतात.$suffix',
        followUps: [f[0], f[4], f[5]],
      );
    }
    return _AssistantReply(
      body:
          'Prolactin — Textbook Overview:\n\n'
          '• Role: Pituitary hormone best known for lactation, also capable of affecting reproductive signaling.\n'
          '• Mildly elevated prolactin: Very commonly temporary — triggered by stress, poor sleep, exercise, recent meals, or certain medications.\n'
          '• Persistently high prolactin (hyperprolactinemia): Can suppress GnRH/LH/FSH and contribute to irregular or missed periods, which is why doctors routinely rule it out during cycle evaluations.$suffix',
      followUps: [f[0], f[4], f[5]],
    );
  }

  _AssistantReply _metabolicReply(String lang, String suffix) {
    final f = suggestedQuestions(lang);
    if (lang == 'hi') {
      return _AssistantReply(
        body:
            'इंसुलिन, HbA1c और ब्लड ग्लूकोज़ — पाठ्यपुस्तक जानकारी:\n\n'
            '• HbA1c: पिछले लगभग 2–3 महीनों के औसत ब्लड शुगर को दर्शाता है।\n'
            '• बढ़ा फास्टिंग इंसुलिन / HOMA-IR: दर्शा सकता है कि कोशिकाएँ इंसुलिन पर कम संवेदनशील हैं (इंसुलिन रेज़िस्टेंस)। उच्च इंसुलिन कुछ महिलाओं में अंडाशय से अधिक एंड्रोजन्स बनने को बढ़ावा दे सकता है।\n'
            '• ये मार्कर PCOS व चयापचय (मेटाबॉलिक) स्वास्थ्य के मूल्यांकन में बहुत उपयोगी हैं।$suffix',
        followUps: [f[2], f[4], f[5]],
      );
    }
    if (lang == 'mr') {
      return _AssistantReply(
        body:
            'इन्सुलिन, HbA1c आणि ग्लुकोज — पाठ्यपुस्तक माहिती:\n\n'
            '• HbA1c: मागील सुमारे 2–3 महिन्यांतील सरासरी रक्तातील साखर दर्शवते.\n'
            '• वाढलेले फास्टिंग इन्सुलिन: पेशी इन्सुलिनला कमी प्रतिसाद देत असल्याचे (इन्सुलिन रेझिस्टन्स) सूचवू शकते. जास्त इन्सुलिन काही स्त्रियांमध्ये अंडाशयातील अँड्रोजेन्स वाढवू शकते.\n'
            '• PCOS आणि चयापचय आरोग्याचा विचार करताना डॉक्टर या चाचण्या तपासतात.$suffix',
        followUps: [f[2], f[4], f[5]],
      );
    }
    return _AssistantReply(
      body:
          'Insulin, HbA1c & Glucose — Textbook Overview:\n\n'
          '• HbA1c: Reflects average blood glucose over roughly 2–3 months.\n'
          '• Elevated fasting insulin / HOMA-IR: Broadly signifies reduced insulin sensitivity (insulin resistance), where the body releases extra insulin to manage blood sugar. Higher insulin can stimulate ovarian androgen production in PCOS.\n'
          '• Doctors interpret these alongside family history, waist circumference, lipids, and symptoms.$suffix',
      followUps: [f[2], f[4], f[5]],
    );
  }

  _AssistantReply _nutritionReply(String lang, String suffix) {
    final f = suggestedQuestions(lang);
    if (lang == 'hi') {
      return _AssistantReply(
        body:
            'फेरिटिन, आयरन, विटामिन D और B12 — पाठ्यपुस्तक जानकारी:\n\n'
            '• कम फेरिटिन: शरीर के संग्रहित आयरन भंडार कम होने का संकेत — थकान, चक्कर या बाल झड़ने का सामान्य कारण (खासकर भारी पीरियड्स के साथ)।\n'
            '• कम विटामिन D: हड्डियों, प्रतिरोधक क्षमता और ऊर्जा पर असर डाल सकता है; भारत में बहुत आम है।\n'
            '• कम B12: कमज़ोरी, झुनझुनी या ध्यान की कमी से जुड़ सकता है। सप्लीमेंट्स लेने से पहले डॉक्टर से खुराक पूछें।$suffix',
        followUps: [f[3], f[4], f[5]],
      );
    }
    if (lang == 'mr') {
      return _AssistantReply(
        body:
            'फेरिटिन, लोह, जीवनसत्व D आणि B12 — पाठ्यपुस्तक माहिती:\n\n'
            '• कमी फेरिटिन: शरीरातील साठवलेले लोह कमी असल्याचे दर्शवते — थकवा, केस गळणे किंवा दम लागणे यांचे सामान्य कारण.\n'
            '• कमी जीवनसत्व D: हाडे, स्नायू व ऊर्जेवर परिणाम करू शकते; भारतात ही कमतरता खूप सामान्य आहे.\n'
            '• कमी B12: थकवा, हातापायांना मुंग्या येणे किंवा एकाग्रतेचा त्रास जाणवू शकतो. सप्लिमेंट सुरू करण्यापूर्वी डॉक्टरांचा सल्ला घ्या.$suffix',
        followUps: [f[3], f[4], f[5]],
      );
    }
    return _AssistantReply(
      body:
          'Ferritin, Vitamin D & B12 — Textbook Overview:\n\n'
          '• Low ferritin: Indicates depleted iron stores — a very common, reversible cause of fatigue, brain fog, and hair shedding (especially with heavier periods).\n'
          '• Low Vitamin D: Common across India; linked in textbooks to bone density, muscle strength, immunity, and energy.\n'
          '• Low Vitamin B12: Often associated with fatigue, tingling, or mood shifts. Always confirm dosing with a doctor before supplementing.$suffix',
      followUps: [f[3], f[4], f[5]],
    );
  }

  _AssistantReply _pcosReply(String lang) {
    final f = suggestedQuestions(lang);
    if (lang == 'hi') {
      return _AssistantReply(
        body:
            'PCOS और PCOD में अंतर:\n\n'
            '• PCOD (पॉलीसिस्टिक ओवेरियन डिज़ीज़): भारत में आम तौर पर इस्तेमाल किया जाने वाला शब्द, जो कई छोटे फॉलिकल्स और अनियमित चक्र का वर्णन करता है।\n'
            '• PCOS (पॉलीसिस्टिक ओवरी सिंड्रोम): अंतरराष्ट्रीय स्तर पर मान्यता प्राप्त नाम, जो हार्मोनल और मेटाबॉलिक (इंसुलिन/एंड्रोजन) स्वास्थ्य से जुड़ी व्यापक स्थिति है।\n\n'
            'कोई भी एक यूरिन स्ट्रिप या अल्ट्रासाउंड अकेले PCOS का निदान नहीं करता — डॉक्टर लक्षण, इतिहास, ब्लड टेस्ट और ज़रूरत पड़ने पर स्कैन मिलाकर निर्णय लेते हैं।',
        followUps: [f[1], f[4], f[5]],
      );
    }
    if (lang == 'mr') {
      return _AssistantReply(
        body:
            'PCOS आणि PCOD मधील फरक:\n\n'
            '• PCOD: भारतात सामान्यतः वापरली जाणारी संज्ञा, जी अनेक लहान फॉलिकल्स आणि अनियमित पाळीचे वर्णन करते.\n'
            '• PCOS: आंतरराष्ट्रीय पातळीवर मान्य केलेले नाव, जे व्यापक हार्मोनल व चयापचय (इन्सुलिन/अँड्रोजन) स्थिती दर्शवते.\n\n'
            'केवळ एका टेस्ट स्ट्रिपवरून किंवा सोनोग्राफीवरून PCOS चे निदान होत नाही — डॉक्टर लक्षणे, इतिहास व रक्तचाचण्या एकत्र पाहतात.',
        followUps: [f[1], f[4], f[5]],
      );
    }
    return _AssistantReply(
      body:
          'PCOS vs PCOD — Textbook Overview:\n\n'
          '• PCOD (Polycystic Ovarian Disease) is commonly used in Indian clinics to describe ovaries showing multiple small follicles and irregular cycles.\n'
          '• PCOS (Polycystic Ovary Syndrome) is the internationally recognized endocrine and metabolic condition involving ovulatory patterns, androgen balance, and often insulin sensitivity.\n\n'
          'No single urine strip or ultrasound alone confirms PCOS — clinicians combine history, androgen evaluation, and imaging while ruling out thyroid or prolactin causes.',
      followUps: [f[1], f[4], f[5]],
    );
  }

  _AssistantReply _perimenopauseReply(String lang) {
    final f = suggestedQuestions(lang);
    if (lang == 'hi') {
      return _AssistantReply(
        body:
            'पेरिमेनोपॉज़ — पाठ्यपुस्तक जानकारी:\n\n'
            'यह मेनोपॉज़ से पहले का कई वर्षों का संक्रमण चरण है। इसमें एस्ट्रोजन और प्रोजेस्टेरोन सीधे घटने के बजाय तेज़ी से बदलते हैं।\n\n'
            'सामान्य अनुभव: हॉट फ़्लश (अचानक गर्मी लगना), रात में पसीना, अधूरी नींद, मूड बदलाव, जोड़ों में जकड़न और चक्र में परिवर्तन।\n'
            'इस दौरान FSH बहुत बदल सकता है, इसलिए डॉक्टर केवल एक टेस्ट के बजाय लक्षण और उम्र को ज़्यादा महत्व देते हैं।',
        followUps: [f[0], f[4], f[5]],
      );
    }
    if (lang == 'mr') {
      return _AssistantReply(
        body:
            'पेरीमेनोपॉझ — पाठ्यपुस्तक माहिती:\n\n'
            'हा मेनोपॉझपूर्वीचा अनेक वर्षांचा संक्रमण टप्पा आहे. या काळात इस्ट्रोजेन आणि प्रोजेस्टेरॉन सरळ कमी होण्याऐवजी खूप चढ-उतार करतात.\n\n'
            'सामान्य लक्षणे: अचानक गरम वाटणे (हॉट फ्लश), रात्री घाम, तुटक झोप, मूड बदल, सांधेदुखी आणि पाळीच्या नमुन्यात बदल.\n'
            'या टप्प्यात FSH सतत बदलते, त्यामुळे डॉक्टर एका टेस्टऐवजी लक्षणे व वैद्यकीय इतिहास पाहतात.',
        followUps: [f[0], f[4], f[5]],
      );
    }
    return _AssistantReply(
      body:
          'Perimenopause — Textbook Overview:\n\n'
          'Perimenopause is the multi-year transition leading up to menopause, marked by unpredictable rises and dips in estrogen and progesterone rather than a straight-line drop.\n\n'
          'Common experiences include hot flushes, night sweats, lighter/heavier or spaced cycles, fragmented sleep, brain fog, joint stiffness, and mood shifts. Because FSH swings widely week to week, clinicians rely heavily on age, symptoms, and bleeding patterns.',
      followUps: [f[0], f[4], f[5]],
    );
  }

  _AssistantReply _fluctuationReply(String lang) {
    final f = suggestedQuestions(lang);
    if (lang == 'hi') {
      return _AssistantReply(
        body:
            'हार्मोन रीडिंग क्यों बदलती रहती हैं?\n\n'
            '• हार्मोन दिन भर में पल्स (लहरों) की तरह निकलते हैं।\n'
            '• यूरिन स्ट्रिप के लिए पानी की मात्रा, समय, नींद की कमी, तनाव और दवाएँ रीडिंग बदल सकती हैं।\n'
            '• इसी कारण एक अकेली रीडिंग के बजाय कई हफ़्तों के रुझान और लक्षण साथ देखना बेहतर होता है।',
        followUps: [f[0], f[1], f[5]],
      );
    }
    if (lang == 'mr') {
      return _AssistantReply(
        body:
            'हार्मोनच्या पातळ्या का बदलत राहतात?\n\n'
            '• हार्मोन दिवसभरात लाटांच्या रूपात (पल्सने) स्रवतात.\n'
            '• लघवीच्या स्ट्रिपसाठी पाण्याचे प्रमाण, वेळ, अपुरी झोप, ताण आणि औषधे यांमुळे वाचन बदलू शकते.\n'
            '• म्हणूनच एकाच वाचनाऐवजी अनेक आठवड्यांचा कल आणि लक्षणे एकत्र पाहणे अधिक उपयुक्त ठरते.',
        followUps: [f[0], f[1], f[5]],
      );
    }
    return _AssistantReply(
      body:
          'Why Hormone Readings Fluctuate Naturally:\n\n'
          'Hormones pulse dynamically throughout the day and cycle. Hydration (for urine strips), collection timing, sleep loss, acute stress, medications, and cycle phase all shift readings. That is why longitudinal trends paired with symptoms tell a far clearer story than any isolated point.',
      followUps: [f[0], f[1], f[5]],
    );
  }

  _AssistantReply _doctorReply(String lang) {
    final f = suggestedQuestions(lang);
    if (lang == 'hi') {
      return _AssistantReply(
        body:
            'गायनेकोलॉजिस्ट से परामर्श में ले जाने योग्य बिंदु:\n\n'
            '1. पीरियड्स के अंतराल, बहाव या अनपेक्षित ब्लीडिंग में बदलाव।\n'
            '2. नींद, हॉट फ़्लश, थकान, त्वचा या बालों के बदलाव।\n'
            '3. वर्तमान दवाएँ, सप्लीमेंट्स और पारिवारिक इतिहास।\n'
            '4. पिछली लैब रिपोर्ट्स (उनकी मूल रेफ़रेंस रेंज के साथ)।\n\n'
            'आप My Health → Health Passport से साफ़ PDF सारांश बना सकती हैं।',
        followUps: [f[0], f[2], f[4]],
      );
    }
    if (lang == 'mr') {
      return _AssistantReply(
        body:
            'स्त्रीरोगतज्ज्ञांशी चर्चा करण्याचे महत्त्वाचे मुद्दे:\n\n'
            '1. पाळीतील अंतर, रक्तस्त्रावाचे प्रमाण किंवा अनपेक्षित बदल.\n'
            '2. झोप, गरम वाटणे, थकवा, त्वचा किंवा केसांमधील बदल.\n'
            '3. सध्याची औषधे, सप्लिमेंट्स आणि कौटुंबिक वैद्यकीय इतिहास.\n'
            '4. आधीचे लॅब अहवाल (त्यांच्या मूळ रेफरन्स रेंजसह).\n\n'
            'My Health → Health Passport मधून तुम्ही PDF सारांश तयार करू शकता.',
        followUps: [f[0], f[2], f[4]],
      );
    }
    return _AssistantReply(
      body:
          'Helpful Checklist for Your Gynecologist Visit:\n\n'
          '1. Changes in cycle spacing, flow heaviness, or unexpected bleeding.\n'
          '2. Non-period symptoms: sleep quality, hot flushes, energy, skin, or hair shifts.\n'
          '3. Current medications, supplements, and family history.\n'
          '4. Original pathology PDFs showing the lab\'s own reference intervals.\n\n'
          'You can export a clinician-ready summary anytime from My Health → Health Passport.',
      followUps: [f[0], f[2], f[4]],
    );
  }

  _AssistantReply _labOverviewReply(String lang, String suffix) {
    final f = suggestedQuestions(lang);
    if (lang == 'hi') {
      return _AssistantReply(
        body:
            'लैब रिपोर्ट के सामान्य शब्द:\n\n'
            '• रेफ़रेंस इंटरवल (Reference Interval): उस विशेष लैब की अपनी सामान्य तुलना रेंज।\n'
            '• किसी एक अंक का रेंज से थोड़ा ऊपर या नीचे होना अपने-आप में निदान नहीं होता — साइकिल का दिन, फ़ास्टिंग और लक्षण मायने रखते हैं।\n'
            'किसी विशेष हार्मोन के स्तर का अर्थ जानने के लिए उसका नाम लिखें (जैसे "high FSH", "LH", "TSH", "AMH", "prolactin", "ferritin")।$suffix',
        followUps: [f[0], f[1], f[4]],
      );
    }
    if (lang == 'mr') {
      return _AssistantReply(
        body:
            'लॅब अहवालातील सामान्य संज्ञा:\n\n'
            '• रेफरन्स इंटरवल: त्या ठरावीक लॅबची स्वतःची तुलना श्रेणी.\n'
            '• एखादा आकडा श्रेणीपेक्षा किंचित जास्त किंवा कमी असणे म्हणजे स्वतःहून निदान नाही — चक्राचा दिवस आणि लक्षणे महत्त्वाची असतात.\n'
            'विशिष्ट हार्मोनच्या पातळीबद्दल जाणून घेण्यासाठी त्याचे नाव लिहा (उदा. FSH, LH, TSH, AMH, Prolactin, Ferritin).$suffix',
        followUps: [f[0], f[1], f[4]],
      );
    }
    return _AssistantReply(
      body:
          'How to Read Hormone Levels in Textbooks vs Lab Reports:\n\n'
          '• Reference Interval: Built specifically for that lab\'s assay reagent and population — never swap ranges between labs.\n'
          '• Higher / lower than range: Indicates a pattern worth reviewing in context (cycle day, fasting, medications, symptoms), never a standalone diagnosis.\n'
          'Ask me directly about any specific marker — LH, FSH, PdG, Estrogen/E3G, TSH, Testosterone/SHBG, AMH, Prolactin, Insulin/HbA1c, Ferritin, Vitamin D, or B12!$suffix',
      followUps: [f[0], f[1], f[4]],
    );
  }

  _AssistantReply _defaultReply(String lang) {
    final f = suggestedQuestions(lang);
    if (lang == 'hi') {
      return _AssistantReply(
        body:
            'मैं इन विषयों पर पाठ्यपुस्तक आधारित सरल जानकारी दे सकती हूँ:\n\n'
            '• LH, FSH, PdG, एस्ट्रोजन (E3G) के बढ़े या घटे स्तर का सामान्य अर्थ\n'
            '• TSH (थायरॉइड), प्रोलैक्टिन, AMH, टेस्टोस्टेरोन / SHBG, इंसुलिन / HbA1c, फेरिटिन व विटामिन D\n'
            '• PCOS बनाम PCOD और पेरिमेनोपॉज़\n\n'
            'नीचे दिए गए प्रश्नों में से चुनें या किसी हार्मोन का नाम लिखकर पूछें।',
        followUps: f.take(4).toList(),
      );
    }
    if (lang == 'mr') {
      return _AssistantReply(
        body:
            'मी खालील विषयांवर पाठ्यपुस्तकावर आधारित सोपी माहिती देऊ शकते:\n\n'
            '• LH, FSH, PdG, इस्ट्रोजेन (E3G) यांच्या वाढलेल्या किंवा कमी पातळीचा अर्थ\n'
            '• TSH, प्रोलॅक्टिन, AMH, टेस्टोस्टेरॉन / SHBG, इन्सुलिन / HbA1c, फेरिटिन आणि जीवनसत्व D\n'
            '• PCOS विरुद्ध PCOD आणि पेरीमेनोपॉझ\n\n'
            'खालीलपैकी एखादा प्रश्न निवडा किंवा हार्मोनचे नाव लिहून विचारा.',
        followUps: f.take(4).toList(),
      );
    }
    return _AssistantReply(
      body:
          'I can give you textbook explanations for what higher or lower levels generally signify across:\n\n'
          '• Cycle & reproductive hormones: LH, FSH, PdG/Progesterone, Estrogen/E3G, AMH, Prolactin\n'
          '• Metabolic & androgen markers: Testosterone, DHEA-S, SHBG, Insulin, HbA1c\n'
          '• Common panel companions: TSH/Thyroid, Ferritin, Vitamin D, B12\n\n'
          'Type any hormone name (even with a number or "high/low") or tap a prompt below.',
      followUps: f.take(4).toList(),
    );
  }
}

class _AssistantReply {
  const _AssistantReply({required this.body, required this.followUps});
  final String body;
  final List<String> followUps;
}
