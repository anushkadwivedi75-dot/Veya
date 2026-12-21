import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/services/assistant_service.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/image_processing_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/ocr_report_service.dart';
import '../models/health_records.dart';
import '../models/test_models.dart';
import '../models/user_profile.dart';
import '../repositories/demo_data.dart';
import '../../core/widgets/accessibility_helpers.dart';

/// Overridden at startup in main.dart with the real SharedPreferences instance.
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

// ─────────────────────────────────────────────────────────────────────────────
// Service Providers (Dependency Injection Abstractions)
// ─────────────────────────────────────────────────────────────────────────────

final authServiceProvider = Provider<AuthService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final memory = <String, String>{};
  return LocalAuthService(
    read: (k) async => prefs?.getString(k) ?? memory[k],
    write: (k, v) async {
      if (prefs != null) {
        await prefs.setString(k, v);
      } else {
        memory[k] = v;
      }
    },
    remove: (k) async {
      if (prefs != null) {
        await prefs.remove(k);
      } else {
        memory.remove(k);
      }
    },
  );
});

final imageProcessingServiceProvider = Provider<ImageProcessingService>(
  (ref) => PrototypeStripProcessingService(),
);

final ocrReportServiceProvider = Provider<OcrReportService>(
  (ref) => MockOcrReportService(),
);

final assistantServiceProvider = Provider<AssistantService>(
  (ref) => LocalEducationalAssistantService(),
);

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => LocalNotificationService(),
);

// ─────────────────────────────────────────────────────────────────────────────
// Theme & Language Providers
// ─────────────────────────────────────────────────────────────────────────────

class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _key = 'veya_theme_mode_v1';

  @override
  ThemeMode build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs?.getString(_key);
    switch (raw) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      default:
        return ThemeMode.light;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs?.setString(_key, mode.name);
  }

  Future<void> toggle() async {
    await setThemeMode(
      state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
    );
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class LanguageNotifier extends Notifier<String> {
  static const _key = 'veya_language_v1';

  @override
  String build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs?.getString(_key) ?? 'en';
  }

  Future<void> setLanguage(String code) async {
    state = code;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs?.setString(_key, code);
  }
}

final languageProvider = NotifierProvider<LanguageNotifier, String>(
  LanguageNotifier.new,
);

// ─────────────────────────────────────────────────────────────────────────────
// Accessibility Preferences (Tremor Control & Blind / Screen-Reader Mode)
// ─────────────────────────────────────────────────────────────────────────────

class AccessibilityNotifier extends Notifier<AccessibilityPreferences> {
  static const _key = 'veya_accessibility_prefs_v1';

  @override
  AccessibilityPreferences build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs?.getString(_key);
    if (raw != null && raw.isNotEmpty) {
      try {
        return AccessibilityPreferences.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
      } catch (_) {}
    }
    return const AccessibilityPreferences();
  }

  Future<void> _save() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs?.setString(_key, jsonEncode(state.toJson()));
  }

  Future<void> setTremorControl(bool enabled) async {
    state = state.copyWith(tremorControl: enabled);
    await _save();
  }

  Future<void> setBlindAccessibility(bool enabled) async {
    state = state.copyWith(blindAccessibility: enabled);
    await _save();
  }

  Future<void> update(AccessibilityPreferences next) async {
    state = next;
    await _save();
  }
}

final accessibilityProvider =
    NotifierProvider<AccessibilityNotifier, AccessibilityPreferences>(
  AccessibilityNotifier.new,
);

// ─────────────────────────────────────────────────────────────────────────────
// Session / Auth / Profile State
// ─────────────────────────────────────────────────────────────────────────────

class AppSessionState {
  const AppSessionState({
    required this.isAuthenticated,
    required this.profile,
    required this.consents,
  });

  final bool isAuthenticated;
  final UserProfile profile;
  final List<ConsentRecord> consents;

  AppSessionState copyWith({
    bool? isAuthenticated,
    UserProfile? profile,
    List<ConsentRecord>? consents,
  }) {
    return AppSessionState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      profile: profile ?? this.profile,
      consents: consents ?? this.consents,
    );
  }
}

