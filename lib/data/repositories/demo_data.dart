import '../models/health_records.dart';
import '../models/test_models.dart';
import '../models/user_profile.dart';

/// Explicitly simulated demo dataset for prototype demonstration.
/// All diagnostic readings and sample patient records are marked `isDemoData: true`.
class DemoData {
  DemoData._();

  static final UserProfile demoUser = UserProfile(
    id: 'demo-user-01',
    name: 'Ananya Sharma',
    email: 'ananya.demo@veyahealth.in',
    ageGroup: '25-34',
    preferredLanguage: 'en',
    primaryInterest: HealthInterest.pcos,
    reportedSymptoms: const [
      'Irregular cycle spacing',
      'Fatigue / low afternoon energy',
      'Hormonal acne',
    ],
    clinicianConfirmedDiagnosis: '',
    medications: const ['Vitamin D3 supplement (weekly)', 'Inositol (clinician discussed)'],
    medicalHistoryNotes:
        'Demo profile for exploring VEYA features. Consult a qualified clinician for personal care.',
    onboardingCompleted: true,
    healthDataConsent: true,
    createdAt: DateTime.now().subtract(const Duration(days: 120)),
  );

  static const List<Biomarker> biomarkers = [
    Biomarker(
      id: 'bm-lh',
      code: 'LH',
      name: 'Luteinizing Hormone',
      summary: 'A pituitary hormone involved in signaling ovulation and ovarian function.',
      whatItRepresents:
          'LH typically rises briefly prior to ovulation. In people with PCOS, baseline LH levels or LH-to-FSH patterns can vary widely, so a single urine strip cannot diagnose PCOS.',
      defaultUnit: 'mIU/mL',
      referenceNote:
          'Compatible urine strip thresholds vary by manufacturer kit insert. Always check your physical test pouch for kit-specific interpretation ranges.',
      limitations:
          'Hydration levels, timing of urine collection, certain medications, and cycle phase affect readings. Urine strips are screening aids only.',
    ),
    Biomarker(
      id: 'bm-fsh',
      code: 'FSH',
      name: 'Follicle-Stimulating Hormone',
      summary: 'Helps regulate ovarian follicle growth and changes across life stages.',
      whatItRepresents:
          'FSH often rises during the menopausal transition, though it can fluctuate significantly from day to day during perimenopause.',
      defaultUnit: 'mIU/mL',
      referenceNote:
          'Kit-specific cut-offs depend on the validated manufacturer assay. Do not use a single home reading to confirm perimenopause.',
      limitations:
          'Hormonal contraceptives, PCOS, stress, and natural day-to-day variation influence FSH levels. Clinical blood panels provide fuller context.',
    ),
    Biomarker(
      id: 'bm-pdg',
      code: 'PdG',
      name: 'Pregnanediol Glucuronide',
      summary: 'A urinary metabolite of progesterone tracked across the luteal window.',
      whatItRepresents:
          'Tracking PdG patterns over multiple days can help indicate whether progesterone rose after suspected ovulation.',
      defaultUnit: 'ug/mL',
      referenceNote:
          'Refer to the compatible lateral-flow test manufacturer guide for threshold interpretation.',
      limitations:
          'Single readings do not confirm ovulatory health or diagnose luteal phase concerns. Discuss repeated patterns with a gynecologist.',
    ),
    Biomarker(
      id: 'bm-e3g',
      code: 'E3G',
      name: 'Estrone-3-Glucuronide',
      summary: 'A urinary metabolite linked to circulating estrogen fluctuations.',
      whatItRepresents:
          'Estrogen shifts often underlie perimenopause experiences such as hot flushes, sleep changes, and irregular bleeding patterns.',
      defaultUnit: 'ng/mL',
      referenceNote:
          'Manufacturer-specific qualitative or semi-quantitative guidance should always be followed.',
      limitations:
          'Estrogen fluctuates naturally throughout the day and cycle; urinary metabolites are not a substitute for clinician-ordered lab testing.',
    ),
  ];

