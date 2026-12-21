import '../../data/models/health_records.dart';

/// Modular AI educational assistant service abstraction.
/// Designed so a medically reviewed RAG backend or LLM API can replace
/// [LocalEducationalAssistantService] seamlessly.
abstract class AssistantService {
  Future<AssistantMessage> ask({
    required String question,
    required String languageCode,
  });
}

class LocalEducationalAssistantService implements AssistantService {
  @override
  Future<AssistantMessage> ask({
    required String question,
    required String languageCode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 520));
    final q = question.toLowerCase();

    final reply = _resolveResponse(q, languageCode);
    return AssistantMessage(
      id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
      text: reply.body,
      isUser: false,
      timestamp: DateTime.now(),
      followUpSuggestions: reply.followUps,
      disclaimer: languageCode == 'hi'
          ? 'केवल शैक्षिक जानकारी। निदान या उपचार के लिए योग्य डॉक्टर से परामर्श लें।'
          : languageCode == 'mr'
              ? 'फक्त शैक्षणिक माहिती. निदान किंवा उपचारांसाठी पात्र डॉक्टरांचा सल्ला घ्या.'
              : 'Educational information only — not a diagnosis, prescription, or reference range.',
    );
  }

  _AssistantReply _resolveResponse(String q, String lang) {
    if (q.contains('fsh')) {
      return const _AssistantReply(
        body:
            'FSH (Follicle-Stimulating Hormone) is released by the pituitary gland and signals the ovaries to help follicles grow.\n\n'
            'During perimenopause, FSH levels can swing noticeably from one week to another. Because of this natural fluctuation, clinicians do not rely on a single urine or blood FSH reading alone to confirm perimenopause — they consider your age, symptom patterns, and medical history together.',
        followUps: [
          'What is perimenopause?',
          'Why can hormone readings fluctuate?',
          'What should I discuss with my gynecologist?',
        ],
      );
    }
    if (q.contains('pcos') && q.contains('pcod')) {
      return const _AssistantReply(
        body:
            'In India, both terms are commonly used:\n\n'
            '• PCOD (Polycystic Ovarian Disease) is often used informally to describe ovaries with multiple small follicles and irregular cycles.\n'
            '• PCOS (Polycystic Ovary Syndrome) is the internationally recognized medical term describing a broader endocrine and metabolic condition.\n\n'
            'No single urine test strip diagnoses either one. Clinicians evaluate cycle patterns, androgen-related symptoms or blood tests, and imaging when appropriate, while ruling out thyroid or other causes.',
        followUps: [
          'What should I discuss with my gynecologist?',
          'Why can hormone readings fluctuate?',
        ],
      );
    }
    if (q.contains('perimenopause') || q.contains('hot flush') || q.contains('menopause')) {
      return const _AssistantReply(
        body:
            'Perimenopause is the gradual transitional phase leading up to menopause. It can span several years and involves shifting estrogen and progesterone patterns rather than a straight-line drop.\n\n'
            'Experiences vary widely and can include hot flushes, night sweats, lighter or heavier cycles, fragmented sleep, joint stiffness, or mood shifts. Tracking symptoms over time helps clinicians tailor supportive care.',
        followUps: [
          'What does FSH do?',
          'What should I discuss with my gynecologist?',
        ],
      );
    }
    if (q.contains('fluctuat') || q.contains('vary') || q.contains('lh')) {
      return const _AssistantReply(
        body:
            'Reproductive hormone levels move in pulses throughout the day and across the cycle. Hydration (for urine strips), sleep quality, acute stress, certain medications, and cycle timing can all shift a reading.\n\n'
            'That is why tracking multiple observations alongside symptoms gives better context than reacting to one isolated reading.',
        followUps: [
          'What does FSH do?',
          'What does my laboratory report terminology mean?',
        ],
      );
    }
    if (q.contains('gynecolog') || q.contains('doctor') || q.contains('discuss') || q.contains('consult')) {
      return const _AssistantReply(
        body:
            'Helpful points to bring to your consultation:\n\n'
            '1. Any changes in cycle spacing, flow, or unexpected bleeding.\n'
            '2. Non-period symptoms such as sleep changes, hot flushes, fatigue, acne, or hair shifts.\n'
            '3. Current medications, supplements, and family history.\n'
            '4. Copies of previous pathology reports with their original printed reference ranges.\n\n'
            'You can export a clean PDF summary anytime from My Health → Health Passport.',
        followUps: [
          'What does my laboratory report terminology mean?',
          'What is the difference between PCOS and PCOD?',
        ],
      );
    }
    if (q.contains('report') || q.contains('terminology') || q.contains('lab') || q.contains('range')) {
      return const _AssistantReply(
        body:
            'Common lab terms explained simply:\n\n'
            '• Reference Interval: The range reported by that specific laboratory for a healthy comparison group — never swap ranges between different labs.\n'
            '• TSH: Thyroid-stimulating hormone, often checked when cycles or energy shift.\n'
            '• HbA1c: Reflects average blood sugar over roughly 2 to 3 months.\n'
            '• Ferritin: Reflects stored iron reserves in the body.\n\n'
            'Because context matters, always review exact numbers with your prescribing doctor.',
        followUps: [
          'Why can hormone readings fluctuate?',
          'What should I discuss with my gynecologist?',
        ],
      );
    }

    return const _AssistantReply(
      body:
          'I can help explain hormonal health concepts, common lab terminology, PCOS vs PCOD, perimenopause experiences, and questions for your gynecologist.\n\n'
          'I cannot diagnose conditions, interpret personal test values clinically, or recommend prescriptions. Try choosing one of the suggested topics below.',
      followUps: [
        'What does FSH do?',
        'What is the difference between PCOS and PCOD?',
        'What is perimenopause?',
      ],
    );
  }
}

class _AssistantReply {
  const _AssistantReply({required this.body, required this.followUps});
  final String body;
  final List<String> followUps;
}
