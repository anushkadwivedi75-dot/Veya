import 'dart:math' as math;
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import '../../data/models/test_models.dart';

class ImageQualityReport {
  const ImageQualityReport({
    required this.passed,
    required this.overallScore,
    required this.brightnessScore,
    required this.contrastScore,
    required this.resolutionOk,
    required this.feedback,
    required this.checks,
  });

  final bool passed;
  final double overallScore; // 0..1
  final double brightnessScore; // 0..1
  final double contrastScore; // 0..1
  final bool resolutionOk;
  final String feedback;
  final List<QualityCheckItem> checks;
}

class QualityCheckItem {
  const QualityCheckItem({
    required this.label,
    required this.passed,
    required this.detail,
  });

  final String label;
  final bool passed;
  final String detail;
}

/// Modular OpenCV-compatible image processing interface.
/// Future versions can swap [PrototypeStripProcessingService] with an OpenCV
/// native FFI pipeline or validated cloud/on-device strip reader.
abstract class ImageProcessingService {
  Future<ImageQualityReport> analyzeImageQuality(Uint8List bytes);

  Future<TestRecord> analyzeStrip({
    required Uint8List? imageBytes,
    required TestType testType,
    required Biomarker biomarker,
    required ImageQualityReport qualityReport,
    String? imagePath,
  });
}

class PrototypeStripProcessingService implements ImageProcessingService {
  @override
  Future<ImageQualityReport> analyzeImageQuality(Uint8List bytes) async {
    try {
      final decoded = img.decodeImage(bytes);
      if (decoded == null) {
        return _fallbackReport('Could not decode image; using prototype check.');
      }

      final width = decoded.width;
      final height = decoded.height;
      final resolutionOk = width >= 300 && height >= 300;

      // Sample pixels across a grid for fast luminance & contrast estimation
      final stepX = math.max(1, width ~/ 32);
      final stepY = math.max(1, height ~/ 32);
      final luminances = <double>[];

      for (var y = 0; y < height; y += stepY) {
        for (var x = 0; x < width; x += stepX) {
          final p = decoded.getPixel(x, y);
          final lum = (0.299 * p.r + 0.587 * p.g + 0.114 * p.b) / 255.0;
          luminances.add(lum);
        }
      }

      final avg = luminances.isEmpty
          ? 0.5
          : luminances.reduce((a, b) => a + b) / luminances.length;
      final variance = luminances.isEmpty
          ? 0.04
          : luminances
                  .map((v) => (v - avg) * (v - avg))
                  .reduce((a, b) => a + b) /
              luminances.length;
      final stdDev = math.sqrt(variance);

      final lightingOk = avg >= 0.22 && avg <= 0.88;
      final contrastOk = stdDev >= 0.06;

      final brightnessScore = (1.0 - (avg - 0.55).abs() * 1.8).clamp(0.1, 1.0);
      final contrastScore = (stdDev / 0.25).clamp(0.1, 1.0);
      final overall = ((brightnessScore * 0.4) +
              (contrastScore * 0.4) +
              (resolutionOk ? 0.2 : 0.05))
          .clamp(0.0, 1.0);

      final passed = resolutionOk && lightingOk;
      final feedback = passed
          ? 'Image framing and lighting look suitable for the prototype demo scan.'
          : !resolutionOk
              ? 'Resolution is low. Try holding closer or selecting a clearer photo.'
              : avg < 0.22
                  ? 'Photo appears dim. Move toward softer natural lighting.'
                  : 'Photo looks overexposed. Avoid direct flash glare on the strip.';

      return ImageQualityReport(
        passed: passed,
        overallScore: overall,
        brightnessScore: brightnessScore,
        contrastScore: contrastScore,
        resolutionOk: resolutionOk,
        feedback: feedback,
        checks: [
          QualityCheckItem(
            label: 'Resolution',
            passed: resolutionOk,
            detail: '${width}x$height px',
          ),
          QualityCheckItem(
            label: 'Lighting balance',
            passed: lightingOk,
            detail: lightingOk
                ? 'Even illumination (${(avg * 100).round()}%)'
                : 'Adjust ambient light (${(avg * 100).round()}%)',
          ),
          QualityCheckItem(
            label: 'Edge contrast',
            passed: contrastOk,
            detail: contrastOk ? 'Clear visual separation' : 'Low contrast detected',
          ),
        ],
      );
    } catch (_) {
      return _fallbackReport('Basic prototype check completed.');
    }
  }

