import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_strings.dart';
import '../../core/services/image_processing_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/accessibility_helpers.dart';
import '../../core/widgets/veya_components.dart';
import '../../core/widgets/veya_illustrations.dart';
import '../../data/models/test_models.dart';
import '../../data/providers/veya_providers.dart';
import '../../data/repositories/demo_data.dart';

class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key, required this.testTypeId});

  final String testTypeId;

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen>
    with SingleTickerProviderStateMixin {
  CameraController? _cameraController;
  bool _cameraReady = false;
  String? _cameraFallbackReason;

  late TestType _testType;
  late Biomarker _selectedBiomarker;

  Uint8List? _capturedBytes;
  String? _capturedPath;
  ImageQualityReport? _qualityReport;
  bool _analyzing = false;
  bool _usingSimulatedPreview = false;

  late final AnimationController _scanAnimController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    _testType = DemoData.testTypes.firstWhere(
      (t) => t.id == widget.testTypeId,
      orElse: () => DemoData.testTypes.first,
    );
    _selectedBiomarker = _testType.biomarkers.first;
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) {
          setState(() => _cameraFallbackReason =
              'No camera detected on this device. Use gallery upload or simulated strip capture.');
        }
        return;
      }
      final preferred = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        preferred,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _cameraController = controller;
        _cameraReady = true;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _cameraFallbackReason =
            'Camera preview unavailable. You can upload a photo from your gallery or run a demo scan.');
      }
    }
  }

  @override
  void dispose() {
    _scanAnimController.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _captureFromCamera() async {
    if (_cameraController != null && _cameraReady) {
      try {
        final file = await _cameraController!.takePicture();
        final bytes = await file.readAsBytes();
        await _handleCapturedImage(bytes, file.path, simulated: false);
        return;
      } catch (_) {}
    }
    // Fallback to simulated strip preview if camera unavailable
    await _runSimulatedCapture();
  }

  Future<void> _pickFromGallery() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      await _handleCapturedImage(bytes, picked.path, simulated: false);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open gallery on this platform.')),
        );
      }
    }
  }

  Future<void> _runSimulatedCapture() async {
    final report = const ImageQualityReport(
      passed: true,
      overallScore: 0.89,
      brightnessScore: 0.90,
      contrastScore: 0.86,
      resolutionOk: true,
      feedback:
          'Simulated strip alignment passed prototype checks. Reading will be labeled DEMO DATA.',
      checks: [
        QualityCheckItem(
          label: 'Strip alignment',
          passed: true,
          detail: 'Centered inside C/T guide',
        ),
        QualityCheckItem(
          label: 'Lighting balance',
          passed: true,
          detail: 'Simulated indirect daylight',
        ),
        QualityCheckItem(
          label: 'Control line (C)',
          passed: true,
          detail: 'Mock detection confirmed',
        ),
      ],
    );
    setState(() {
      _usingSimulatedPreview = true;
      _capturedBytes = Uint8List.fromList(List.generate(64, (i) => (i * 7) % 255));
      _capturedPath = null;
      _qualityReport = report;
    });
  }

  Future<void> _handleCapturedImage(
    Uint8List bytes,
    String path, {
    required bool simulated,
  }) async {
    final report = await ref
        .read(imageProcessingServiceProvider)
        .analyzeImageQuality(bytes);
    if (!mounted) return;
    setState(() {
      _usingSimulatedPreview = simulated;
      _capturedBytes = bytes;
      _capturedPath = path;
      _qualityReport = report;
    });
    if (ref.read(accessibilityProvider).blindAccessibility) {
      announceForAccessibility(
        context,
        'Image quality ${(report.overallScore * 100).round()} percent. ${report.feedback}',
      );
    }
  }

  Future<void> _analyzeAndSave() async {
    if (_qualityReport == null) return;
    setState(() => _analyzing = true);
    final record = await ref.read(imageProcessingServiceProvider).analyzeStrip(
          imageBytes: _capturedBytes,
          testType: _testType,
          biomarker: _selectedBiomarker,
          qualityReport: _qualityReport!,
          imagePath: _capturedPath,
        );
    await ref.read(testRecordsProvider.notifier).addRecord(record);
    if (!mounted) return;
    setState(() => _analyzing = false);
    context.pushReplacement('/test-result', extra: record);
  }

  void _retake() {
    setState(() {
      _capturedBytes = null;
      _capturedPath = null;
      _qualityReport = null;
      _usingSimulatedPreview = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final a11y = ref.watch(accessibilityProvider);
    final hasPreview = _qualityReport != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.of(context, 'smartStripScanner')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: DemoDataBadge(compact: true)),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: 620,
            padding: EdgeInsets.fromLTRB(
              Responsive.horizontalPadding(context),
              8,
              Responsive.horizontalPadding(context),
              28,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Marker selector chips
                Text(
                  AppStrings.of(context, 'selectBiomarkerStrip'),
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _testType.biomarkers.map((bm) {
                    final selected = bm.id == _selectedBiomarker.id;
                    return ChoiceChip(
                      label: Text('${bm.code} · ${bm.name}'),
                      selected: selected,
                      onSelected: hasPreview
                          ? null
                          : (_) => setState(() => _selectedBiomarker = bm),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Viewfinder or Image Preview
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                  child: AspectRatio(
                    aspectRatio: 3 / 3.4,
                    child: hasPreview
                        ? _buildPreviewArea(context)
                        : _buildViewfinder(context, isDark),
                  ),
                ),
                const SizedBox(height: 16),

                if (!hasPreview) ...[
                  if (a11y.tremorControl) ...[
                    SoftInfoBanner(
                      icon: Icons.pan_tool_outlined,
                      title: AppStrings.of(context, 'tremorScannerTitle'),
                      text: AppStrings.of(context, 'tremorScannerBody'),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (a11y.blindAccessibility) ...[
                    SoftInfoBanner(
                      icon: Icons.record_voice_over_outlined,
                      title: AppStrings.of(context, 'blindScannerTitle'),
                      text: AppStrings.of(context, 'blindScannerBody'),
                    ),
                    const SizedBox(height: 12),
                  ],
                  SoftInfoBanner(
                    icon: Icons.wb_sunny_outlined,
                    title: AppStrings.of(context, 'scanningInstructions'),
                    text: AppStrings.of(context, 'scanningInstructionsBody'),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickFromGallery,
                          icon: const Icon(Icons.photo_library_outlined, size: 19),
                          label: Text(AppStrings.of(context, 'gallery')),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: _captureFromCamera,
                          icon: const Icon(Icons.camera_alt_outlined, size: 20),
                          label: Text(_cameraReady
                              ? AppStrings.of(context, 'captureStrip')
                              : AppStrings.of(context, 'simulateScan')),
                        ),
                      ),
                    ],
                  ),
                  if (_cameraFallbackReason != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _cameraFallbackReason!,
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ] else ...[
                  // Quality report card
                  VeyaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _qualityReport!.passed
                                  ? Icons.check_circle_rounded
                                  : Icons.warning_amber_rounded,
                              color: _qualityReport!.passed
                                  ? AppColors.success
                                  : AppColors.warning,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Image Quality: ${(_qualityReport!.overallScore * 100).round()}%',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            const DemoDataBadge(compact: true),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _qualityReport!.feedback,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 12),
                        ..._qualityReport!.checks.map(
                          (c) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                Icon(
                                  c.passed
                                      ? Icons.check_rounded
                                      : Icons.info_outline_rounded,
                                  size: 16,
                                  color: c.passed
                                      ? AppColors.success
                                      : AppColors.warning,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${c.label}: ',
                                  style: Theme.of(context).textTheme.labelMedium,
                                ),
                                Expanded(
                                  child: Text(
                                    c.detail,
                                    style: Theme.of(context).textTheme.bodySmall,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _analyzing ? null : _retake,
                          icon: const Icon(Icons.refresh_rounded, size: 19),
                          label: Text(AppStrings.of(context, 'retake')),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: _analyzing ? null : _analyzeAndSave,
                          icon: _analyzing
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.analytics_outlined, size: 19),
                          label: Text(
                            _analyzing
                                ? AppStrings.of(context, 'analyzing')
                                : AppStrings.of(context, 'generateDemoResult'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Note: Results use a mock strip-recognition service until OpenCV optical calibration is validated.',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildViewfinder(BuildContext context, bool isDark) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_cameraReady && _cameraController != null)
          CameraPreview(_cameraController!)
        else
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF211B2B), Color(0xFF2F263D)],
              ),
            ),
            child: const Center(
              child: Opacity(
                opacity: 0.72,
                child: TestStripIllustration(
                  width: 72,
                  height: 220,
                  testLineIntensity: 0.5,
                ),
              ),
            ),
          ),

        // Alignment guide frame
        Center(
          child: Container(
            width: 136,
            height: 260,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.92),
                width: 2.2,
              ),
            ),
            child: AnimatedBuilder(
              animation: _scanAnimController,
              builder: (context, _) {
                final y = 18 + _scanAnimController.value * 218;
                return Stack(
                  children: [
                    Positioned(
                      top: y,
                      left: 10,
                      right: 10,
                      child: Container(
                        height: 2.5,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                          gradient: LinearGradient(
                            colors: [
                              AppColors.sage.withValues(alpha: 0.1),
                              AppColors.sage,
                              AppColors.sage.withValues(alpha: 0.1),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),

        Positioned(
          top: 14,
          left: 14,
          right: 14,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.48),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Text(
                  'Align ${_selectedBiomarker.code} strip inside frame',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewArea(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (!_usingSimulatedPreview && _capturedBytes != null)
          Image.memory(_capturedBytes!, fit: BoxFit.cover)
        else
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF282036), Color(0xFF3A2E4D)],
              ),
            ),
            child: const Center(
              child: TestStripIllustration(
                width: 78,
                height: 230,
                testLineIntensity: 0.68,
              ),
            ),
          ),
        Positioned(
          bottom: 12,
          left: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.56),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _usingSimulatedPreview ? 'Simulated Strip Preview' : 'Captured Photo',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
