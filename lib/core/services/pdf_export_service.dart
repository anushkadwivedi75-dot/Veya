import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../data/models/health_records.dart';
import '../../data/models/test_models.dart';
import '../../data/models/user_profile.dart';

/// Generates a clean, clinician-friendly Health Passport PDF summary.
class PdfExportService {
  PdfExportService._();

  static Future<Uint8List> buildHealthPassportPdf({
    required UserProfile profile,
    required List<TestRecord> tests,
    required List<SymptomEntry> symptoms,
    required List<MedicalReport> reports,
    required List<ConsultationRecord> consultations,
    bool includeTests = true,
    bool includeSymptoms = true,
    bool includeReports = true,
    bool includeConsultations = true,
  }) async {
    final doc = pw.Document();
    final dateFmt = DateFormat('dd MMM yyyy');
    final accent = PdfColor.fromHex('#765B91');
    final softBg = PdfColor.fromHex('#F4F0F8');
    final border = PdfColor.fromHex('#E2DAEB');

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) => pw.Container(
          padding: const pw.EdgeInsets.only(bottom: 12),
          decoration: pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: border, width: 1)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'VEYA - HEALTH PASSPORT SUMMARY',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                      color: accent,
                      letterSpacing: 1.2,
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    'Generated ${dateFmt.format(DateTime.now())}',
                    style: const pw.TextStyle(
                      fontSize: 9.5,
                      color: PdfColors.grey700,
                    ),
                  ),
                ],
              ),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#F6ECF2'),
                  borderRadius: pw.BorderRadius.circular(10),
                ),
                child: pw.Text(
                  'DEMO / USER-LOGGED',
                  style: pw.TextStyle(
                    fontSize: 8.5,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromHex('#7E4968'),
                  ),
                ),
              ),
            ],
          ),
        ),
        footer: (context) => pw.Container(
          padding: const pw.EdgeInsets.only(top: 10),
          decoration: pw.BoxDecoration(
            border: pw.Border(top: pw.BorderSide(color: border, width: 0.7)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                child: pw.Text(
                  'Important: VEYA does not diagnose medical conditions. Demo readings are simulated and must not be used for clinical decisions.',
                  style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
                ),
              ),
              pw.Text(
                'Page ${context.pageNumber} of ${context.pagesCount}',
                style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
              ),
            ],
          ),
        ),
        build: (context) => [
          pw.SizedBox(height: 16),
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: softBg,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Personal Health Profile',
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                    color: accent,
                  ),
                ),
                pw.SizedBox(height: 8),
                _kv('Name', profile.name),
                _kv('Age Group', profile.ageGroup),
                _kv('Primary Focus', profile.primaryInterest.label),
                if (profile.clinicianConfirmedDiagnosis.isNotEmpty)
                  _kv(
                    'Clinician-Confirmed Diagnosis (User-Provided)',
                    profile.clinicianConfirmedDiagnosis,
                  ),
                if (profile.medications.isNotEmpty)
                  _kv('Medications / Supplements', profile.medications.join(', ')),
              ],
            ),
          ),
          if (includeTests) ...[
            pw.SizedBox(height: 18),
            _sectionTitle('Recorded Test Entries', accent),
            if (tests.isEmpty)
              pw.Text('No test entries recorded.', style: const pw.TextStyle(fontSize: 10))
            else
              pw.TableHelper.fromTextArray(
                headerDecoration: pw.BoxDecoration(color: softBg),
                headerStyle: pw.TextStyle(
                  fontSize: 9.5,
                  fontWeight: pw.FontWeight.bold,
                  color: accent,
                ),
                cellStyle: const pw.TextStyle(fontSize: 9),
                border: pw.TableBorder.all(color: border, width: 0.6),
                headers: ['Date', 'Marker', 'Result', 'Type'],
                data: tests
                    .take(15)
                    .map((t) => [
                          dateFmt.format(t.timestamp),
                          '${t.biomarkerCode} (${t.biomarkerName})',
                          t.formattedResult,
                          t.isDemoData ? 'DEMO DATA' : 'User',
                        ])
                    .toList(),
              ),
          ],
          if (includeSymptoms) ...[
            pw.SizedBox(height: 18),
            _sectionTitle('Symptom History', accent),
            if (symptoms.isEmpty)
              pw.Text('No symptoms logged.', style: const pw.TextStyle(fontSize: 10))
            else
              ...symptoms.take(15).map(
                    (s) => pw.Padding(
                      padding: const pw.EdgeInsets.only(bottom: 5),
                      child: pw.Text(
                        '- ${dateFmt.format(s.timestamp)} - ${s.symptom} (Severity ${s.severity}/5)${s.notes.isNotEmpty ? ': ${s.notes}' : ''}',
                        style: const pw.TextStyle(fontSize: 9.5),
                      ),
                    ),
                  ),
          ],
          if (includeReports) ...[
            pw.SizedBox(height: 18),
            _sectionTitle('Uploaded Laboratory Reports', accent),
            if (reports.isEmpty)
              pw.Text('No laboratory reports added.', style: const pw.TextStyle(fontSize: 10))
            else
              ...reports.map(
                (r) => pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 8),
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: border, width: 0.7),
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        '${r.title} (${dateFmt.format(r.reportDate)})',
                        style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                      ),
                      pw.Text(
                        '${r.labName} | ${r.fileType}${r.isDemoData ? ' | DEMO DATA' : ''}',
                        style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey700),
                      ),
                      pw.SizedBox(height: 4),
                      ...r.extractedFields.map(
                        (f) => pw.Text(
                          '  - ${f.testName}: ${f.value.isEmpty ? 'Pending manual entry' : '${f.value} ${f.unit}'} (Ref: ${f.referenceRange})',
                          style: const pw.TextStyle(fontSize: 8.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
          if (includeConsultations && consultations.isNotEmpty) ...[
            pw.SizedBox(height: 18),
            _sectionTitle('Consultation Notes', accent),
            ...consultations.map(
              (c) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 6),
                child: pw.Text(
                  '- ${dateFmt.format(c.date)} - ${c.clinicianName} (${c.specialty}): ${c.notes}',
                  style: const pw.TextStyle(fontSize: 9.5),
                ),
              ),
            ),
          ],
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _sectionTitle(String text, PdfColor accent) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 12,
          fontWeight: pw.FontWeight.bold,
          color: accent,
        ),
      ),
    );
  }

  static pw.Widget _kv(String key, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 3),
      child: pw.RichText(
        text: pw.TextSpan(
          children: [
            pw.TextSpan(
              text: '$key: ',
              style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold),
            ),
            pw.TextSpan(
              text: value,
              style: const pw.TextStyle(fontSize: 9.5),
            ),
          ],
        ),
      ),
    );
  }
}
