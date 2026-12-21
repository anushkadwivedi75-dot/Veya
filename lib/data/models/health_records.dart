enum SymptomDomain { general, pcos, perimenopause }

class SymptomEntry {
  const SymptomEntry({
    required this.id,
    required this.domain,
    required this.symptom,
    required this.severity,
    required this.timestamp,
    this.notes = '',
    this.sleepHours,
    this.energyLevel,
    this.moodLabel,
    this.cycleNote,
    this.isDemoData = false,
  });

  final String id;
  final SymptomDomain domain;
  final String symptom;
  final int severity; // 1 (mild) to 5 (pronounced)
  final DateTime timestamp;
  final String notes;
  final double? sleepHours;
  final int? energyLevel; // 1 to 5
  final String? moodLabel;
  final String? cycleNote;
  final bool isDemoData;

  Map<String, dynamic> toJson() => {
        'id': id,
        'domain': domain.name,
        'symptom': symptom,
        'severity': severity,
        'timestamp': timestamp.toIso8601String(),
        'notes': notes,
        'sleepHours': sleepHours,
        'energyLevel': energyLevel,
        'moodLabel': moodLabel,
        'cycleNote': cycleNote,
        'isDemoData': isDemoData,
      };

  factory SymptomEntry.fromJson(Map<String, dynamic> json) => SymptomEntry(
        id: json['id'] as String,
        domain: SymptomDomain.values.firstWhere(
          (e) => e.name == json['domain'],
          orElse: () => SymptomDomain.general,
        ),
        symptom: json['symptom'] as String,
        severity: (json['severity'] as num?)?.toInt() ?? 2,
        timestamp: DateTime.parse(json['timestamp'] as String),
        notes: json['notes'] as String? ?? '',
        sleepHours: (json['sleepHours'] as num?)?.toDouble(),
        energyLevel: (json['energyLevel'] as num?)?.toInt(),
        moodLabel: json['moodLabel'] as String?,
        cycleNote: json['cycleNote'] as String?,
        isDemoData: json['isDemoData'] as bool? ?? false,
      );
}

class ExtractedLabField {
  const ExtractedLabField({
    required this.id,
    required this.testName,
    required this.value,
    required this.unit,
    required this.referenceRange,
    required this.plainLanguageNote,
    this.needsReview = false,
  });

  final String id;
  final String testName;
  final String value;
  final String unit;
  final String referenceRange;
  final String plainLanguageNote;
  final bool needsReview;

  ExtractedLabField copyWith({
    String? testName,
    String? value,
    String? unit,
    String? referenceRange,
    String? plainLanguageNote,
    bool? needsReview,
  }) {
    return ExtractedLabField(
      id: id,
      testName: testName ?? this.testName,
      value: value ?? this.value,
      unit: unit ?? this.unit,
      referenceRange: referenceRange ?? this.referenceRange,
      plainLanguageNote: plainLanguageNote ?? this.plainLanguageNote,
      needsReview: needsReview ?? this.needsReview,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'testName': testName,
        'value': value,
        'unit': unit,
        'referenceRange': referenceRange,
        'plainLanguageNote': plainLanguageNote,
        'needsReview': needsReview,
      };

  factory ExtractedLabField.fromJson(Map<String, dynamic> json) =>
      ExtractedLabField(
        id: json['id'] as String,
        testName: json['testName'] as String,
        value: json['value'] as String,
        unit: json['unit'] as String,
        referenceRange: json['referenceRange'] as String,
        plainLanguageNote: json['plainLanguageNote'] as String,
        needsReview: json['needsReview'] as bool? ?? false,
      );
}

class MedicalReport {
  const MedicalReport({
    required this.id,
    required this.title,
    required this.labName,
    required this.fileType,
    required this.reportDate,
    required this.uploadedAt,
    required this.extractedFields,
    this.filePath,
    this.fileName = '',
    this.aiSummary = '',
    this.isDemoData = false,
    this.ocrCompleted = true,
  });

  final String id;
  final String title;
  final String labName;
  final String fileType; // PDF, IMAGE
  final DateTime reportDate;
  final DateTime uploadedAt;
  final List<ExtractedLabField> extractedFields;
  final String? filePath;
  final String fileName;
  final String aiSummary;
  final bool isDemoData;
  final bool ocrCompleted;

