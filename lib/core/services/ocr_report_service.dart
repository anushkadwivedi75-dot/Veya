import '../../data/models/health_records.dart';

/// Modular OCR & lab-terminology explanation service abstraction.
/// Connect Google ML Kit, AWS Textract, Azure Document Intelligence, or
/// a FastAPI OCR microservice here in production.
abstract class OcrReportService {
  Future<MedicalReport> processUploadedReport({
    required String title,
    required String labName,
    required String fileName,
    required String fileType,
    String? filePath,
  });
}

class MockOcrReportService implements OcrReportService {
  @override
  Future<MedicalReport> processUploadedReport({
    required String title,
    required String labName,
    required String fileName,
    required String fileType,
    String? filePath,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final id = 'rep-${DateTime.now().millisecondsSinceEpoch}';

    // Honest prototype behavior: never invent clinical patient lab numbers.
    // Provide structured fields flagged for user verification / manual entry.
    return MedicalReport(
      id: id,
      title: title.trim().isEmpty ? 'Uploaded Laboratory Report' : title.trim(),
      labName: labName.trim().isEmpty ? 'External Lab (Unverified)' : labName.trim(),
      fileType: fileType,
      fileName: fileName,
      filePath: filePath,
      reportDate: DateTime.now(),
      uploadedAt: DateTime.now(),
      isDemoData: true,
      ocrCompleted: true,
      aiSummary:
          'OCR API is not connected in this prototype. Rather than fabricating values, VEYA prepared editable rows so you can enter your exact printed values, units, and laboratory reference ranges for safekeeping.',
      extractedFields: [
        ExtractedLabField(
          id: '$id-f1',
          testName: 'Marker / Test Name',
          value: '',
          unit: '',
          referenceRange: 'Enter from printed report',
          plainLanguageNote:
              'Tap edit to record the exact test name and value shown on your laboratory PDF or image.',
          needsReview: true,
        ),
        ExtractedLabField(
          id: '$id-f2',
          testName: 'Additional Marker (Optional)',
          value: '',
          unit: '',
          referenceRange: 'Enter from printed report',
          plainLanguageNote:
              'Never compare lab results against ranges from another center or online article.',
          needsReview: true,
        ),
      ],
    );
  }
}