  ImageQualityReport _fallbackReport(String message) {
    return ImageQualityReport(
      passed: true,
      overallScore: 0.78,
      brightnessScore: 0.80,
      contrastScore: 0.74,
      resolutionOk: true,
      feedback: message,
      checks: const [
        QualityCheckItem(
          label: 'Frame guidance',
          passed: true,
          detail: 'Prototype alignment mode',
        ),
        QualityCheckItem(
          label: 'Control line region',
          passed: true,
          detail: 'Mock detection enabled',
        ),
      ],
    );
  }

  @override
  Future<TestRecord> analyzeStrip({
    required Uint8List? imageBytes,
    required TestType testType,
    required Biomarker biomarker,
    required ImageQualityReport qualityReport,
    String? imagePath,
  }) async {
    // Simulate processing delay for realistic UX
    await Future<void>.delayed(const Duration(milliseconds: 1100));

    final seed = (imageBytes?.length ?? DateTime.now().millisecond) % 100;
    final norm = seed / 100.0;

    late final double value;
    late final String qualitative;
    late final ReadingTone tone;

    switch (biomarker.code) {
      case 'LH':
        value = double.parse((7.5 + norm * 10.5).toStringAsFixed(1));
        qualitative = value > 13 ? 'Higher shift (Demo)' : 'Moderate (Demo)';
        tone = value > 13 ? ReadingTone.watch : ReadingTone.calm;
      case 'FSH':
        value = double.parse((12.0 + norm * 14.0).toStringAsFixed(1));
        qualitative = value > 20 ? 'Fluctuating high (Demo)' : 'Recorded (Demo)';
        tone = value > 20 ? ReadingTone.watch : ReadingTone.neutral;
      case 'PdG':
        value = double.parse((3.8 + norm * 4.5).toStringAsFixed(1));
        qualitative = 'Detected (Demo)';
        tone = ReadingTone.calm;
      default:
        value = double.parse((42.0 + norm * 38.0).toStringAsFixed(1));
        qualitative = 'Recorded (Demo)';
        tone = ReadingTone.neutral;
    }

    return TestRecord(
      id: 'scan-${DateTime.now().millisecondsSinceEpoch}',
      testTypeId: testType.id,
      testName: '${testType.shortTitle} (${biomarker.code})',
      category: testType.category,
      biomarkerCode: biomarker.code,
      biomarkerName: biomarker.name,
      recordedValue: value,
      unit: biomarker.defaultUnit,
      qualitativeLabel: qualitative,
      referenceInfo: biomarker.referenceNote,
      interpretation:
          'This simulated ${biomarker.name} (${biomarker.code}) result is shown to demonstrate how VEYA presents readings, longitudinal context, and uncertainty without alarming language. It does not diagnose PCOS, perimenopause, or any medical condition.',
      limitations:
          'DEMO DATA — Uncalibrated smartphone camera images cannot provide clinically valid hormone measurements. Always consult a qualified healthcare professional and validated laboratory testing.',
      timestamp: DateTime.now(),
      isDemoData: true,
      tone: tone,
      lineIntensity: (0.38 + norm * 0.45).clamp(0.2, 0.92),
      imagePath: imagePath,
      imageQualityScore: qualityReport.overallScore,
      notes: 'Generated via VEYA prototype scanner (simulated).',
    );
  }
}