  MedicalReport copyWith({
    String? title,
    String? labName,
    List<ExtractedLabField>? extractedFields,
    String? aiSummary,
  }) {
    return MedicalReport(
      id: id,
      title: title ?? this.title,
      labName: labName ?? this.labName,
      fileType: fileType,
      reportDate: reportDate,
      uploadedAt: uploadedAt,
      extractedFields: extractedFields ?? this.extractedFields,
      filePath: filePath,
      fileName: fileName,
      aiSummary: aiSummary ?? this.aiSummary,
      isDemoData: isDemoData,
      ocrCompleted: ocrCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'labName': labName,
        'fileType': fileType,
        'reportDate': reportDate.toIso8601String(),
        'uploadedAt': uploadedAt.toIso8601String(),
        'extractedFields': extractedFields.map((e) => e.toJson()).toList(),
        'filePath': filePath,
        'fileName': fileName,
        'aiSummary': aiSummary,
        'isDemoData': isDemoData,
        'ocrCompleted': ocrCompleted,
      };

  factory MedicalReport.fromJson(Map<String, dynamic> json) => MedicalReport(
        id: json['id'] as String,
        title: json['title'] as String,
        labName: json['labName'] as String? ?? 'External Laboratory',
        fileType: json['fileType'] as String? ?? 'PDF',
        reportDate: DateTime.parse(json['reportDate'] as String),
        uploadedAt: DateTime.parse(json['uploadedAt'] as String),
        extractedFields: (json['extractedFields'] as List<dynamic>? ?? [])
            .map((e) => ExtractedLabField.fromJson(e as Map<String, dynamic>))
            .toList(),
        filePath: json['filePath'] as String?,
        fileName: json['fileName'] as String? ?? '',
        aiSummary: json['aiSummary'] as String? ?? '',
        isDemoData: json['isDemoData'] as bool? ?? false,
        ocrCompleted: json['ocrCompleted'] as bool? ?? true,
      );
}

class ConsultationRecord {
  const ConsultationRecord({
    required this.id,
    required this.clinicianName,
    required this.specialty,
    required this.date,
    required this.notes,
    this.questionsPrepared = const [],
    this.isDemoData = false,
  });

  final String id;
  final String clinicianName;
  final String specialty;
  final DateTime date;
  final String notes;
  final List<String> questionsPrepared;
  final bool isDemoData;

  Map<String, dynamic> toJson() => {
        'id': id,
        'clinicianName': clinicianName,
        'specialty': specialty,
        'date': date.toIso8601String(),
        'notes': notes,
        'questionsPrepared': questionsPrepared,
        'isDemoData': isDemoData,
      };

  factory ConsultationRecord.fromJson(Map<String, dynamic> json) =>
      ConsultationRecord(
        id: json['id'] as String,
        clinicianName: json['clinicianName'] as String,
        specialty: json['specialty'] as String,
        date: DateTime.parse(json['date'] as String),
        notes: json['notes'] as String,
        questionsPrepared: (json['questionsPrepared'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
        isDemoData: json['isDemoData'] as bool? ?? false,
      );
}

enum HealthEventType { test, symptom, report, consultation, note }

class HealthEvent {
  const HealthEvent({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.timestamp,
    this.isDemoData = false,
    this.referenceId,
  });

  final String id;
  final HealthEventType type;
  final String title;
  final String subtitle;
  final DateTime timestamp;
  final bool isDemoData;
  final String? referenceId;
}

class EducationalArticle {
  const EducationalArticle({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.readTimeMinutes,
    required this.sections,
    required this.references,
    this.tags = const [],
    this.isDemoEditorial = true,
  });

  final String id;
  final String title;
  final String category;
  final String summary;
  final int readTimeMinutes;
  final List<ArticleSection> sections;
  final List<String> references;
  final List<String> tags;
  final bool isDemoEditorial;
}

class ArticleSection {
  const ArticleSection({required this.heading, required this.body});
  final String heading;
  final String body;
}

class AssistantMessage {
  const AssistantMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.followUpSuggestions = const [],
    this.disclaimer,
  });

  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final List<String> followUpSuggestions;
  final String? disclaimer;
}