class SessionNotifier extends Notifier<AppSessionState> {
  static const _authKey = 'veya_is_authenticated_v1';
  static const _profileKey = 'veya_user_profile_v1';
  static const _consentsKey = 'veya_consents_v1';

  @override
  AppSessionState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final isAuth = prefs?.getBool(_authKey) ?? false;

    UserProfile profile = DemoData.demoUser;
    final profileRaw = prefs?.getString(_profileKey);
    if (profileRaw != null && profileRaw.isNotEmpty) {
      try {
        profile = UserProfile.fromJson(
          jsonDecode(profileRaw) as Map<String, dynamic>,
        );
      } catch (_) {}
    }

    List<ConsentRecord> consents = _defaultConsents();
    final consentRaw = prefs?.getString(_consentsKey);
    if (consentRaw != null && consentRaw.isNotEmpty) {
      try {
        final list = jsonDecode(consentRaw) as List<dynamic>;
        consents = list
            .map((e) => ConsentRecord.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    return AppSessionState(
      isAuthenticated: isAuth,
      profile: profile,
      consents: consents,
    );
  }

  List<ConsentRecord> _defaultConsents() => [
        ConsentRecord(
          id: 'consent-health-storage',
          type: 'Sensitive Health Data Storage',
          granted: true,
          updatedAt: DateTime.now(),
          description:
              'Store hormone test logs, symptoms, and uploaded reports locally so you can track longitudinal health records.',
        ),
        ConsentRecord(
          id: 'consent-insights',
          type: 'Contextual Pattern Insights',
          granted: true,
          updatedAt: DateTime.now(),
          description:
              'Generate non-diagnostic observations comparing your logged entries and symptoms.',
        ),
        ConsentRecord(
          id: 'consent-sharing',
          type: 'Clinician PDF Sharing',
          granted: false,
          updatedAt: DateTime.now(),
          description:
              'Export or share records with a healthcare professional only after your explicit review and action.',
        ),
      ];

  Future<void> _persist() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs?.setBool(_authKey, state.isAuthenticated);
    await prefs?.setString(_profileKey, jsonEncode(state.profile.toJson()));
    await prefs?.setString(
      _consentsKey,
      jsonEncode(state.consents.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> signInAsDemo() async {
    state = state.copyWith(
      isAuthenticated: true,
      profile: DemoData.demoUser.copyWith(onboardingCompleted: true),
    );
    await _persist();
  }

  Future<void> completeAuth({
    required String userId,
    required String name,
    required String email,
    required bool isNewUser,
  }) async {
    final updated = UserProfile(
      id: userId,
      name: name,
      email: email,
      preferredLanguage: ref.read(languageProvider),
      primaryInterest: isNewUser ? HealthInterest.general : state.profile.primaryInterest,
      onboardingCompleted: !isNewUser,
      createdAt: DateTime.now(),
    );
    state = state.copyWith(isAuthenticated: true, profile: updated);
    await _persist();
  }

  Future<void> updateProfile(UserProfile profile) async {
    state = state.copyWith(profile: profile);
    if (profile.preferredLanguage != ref.read(languageProvider)) {
      await ref.read(languageProvider.notifier).setLanguage(profile.preferredLanguage);
    }
    await _persist();
  }

  Future<void> completeOnboarding(UserProfile profile) async {
    state = state.copyWith(
      isAuthenticated: true,
      profile: profile.copyWith(onboardingCompleted: true),
    );
    await ref.read(languageProvider.notifier).setLanguage(profile.preferredLanguage);
    await _persist();
  }

  Future<void> toggleConsent(String id, bool granted) async {
    final updated = state.consents
        .map((c) => c.id == id ? c.copyWith(granted: granted, updatedAt: DateTime.now()) : c)
        .toList();
    state = state.copyWith(consents: updated);
    await _persist();
  }

  Future<void> logout() async {
    await ref.read(authServiceProvider).logout();
    state = state.copyWith(isAuthenticated: false);
    await _persist();
  }

  Future<void> resetAllUserData() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs?.clear();
    ref.read(testRecordsProvider.notifier).replaceAll(DemoData.initialTestRecords());
    ref.read(symptomsProvider.notifier).replaceAll(DemoData.initialSymptoms());
    ref.read(reportsProvider.notifier).replaceAll(DemoData.initialReports());
    ref.read(consultationsProvider.notifier).replaceAll(DemoData.initialConsultations());
    state = AppSessionState(
      isAuthenticated: false,
      profile: DemoData.demoUser.copyWith(onboardingCompleted: false),
      consents: _defaultConsents(),
    );
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, AppSessionState>(
  SessionNotifier.new,
);

// ─────────────────────────────────────────────────────────────────────────────
// Test Records Provider
// ─────────────────────────────────────────────────────────────────────────────

class TestRecordsNotifier extends Notifier<List<TestRecord>> {
  static const _key = 'veya_test_records_v1';

  @override
  List<TestRecord> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs?.getString(_key);
    if (raw != null && raw.isNotEmpty) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        return list
            .map((e) => TestRecord.fromJson(e as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      } catch (_) {}
    }
    return DemoData.initialTestRecords()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  Future<void> _save() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs?.setString(
      _key,
      jsonEncode(state.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> addRecord(TestRecord record) async {
    state = [record, ...state]..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    await _save();
  }

  Future<void> deleteRecord(String id) async {
    state = state.where((r) => r.id != id).toList();
    await _save();
  }

  Future<void> replaceAll(List<TestRecord> records) async {
    state = [...records]..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    await _save();
  }
}

final testRecordsProvider = NotifierProvider<TestRecordsNotifier, List<TestRecord>>(
  TestRecordsNotifier.new,
);

// ─────────────────────────────────────────────────────────────────────────────
// Symptoms Provider
// ─────────────────────────────────────────────────────────────────────────────

class SymptomsNotifier extends Notifier<List<SymptomEntry>> {
  static const _key = 'veya_symptoms_v1';

  @override
  List<SymptomEntry> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs?.getString(_key);
    if (raw != null && raw.isNotEmpty) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        return list
            .map((e) => SymptomEntry.fromJson(e as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      } catch (_) {}
    }
    return DemoData.initialSymptoms()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  Future<void> _save() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs?.setString(
      _key,
      jsonEncode(state.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> addSymptom(SymptomEntry entry) async {
    state = [entry, ...state]..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    await _save();
  }

  Future<void> deleteSymptom(String id) async {
    state = state.where((s) => s.id != id).toList();
    await _save();
  }

  Future<void> replaceAll(List<SymptomEntry> entries) async {
    state = [...entries]..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    await _save();
  }
}

final symptomsProvider = NotifierProvider<SymptomsNotifier, List<SymptomEntry>>(
  SymptomsNotifier.new,
);

// ─────────────────────────────────────────────────────────────────────────────
// Medical Reports Provider
// ─────────────────────────────────────────────────────────────────────────────

class ReportsNotifier extends Notifier<List<MedicalReport>> {
  static const _key = 'veya_reports_v1';

  @override
  List<MedicalReport> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs?.getString(_key);
    if (raw != null && raw.isNotEmpty) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        return list
            .map((e) => MedicalReport.fromJson(e as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => b.reportDate.compareTo(a.reportDate));
      } catch (_) {}
    }
    return DemoData.initialReports()
      ..sort((a, b) => b.reportDate.compareTo(a.reportDate));
  }

  Future<void> _save() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs?.setString(
      _key,
      jsonEncode(state.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> addReport(MedicalReport report) async {
    state = [report, ...state]
      ..sort((a, b) => b.reportDate.compareTo(a.reportDate));
    await _save();
  }

  Future<void> updateReport(MedicalReport updated) async {
    state = state.map((r) => r.id == updated.id ? updated : r).toList();
    await _save();
  }

  Future<void> deleteReport(String id) async {
    state = state.where((r) => r.id != id).toList();
    await _save();
  }

  Future<void> replaceAll(List<MedicalReport> reports) async {
    state = [...reports]..sort((a, b) => b.reportDate.compareTo(a.reportDate));
    await _save();
  }
}

final reportsProvider = NotifierProvider<ReportsNotifier, List<MedicalReport>>(
  ReportsNotifier.new,
);

// ─────────────────────────────────────────────────────────────────────────────
// Consultations Provider
// ─────────────────────────────────────────────────────────────────────────────

class ConsultationsNotifier extends Notifier<List<ConsultationRecord>> {
  static const _key = 'veya_consultations_v1';

  @override
  List<ConsultationRecord> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs?.getString(_key);
    if (raw != null && raw.isNotEmpty) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        return list
            .map((e) => ConsultationRecord.fromJson(e as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
      } catch (_) {}
    }
    return DemoData.initialConsultations();
  }

  Future<void> _save() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs?.setString(
      _key,
      jsonEncode(state.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> addConsultation(ConsultationRecord record) async {
    state = [record, ...state]..sort((a, b) => b.date.compareTo(a.date));
    await _save();
  }

  Future<void> deleteConsultation(String id) async {
    state = state.where((c) => c.id != id).toList();
    await _save();
  }

  Future<void> replaceAll(List<ConsultationRecord> records) async {
    state = [...records]..sort((a, b) => b.date.compareTo(a.date));
    await _save();
  }
}

final consultationsProvider =
    NotifierProvider<ConsultationsNotifier, List<ConsultationRecord>>(
  ConsultationsNotifier.new,
);

// ─────────────────────────────────────────────────────────────────────────────
// Combined Chronological Health Timeline
// ─────────────────────────────────────────────────────────────────────────────

final healthTimelineProvider = Provider<List<HealthEvent>>((ref) {
  final tests = ref.watch(testRecordsProvider);
  final symptoms = ref.watch(symptomsProvider);
  final reports = ref.watch(reportsProvider);
  final consultations = ref.watch(consultationsProvider);

  final events = <HealthEvent>[
    ...tests.map(
      (t) => HealthEvent(
        id: 'ev-${t.id}',
        type: HealthEventType.test,
        title: '${t.biomarkerCode} · ${t.formattedResult}',
        subtitle: t.testName,
        timestamp: t.timestamp,
        isDemoData: t.isDemoData,
        referenceId: t.id,
      ),
    ),
    ...symptoms.map(
      (s) => HealthEvent(
        id: 'ev-${s.id}',
        type: HealthEventType.symptom,
        title: s.symptom,
        subtitle: 'Severity ${s.severity}/5${s.notes.isNotEmpty ? ' · ${s.notes}' : ''}',
        timestamp: s.timestamp,
        isDemoData: s.isDemoData,
        referenceId: s.id,
      ),
    ),
    ...reports.map(
      (r) => HealthEvent(
        id: 'ev-${r.id}',
        type: HealthEventType.report,
        title: r.title,
        subtitle: '${r.labName} (${r.fileType})',
        timestamp: r.reportDate,
        isDemoData: r.isDemoData,
        referenceId: r.id,
      ),
    ),
    ...consultations.map(
      (c) => HealthEvent(
        id: 'ev-${c.id}',
        type: HealthEventType.consultation,
        title: c.clinicianName,
        subtitle: c.specialty,
        timestamp: c.date,
        isDemoData: c.isDemoData,
        referenceId: c.id,
      ),
    ),
  ]..sort((a, b) => b.timestamp.compareTo(a.timestamp));

  return events;
});

// ─────────────────────────────────────────────────────────────────────────────
// Veya Assist Conversation Provider
// ─────────────────────────────────────────────────────────────────────────────

class AssistantChatNotifier extends Notifier<List<AssistantMessage>> {
  @override
  List<AssistantMessage> build() {
    // Watching languageProvider ensures switching EN <-> HI <-> MR immediately
    // switches the entire chat welcome message and suggested questions!
    final lang = ref.watch(languageProvider);
    final service = ref.read(assistantServiceProvider);
    return [service.buildWelcomeMessage(lang)];
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final userMsg = AssistantMessage(
      id: 'u-${DateTime.now().millisecondsSinceEpoch}',
      text: trimmed,
      isUser: true,
      timestamp: DateTime.now(),
    );
    state = [...state, userMsg];

    final lang = ref.read(languageProvider);
    final reply = await ref
        .read(assistantServiceProvider)
        .ask(question: trimmed, languageCode: lang);
    state = [...state, reply];
  }

  void clear() {
    final lang = ref.read(languageProvider);
    state = [ref.read(assistantServiceProvider).buildWelcomeMessage(lang)];
  }
}

final assistantChatProvider =
    NotifierProvider<AssistantChatNotifier, List<AssistantMessage>>(
  AssistantChatNotifier.new,
);
