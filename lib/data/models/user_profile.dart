enum HealthInterest {
  pcos,
  perimenopause,
  general,
}

extension HealthInterestX on HealthInterest {
  String get label {
    switch (this) {
      case HealthInterest.pcos:
        return 'PCOS';
      case HealthInterest.perimenopause:
        return 'Perimenopause';
      case HealthInterest.general:
        return 'General Hormonal Health';
    }
  }
}

class ConsentRecord {
  const ConsentRecord({
    required this.id,
    required this.type,
    required this.granted,
    required this.updatedAt,
    required this.description,
  });

  final String id;
  final String type;
  final bool granted;
  final DateTime updatedAt;
  final String description;

  ConsentRecord copyWith({bool? granted, DateTime? updatedAt}) {
    return ConsentRecord(
      id: id,
      type: type,
      granted: granted ?? this.granted,
      updatedAt: updatedAt ?? this.updatedAt,
      description: description,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'granted': granted,
        'updatedAt': updatedAt.toIso8601String(),
        'description': description,
      };

  factory ConsentRecord.fromJson(Map<String, dynamic> json) => ConsentRecord(
        id: json['id'] as String,
        type: json['type'] as String,
        granted: json['granted'] as bool,
        updatedAt: DateTime.parse(json['updatedAt'] as String),
        description: json['description'] as String,
      );
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.ageGroup = '25-34',
    this.preferredLanguage = 'en',
    this.primaryInterest = HealthInterest.pcos,
    this.reportedSymptoms = const [],
    this.clinicianConfirmedDiagnosis = '',
    this.medications = const [],
    this.medicalHistoryNotes = '',
    this.onboardingCompleted = false,
    this.healthDataConsent = true,
    this.notificationsEnabled = true,
    this.testRemindersEnabled = true,
    this.educationalUpdatesEnabled = true,
    this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String ageGroup;
  final String preferredLanguage;
  final HealthInterest primaryInterest;
  final List<String> reportedSymptoms;
  final String clinicianConfirmedDiagnosis;
  final List<String> medications;
  final String medicalHistoryNotes;
  final bool onboardingCompleted;
  final bool healthDataConsent;
  final bool notificationsEnabled;
  final bool testRemindersEnabled;
  final bool educationalUpdatesEnabled;
  final DateTime? createdAt;

  String get firstName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'there';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'V';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? ageGroup,
    String? preferredLanguage,
    HealthInterest? primaryInterest,
    List<String>? reportedSymptoms,
    String? clinicianConfirmedDiagnosis,
    List<String>? medications,
    String? medicalHistoryNotes,
    bool? onboardingCompleted,
    bool? healthDataConsent,
    bool? notificationsEnabled,
    bool? testRemindersEnabled,
    bool? educationalUpdatesEnabled,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      ageGroup: ageGroup ?? this.ageGroup,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      primaryInterest: primaryInterest ?? this.primaryInterest,
      reportedSymptoms: reportedSymptoms ?? this.reportedSymptoms,
      clinicianConfirmedDiagnosis:
          clinicianConfirmedDiagnosis ?? this.clinicianConfirmedDiagnosis,
      medications: medications ?? this.medications,
      medicalHistoryNotes: medicalHistoryNotes ?? this.medicalHistoryNotes,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      healthDataConsent: healthDataConsent ?? this.healthDataConsent,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      testRemindersEnabled: testRemindersEnabled ?? this.testRemindersEnabled,
      educationalUpdatesEnabled:
          educationalUpdatesEnabled ?? this.educationalUpdatesEnabled,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'ageGroup': ageGroup,
        'preferredLanguage': preferredLanguage,
        'primaryInterest': primaryInterest.name,
        'reportedSymptoms': reportedSymptoms,
        'clinicianConfirmedDiagnosis': clinicianConfirmedDiagnosis,
        'medications': medications,
        'medicalHistoryNotes': medicalHistoryNotes,
        'onboardingCompleted': onboardingCompleted,
        'healthDataConsent': healthDataConsent,
        'notificationsEnabled': notificationsEnabled,
        'testRemindersEnabled': testRemindersEnabled,
        'educationalUpdatesEnabled': educationalUpdatesEnabled,
        'createdAt': createdAt?.toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        ageGroup: json['ageGroup'] as String? ?? '25-34',
        preferredLanguage: json['preferredLanguage'] as String? ?? 'en',
        primaryInterest: HealthInterest.values.firstWhere(
          (e) => e.name == json['primaryInterest'],
          orElse: () => HealthInterest.general,
        ),
        reportedSymptoms: (json['reportedSymptoms'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
        clinicianConfirmedDiagnosis:
            json['clinicianConfirmedDiagnosis'] as String? ?? '',
        medications: (json['medications'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
        medicalHistoryNotes: json['medicalHistoryNotes'] as String? ?? '',
        onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
        healthDataConsent: json['healthDataConsent'] as bool? ?? true,
        notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
        testRemindersEnabled: json['testRemindersEnabled'] as bool? ?? true,
        educationalUpdatesEnabled:
            json['educationalUpdatesEnabled'] as bool? ?? true,
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'] as String)
            : null,
      );
}