  static final List<TestType> testTypes = [
    TestType(
      id: 'test-pcos-panel',
      category: TestCategory.pcos,
      title: 'PCOS-Related Hormone Strip',
      shortTitle: 'PCOS Panel (LH / PdG)',
      subtitle: 'Track ovulation-related urinary hormone shifts over time',
      description:
          'Designed to work with compatible urine lateral-flow test strips measuring LH and progesterone metabolite (PdG) trends. No single urine test can diagnose PCOS — longitudinal records help support informed clinician conversations.',
      biomarkers: [biomarkers[0], biomarkers[2]],
      preparationSteps: const [
        'Use the sample window specified on your physical test kit insert (often mid-morning for LH, first morning for PdG).',
        'Avoid excessive fluid intake 2 hours before testing to reduce urine dilution.',
        'Lay the strip flat on a clean, non-reflective surface in indirect natural lighting.',
        'Wait for the manufacturer-recommended development time before scanning.',
      ],
      limitations: const [
        'A single strip cannot diagnose PCOS, PCOD, or insulin resistance.',
        'Clinicians evaluate PCOS using symptoms, history, blood hormone panels, and imaging where appropriate.',
        'This prototype scanner uses simulated readings (DEMO DATA) until paired with validated strip calibration.',
      ],
      readWindowMinutes: '5-10 min',
    ),
    TestType(
      id: 'test-peri-panel',
      category: TestCategory.perimenopause,
      title: 'Perimenopause-Related Hormone Strip',
      shortTitle: 'Perimenopause (FSH / E3G)',
      subtitle: 'Log fluctuating FSH and estrogen metabolite patterns',
      description:
          'Designed for compatible urine-based lateral-flow strips tracking FSH and estrone-3-glucuronide (E3G). Because hormones fluctuate rapidly during perimenopause, readings are most helpful alongside symptom journaling.',
      biomarkers: [biomarkers[1], biomarkers[3]],
      preparationSteps: const [
        'Follow the exact collection instructions printed on the compatible test pouch.',
        'Record any hormonal medications, supplements, or recent illnesses alongside the scan.',
        'Place the strip inside the scanner guide under even, shadow-free lighting.',
        'Capture promptly once the read window completes.',
      ],
      limitations: const [
        'FSH fluctuates widely day-to-day during perimenopause; one elevated reading is not a diagnosis.',
        'Hormonal contraception or recent pregnancy can alter urinary hormone levels.',
        'All readings generated in this prototype are clearly labeled DEMO DATA.',
      ],
      readWindowMinutes: '5-10 min',
    ),
  ];

