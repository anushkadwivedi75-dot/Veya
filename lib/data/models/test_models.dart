enum TestCategory { pcos, perimenopause }

extension TestCategoryX on TestCategory {
  String get label {
    switch (this) {
      case TestCategory.pcos:
        return 'PCOS-Related';
      case TestCategory.perimenopause:
        return 'Perimenopause-Related';
    }
  }
}

class Biomarker {
  const Biomarker({
    required this.id,
    required this.code,
    required this.name,
    required this.summary,
    required this.whatItRepresents,
    required this.defaultUnit,
    required this.referenceNote,
    required this.limitations,
  });

  final String id;
  final String code;
  final String name;
  final String summary;
  final String whatItRepresents;
  final String defaultUnit;
  final String referenceNote;
  final String limitations;
}

class TestType {
  const TestType({
    required this.id,
    required this.category,
    required this.title,
    required this.shortTitle,
    required this.subtitle,
    required this.description,
    required this.biomarkers,
    required this.preparationSteps,
    required this.limitations,
    required this.readWindowMinutes,
  });

  final String id;
  final TestCategory category;
  final String title;
  final String shortTitle;
  final String subtitle;
  final String description;
  final List<Biomarker> biomarkers;
  final List<String> preparationSteps;
  final List<String> limitations;
  final String readWindowMinutes;
}

enum ReadingTone { neutral, calm, watch }

class TestRecord {
  const TestRecord({
    required this.id,
    required this.testTypeId,
    required this.testName,
    required this.category,
    required this.biomarkerCode,
    required this.biomarkerName,
    required this.recordedValue,
    required this.unit,
    required this.qualitativeLabel,
    required this.referenceInfo,
    required this.interpretation,
    required this.limitations,
    required this.timestamp,
    this.isDemoData = true,
    this.tone = ReadingTone.neutral,
    this.lineIntensity = 0.55,
    this.imagePath,
    this.imageQualityScore,
    this.notes = '',
  });

  final String id;
  final String testTypeId;
  final String testName;
  final TestCategory category;
  final String biomarkerCode;
  final String biomarkerName;
  final double? recordedValue;
  final String unit;
  final String qualitativeLabel;
  final String referenceInfo;
  final String interpretation;
  final String limitations;
  final DateTime timestamp;
  final bool isDemoData;
  final ReadingTone tone;
  final double lineIntensity;
  final String? imagePath;
  final double? imageQualityScore;
  final String notes;

  String get formattedResult {
    if (recordedValue == null) return qualitativeLabel;
    final valStr = recordedValue! % 1 == 0
        ? recordedValue!.toStringAsFixed(0)
        : recordedValue!.toStringAsFixed(1);
    return unit.isEmpty ? valStr : '$valStr $unit';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'testTypeId': testTypeId,
        'testName': testName,
        'category': category.name,
        'biomarkerCode': biomarkerCode,
        'biomarkerName': biomarkerName,
        'recordedValue': recordedValue,
        'unit': unit,
        'qualitativeLabel': qualitativeLabel,
        'referenceInfo': referenceInfo,
        'interpretation': interpretation,
        'limitations': limitations,
        'timestamp': timestamp.toIso8601String(),
        'isDemoData': isDemoData,
        'tone': tone.name,
        'lineIntensity': lineIntensity,
        'imagePath': imagePath,
        'imageQualityScore': imageQualityScore,
        'notes': notes,
      };

  factory TestRecord.fromJson(Map<String, dynamic> json) => TestRecord(
        id: json['id'] as String,
        testTypeId: json['testTypeId'] as String,
        testName: json['testName'] as String,
        category: TestCategory.values.firstWhere(
          (e) => e.name == json['category'],
          orElse: () => TestCategory.pcos,
        ),
        biomarkerCode: json['biomarkerCode'] as String,
        biomarkerName: json['biomarkerName'] as String,
        recordedValue: (json['recordedValue'] as num?)?.toDouble(),
        unit: json['unit'] as String? ?? '',
        qualitativeLabel: json['qualitativeLabel'] as String? ?? 'Recorded',
        referenceInfo: json['referenceInfo'] as String? ?? '',
        interpretation: json['interpretation'] as String? ?? '',
        limitations: json['limitations'] as String? ?? '',
        timestamp: DateTime.parse(json['timestamp'] as String),
        isDemoData: json['isDemoData'] as bool? ?? true,
        tone: ReadingTone.values.firstWhere(
          (e) => e.name == json['tone'],
          orElse: () => ReadingTone.neutral,
        ),
        lineIntensity: (json['lineIntensity'] as num?)?.toDouble() ?? 0.55,
        imagePath: json['imagePath'] as String?,
        imageQualityScore: (json['imageQualityScore'] as num?)?.toDouble(),
        notes: json['notes'] as String? ?? '',
      );
}