  static List<TestRecord> initialTestRecords() {
    final now = DateTime.now();
    return [
      TestRecord(
        id: 'tr-1',
        testTypeId: 'test-pcos-panel',
        testName: 'PCOS-Related LH Strip',
        category: TestCategory.pcos,
        biomarkerCode: 'LH',
        biomarkerName: 'Luteinizing Hormone',
        recordedValue: 11.4,
        unit: 'mIU/mL',
        qualitativeLabel: 'Moderate (Demo)',
        referenceInfo:
            'Kit-dependent reference. Consult the physical test pouch for validated cut-offs.',
        interpretation:
            'Simulated reading showing a moderate LH signal relative to prior demo entries. Patterns over multiple days are more informative than any single point.',
        limitations:
            'DEMO DATA only. Hydration, cycle day, and assay calibration influence real measurements.',
        timestamp: now.subtract(const Duration(days: 3)),
        isDemoData: true,
        tone: ReadingTone.calm,
        lineIntensity: 0.62,
        imageQualityScore: 0.91,
        notes: 'Logged after morning routine (demo entry).',
      ),
      TestRecord(
        id: 'tr-2',
        testTypeId: 'test-pcos-panel',
        testName: 'PCOS-Related LH Strip',
        category: TestCategory.pcos,
        biomarkerCode: 'LH',
        biomarkerName: 'Luteinizing Hormone',
        recordedValue: 8.9,
        unit: 'mIU/mL',
        qualitativeLabel: 'Baseline-range (Demo)',
        referenceInfo:
            'Kit-dependent reference. Consult the physical test pouch for validated cut-offs.',
        interpretation:
            'Simulated baseline-style LH entry for demonstrating historical line charts.',
        limitations: 'DEMO DATA only. Not a clinical measurement.',
        timestamp: now.subtract(const Duration(days: 17)),
        isDemoData: true,
        tone: ReadingTone.neutral,
        lineIntensity: 0.44,
        imageQualityScore: 0.87,
      ),
      TestRecord(
        id: 'tr-3',
        testTypeId: 'test-pcos-panel',
        testName: 'PCOS-Related LH Strip',
        category: TestCategory.pcos,
        biomarkerCode: 'LH',
        biomarkerName: 'Luteinizing Hormone',
        recordedValue: 14.2,
        unit: 'mIU/mL',
        qualitativeLabel: 'Higher shift (Demo)',
        referenceInfo:
            'Kit-dependent reference. Do not interpret an elevated LH reading alone as diagnostic.',
        interpretation:
            'Simulated upward shift shown to illustrate longitudinal comparison.',
        limitations: 'DEMO DATA only. Not a clinical measurement.',
        timestamp: now.subtract(const Duration(days: 31)),
        isDemoData: true,
        tone: ReadingTone.watch,
        lineIntensity: 0.78,
        imageQualityScore: 0.89,
      ),
      TestRecord(
        id: 'tr-4',
        testTypeId: 'test-pcos-panel',
        testName: 'PCOS-Related PdG Strip',
        category: TestCategory.pcos,
        biomarkerCode: 'PdG',
        biomarkerName: 'Pregnanediol Glucuronide',
        recordedValue: 5.6,
        unit: 'ug/mL',
        qualitativeLabel: 'Detected (Demo)',
        referenceInfo: 'Manufacturer insert defines positive/negative cut-off.',
        interpretation:
            'Simulated progesterone metabolite entry illustrating post-ovulatory tracking concepts.',
        limitations: 'DEMO DATA only. Cannot confirm ovulation on its own.',
        timestamp: now.subtract(const Duration(days: 10)),
        isDemoData: true,
        tone: ReadingTone.calm,
        lineIntensity: 0.66,
        imageQualityScore: 0.88,
      ),
      TestRecord(
        id: 'tr-5',
        testTypeId: 'test-peri-panel',
        testName: 'Perimenopause FSH Strip',
        category: TestCategory.perimenopause,
        biomarkerCode: 'FSH',
        biomarkerName: 'Follicle-Stimulating Hormone',
        recordedValue: 18.5,
        unit: 'mIU/mL',
        qualitativeLabel: 'Fluctuating (Demo)',
        referenceInfo:
            'FSH reference windows depend on lab/kit assay and menstrual timing.',
        interpretation:
            'Simulated FSH reading demonstrating how VEYA presents fluctuating markers calmly without alarming colors.',
        limitations:
            'DEMO DATA only. One reading cannot confirm perimenopause.',
        timestamp: now.subtract(const Duration(days: 7)),
        isDemoData: true,
        tone: ReadingTone.neutral,
        lineIntensity: 0.58,
        imageQualityScore: 0.90,
      ),
      TestRecord(
        id: 'tr-6',
        testTypeId: 'test-peri-panel',
        testName: 'Perimenopause FSH Strip',
        category: TestCategory.perimenopause,
        biomarkerCode: 'FSH',
        biomarkerName: 'Follicle-Stimulating Hormone',
        recordedValue: 22.1,
        unit: 'mIU/mL',
        qualitativeLabel: 'Higher shift (Demo)',
        referenceInfo:
            'Consult a gynecologist for clinical hormone interpretation.',
        interpretation:
            'Simulated comparison entry illustrating FSH variance across weeks.',
        limitations: 'DEMO DATA only. Not a clinical measurement.',
        timestamp: now.subtract(const Duration(days: 24)),
        isDemoData: true,
        tone: ReadingTone.watch,
        lineIntensity: 0.72,
        imageQualityScore: 0.84,
      ),
      TestRecord(
        id: 'tr-7',
        testTypeId: 'test-peri-panel',
        testName: 'Perimenopause E3G Strip',
        category: TestCategory.perimenopause,
        biomarkerCode: 'E3G',
        biomarkerName: 'Estrone-3-Glucuronide',
        recordedValue: 64.0,
        unit: 'ng/mL',
        qualitativeLabel: 'Recorded (Demo)',
        referenceInfo:
            'Urinary metabolite reference bands vary by kit validation.',
        interpretation:
            'Simulated estrogen metabolite data point for chart exploration.',
        limitations: 'DEMO DATA only. Not a clinical measurement.',
        timestamp: now.subtract(const Duration(days: 14)),
        isDemoData: true,
        tone: ReadingTone.calm,
        lineIntensity: 0.52,
        imageQualityScore: 0.86,
      ),
    ];
  }

  static List<SymptomEntry> initialSymptoms() {
    final now = DateTime.now();
    return [
      SymptomEntry(
        id: 'sym-1',
        domain: SymptomDomain.pcos,
        symptom: 'Fatigue / low energy',
        severity: 3,
        timestamp: now.subtract(const Duration(days: 1)),
        energyLevel: 2,
        moodLabel: 'Steady',
        notes: 'Afternoon dip after lunch (demo entry).',
        isDemoData: true,
      ),
      SymptomEntry(
        id: 'sym-2',
        domain: SymptomDomain.pcos,
        symptom: 'Hormonal acne flare',
        severity: 2,
        timestamp: now.subtract(const Duration(days: 4)),
        moodLabel: 'Calm',
        notes: 'Mild jawline breakout.',
        isDemoData: true,
      ),
      SymptomEntry(
        id: 'sym-3',
        domain: SymptomDomain.perimenopause,
        symptom: 'Night sweat / warmth',
        severity: 3,
        timestamp: now.subtract(const Duration(days: 5)),
        sleepHours: 5.8,
        energyLevel: 3,
        moodLabel: 'Tired',
        notes: 'Woke briefly around 2:30 AM (demo entry).',
        isDemoData: true,
      ),
      SymptomEntry(
        id: 'sym-4',
        domain: SymptomDomain.pcos,
        symptom: 'Irregular cycle spacing',
        severity: 3,
        timestamp: now.subtract(const Duration(days: 9)),
        cycleNote: '39 days since previous bleed (demo note).',
        isDemoData: true,
      ),
      SymptomEntry(
        id: 'sym-5',
        domain: SymptomDomain.perimenopause,
        symptom: 'Restless sleep',
        severity: 2,
        timestamp: now.subtract(const Duration(days: 12)),
        sleepHours: 6.2,
        moodLabel: 'Reflective',
        isDemoData: true,
      ),
    ];
  }

  static List<MedicalReport> initialReports() {
    final now = DateTime.now();
    return [
      MedicalReport(
        id: 'rep-1',
        title: 'Sample Hormone & Metabolic Lab Panel',
        labName: 'Sample Diagnostic Lab (Demo)',
        fileType: 'PDF',
        reportDate: now.subtract(const Duration(days: 28)),
        uploadedAt: now.subtract(const Duration(days: 27)),
        fileName: 'sample_hormone_panel_demo.pdf',
        aiSummary:
            'This demo report illustrates how VEYA structures lab values alongside plain-language terminology. Always review actual laboratory reports with your clinician using your lab\'s own reference intervals.',
        isDemoData: true,
        extractedFields: const [
          ExtractedLabField(
            id: 'f-1',
            testName: 'Serum TSH',
            value: '2.1',
            unit: 'uIU/mL',
            referenceRange: 'Refer to printed lab report',
            plainLanguageNote:
                'Thyroid-stimulating hormone helps clinicians check thyroid function, which can influence cycles and energy.',
          ),
          ExtractedLabField(
            id: 'f-2',
            testName: 'Fasting Insulin',
            value: 'Not extracted',
            unit: '',
            referenceRange: 'Manual entry required',
            plainLanguageNote:
                'Used by clinicians to understand how the body handles blood sugar. Please enter manually from your report.',
            needsReview: true,
          ),
          ExtractedLabField(
            id: 'f-3',
            testName: 'HbA1c',
            value: '5.3',
            unit: '%',
            referenceRange: 'Refer to printed lab report',
            plainLanguageNote:
                'Reflects average blood sugar over roughly 2 to 3 months.',
          ),
        ],
      ),
      MedicalReport(
        id: 'rep-2',
        title: 'Sample Vitamin & Iron Check',
        labName: 'Sample City Pathology (Demo)',
        fileType: 'IMAGE',
        reportDate: now.subtract(const Duration(days: 65)),
        uploadedAt: now.subtract(const Duration(days: 64)),
        fileName: 'vitamin_panel_demo.jpg',
        aiSummary:
            'Demo summary highlighting how nutritional markers like ferritin and Vitamin D are stored alongside hormone history.',
        isDemoData: true,
        extractedFields: const [
          ExtractedLabField(
            id: 'f-4',
            testName: '25-OH Vitamin D',
            value: '26',
            unit: 'ng/mL',
            referenceRange: 'Refer to printed lab report',
            plainLanguageNote:
                'Clinicians often review Vitamin D when evaluating fatigue, bone health, and hormonal wellness.',
          ),
          ExtractedLabField(
            id: 'f-5',
            testName: 'Serum Ferritin',
            value: 'Verify',
            unit: 'ng/mL',
            referenceRange: 'Manual review recommended',
            plainLanguageNote:
                'Reflects stored iron reserves; blurred scan region flagged for manual verification.',
            needsReview: true,
          ),
        ],
      ),
    ];
  }

  static List<ConsultationRecord> initialConsultations() {
    final now = DateTime.now();
    return [
      ConsultationRecord(
        id: 'con-1',
        clinicianName: 'Dr. Meera Deshmukh (Demo)',
        specialty: 'Gynecology & Women\'s Health',
        date: now.subtract(const Duration(days: 22)),
        notes:
            'Reviewed recent symptom notes and discussed whether follow-up fasting blood work would be helpful. Demo consultation record.',
        questionsPrepared: const [
          'Which lab tests help evaluate irregular cycles alongside symptoms?',
          'Should I track sleep and energy alongside hormone strips?',
        ],
        isDemoData: true,
      ),
    ];
  }

  static const List<String> articleCategories = [
    'All',
    'Understanding Hormones',
    'PCOS',
    'Perimenopause',
    'Diagnostic Tests',
    'Understanding Medical Reports',
    'Reproductive Health',
    'FAQ',
  ];

  static const List<EducationalArticle> articles = [
    EducationalArticle(
      id: 'art-1',
      title: 'Why Hormone Readings Fluctuate Naturally',
      category: 'Understanding Hormones',
      summary:
          'A calm look at how sleep, stress, hydration, and life stage shape day-to-day urinary and blood hormone readings.',
      readTimeMinutes: 4,
      tags: ['LH', 'FSH', 'General'],
      sections: [
        ArticleSection(
          heading: 'Hormones are dynamic signals',
          body:
              'Unlike static measurements such as height, reproductive hormones move in pulses and cycles. Brain regions (the hypothalamus and pituitary) communicate continuously with the ovaries, meaning a single snapshot rarely tells the entire story.',
        ),
        ArticleSection(
          heading: 'What influences a home strip reading',
          body:
              'Time of day, hydration, recent sleep disruption, acute stress, and hormonal medications can all alter urinary hormone concentration. That is why VEYA emphasizes longitudinal patterns and symptom context over isolated numbers.',
        ),
        ArticleSection(
          heading: 'When to bring records to a clinician',
          body:
              'If you notice persistent changes in cycle spacing, energy, skin, sleep, or bleeding patterns, sharing several weeks of structured notes helps your gynecologist or endocrinologist decide what clinical evaluation makes sense.',
        ),
      ],
      references: [
        'Sample educational content — general endocrinology guidance (WHO / ACOG patient education concepts).',
        'Note: Not a substitute for peer-reviewed clinical guidelines or individual medical advice.',
      ],
    ),
    EducationalArticle(
      id: 'art-2',
      title: 'PCOS vs PCOD: Clearing Up Common Terms',
      category: 'PCOS',
      summary:
          'Many clinics in India use both terms. Learn how they overlap, how they differ, and what clinicians actually assess.',
      readTimeMinutes: 5,
      tags: ['PCOS', 'PCOD', 'India'],
      sections: [
        ArticleSection(
          heading: 'Why both terms are heard in India',
          body:
              'PCOD (Polycystic Ovarian Disease) is widely used in everyday clinical conversations in India to describe ovaries with multiple small follicles and cycle irregularity. PCOS (Polycystic Ovary Syndrome) is the internationally recognized term for a broader endocrine and metabolic condition.',
        ),
        ArticleSection(
          heading: 'How clinicians evaluate PCOS',
          body:
              'No single urine strip or ultrasound alone confirms PCOS. Clinicians look at a combination of cycle history, signs or lab markers of androgen balance, and pelvic imaging when indicated, while ruling out other causes such as thyroid or prolactin shifts.',
        ),
        ArticleSection(
          heading: 'Beyond period tracking',
          body:
              'Supporting PCOS often involves looking at energy stability, insulin sensitivity, acne or hair changes, sleep, emotional well-being, and long-term cardiometabolic health — not just counting calendar days.',
        ),
      ],
      references: [
        'Sample educational content — aligned conceptually with international PCOS care guidance.',
      ],
    ),
    EducationalArticle(
      id: 'art-3',
      title: 'Understanding Insulin Resistance & Androgens',
      category: 'PCOS',
      summary:
          'Plain-language explanations of how metabolic health and ovarian hormone signaling interact.',
      readTimeMinutes: 5,
      tags: ['PCOS', 'Metabolic'],
      sections: [
        ArticleSection(
          heading: 'The insulin-hormone connection',
          body:
              'Insulin helps move glucose from the bloodstream into cells. When cells respond less efficiently to insulin, the body may produce more of it — which can nudge the ovaries to produce higher androgen signals in some individuals.',
        ),
        ArticleSection(
          heading: 'Supportive questions for your doctor',
          body:
              'Ask whether fasting glucose, HbA1c, lipid panels, or fasting insulin are appropriate for your age, symptoms, and family history.',
        ),
      ],
      references: [
        'Sample educational content — consult a qualified clinician before making diet or medication changes.',
      ],
    ),
    EducationalArticle(
      id: 'art-4',
      title: 'What Perimenopause Really Feels Like',
      category: 'Perimenopause',
      summary:
          'Perimenopause often begins years before periods stop. Learn about sleep shifts, hot flushes, mood changes, and hormone swings.',
      readTimeMinutes: 6,
      tags: ['Perimenopause', 'FSH', 'Sleep'],
      sections: [
        ArticleSection(
          heading: 'A gradual transition, not a sudden switch',
          body:
              'Perimenopause is the transitional phase leading up to menopause. During this window, estrogen and progesterone may rise and fall unpredictably rather than declining in a straight line.',
        ),
        ArticleSection(
          heading: 'Common experiences beyond periods',
          body:
              'People may notice night sweats, sudden warmth (hot flushes), fragmented sleep, joint stiffness, brain fog, or shifting moods even while cycles still occur.',
        ),
        ArticleSection(
          heading: 'Why FSH alone can mislead',
          body:
              'Because FSH can swing high one week and lower the next during perimenopause, clinicians primarily rely on age, symptom patterns, and bleeding history alongside ruling out thyroid or iron issues.',
        ),
      ],
      references: [
        'Sample educational content — general women\'s midlife health education concepts.',
      ],
    ),
    EducationalArticle(
      id: 'art-5',
      title: 'How Lateral-Flow Hormone Strips Work',
      category: 'Diagnostic Tests',
      summary:
          'Inside the control (C) and test (T) lines — plus what smartphone scanning can and cannot measure today.',
      readTimeMinutes: 4,
      tags: ['Scanner', 'Tests'],
      sections: [
        ArticleSection(
          heading: 'Control line (C) vs Test line (T)',
          body:
              'The control line confirms the liquid flowed across the strip properly. If the control line does not appear, the test is considered invalid regardless of the test line.',
        ),
        ArticleSection(
          heading: 'Why calibration matters',
          body:
              'Lighting, phone camera color processing, and strip chemistry vary. A validated diagnostic reader requires controlled optical calibration and regulatory testing before displaying clinical concentrations.',
        ),
      ],
      references: [
        'Sample educational content — diagnostic strip overview.',
      ],
    ),
    EducationalArticle(
      id: 'art-6',
      title: 'Reading Lab Reference Ranges Calmly',
      category: 'Understanding Medical Reports',
      summary:
          'Why lab ranges differ between pathology centers and why "reference interval" is not the same as a diagnosis.',
      readTimeMinutes: 4,
      tags: ['Reports', 'Labs'],
      sections: [
        ArticleSection(
          heading: 'Always use your lab\'s own interval',
          body:
              'Two accredited Indian labs may use different assay reagents and report slightly different reference intervals. Never compare a value from one lab against a random range found online.',
        ),
        ArticleSection(
          heading: 'Context always comes first',
          body:
              'Mildly outside-range numbers can reflect cycle day, fasting state, hydration, or recent illness. Review extracted fields with your doctor before making decisions.',
        ),
      ],
      references: [
        'Sample educational content — medical report literacy.',
      ],
    ),
    EducationalArticle(
      id: 'art-7',
      title: 'Preparing for Your Gynecologist Visit',
      category: 'Reproductive Health',
      summary:
          'A calm 5-minute checklist to turn scattered symptoms and PDFs into a focused consultation.',
      readTimeMinutes: 3,
      tags: ['Consultation', 'Health Passport'],
      sections: [
        ArticleSection(
          heading: 'Bring a timeline, not just memory',
          body:
              'Exporting a VEYA Health Passport PDF helps you summarize your top 3 concerns, current supplements or medications, and recent lab dates clearly.',
        ),
        ArticleSection(
          heading: 'Helpful questions to ask',
          body:
              'Consider asking: "What other conditions could explain these symptoms?", "Which tests are genuinely necessary now?", and "When should I follow up if symptoms shift?"',
        ),
      ],
      references: [
        'Sample educational content — patient consultation preparation.',
      ],
    ),
    EducationalArticle(
      id: 'art-8',
      title: 'Frequently Asked Questions about VEYA',
      category: 'FAQ',
      summary:
          'How demo data works, how privacy is handled, and what future hardware integration looks like.',
      readTimeMinutes: 3,
      tags: ['FAQ', 'Privacy'],
      sections: [
        ArticleSection(
          heading: 'Can VEYA diagnose PCOS or perimenopause?',
          body:
              'No. VEYA is designed to organize health context, educate, and prepare you for clinical conversations. All prototype readings are clearly labeled DEMO DATA.',
        ),
        ArticleSection(
          heading: 'How is my sensitive health information handled?',
          body:
              'Your onboarding profile and records stay stored locally in this prototype, passwords are hashed rather than saved in plain text, and sharing records requires explicit user action.',
        ),
      ],
      references: [
        'VEYA Prototype Product Documentation (v1.0).',
      ],
    ),
  ];

  static const List<String> pcosSymptomOptions = [
    'Irregular cycle spacing',
    'Hormonal acne flare',
    'Fatigue / low energy',
    'Excess facial/body hair',
    'Hair thinning',
    'Weight fluctuations',
    'Sugar cravings',
    'Bloating',
  ];

  static const List<String> perimenopauseSymptomOptions = [
    'Hot flush',
    'Night sweat / warmth',
    'Restless sleep',
    'Mood shift / irritability',
    'Brain fog / focus dip',
    'Energy dip',
    'Joint stiffness',
    'Cycle pattern change',
  ];

  static const List<String> suggestedAssistantQuestions = [
    'What does FSH do?',
    'What is the difference between PCOS and PCOD?',
    'What is perimenopause?',
    'Why can hormone readings fluctuate?',
    'What should I discuss with my gynecologist?',
    'What does my laboratory report terminology mean?',
  ];
}
