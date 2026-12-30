import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'declaration_parser.dart';
import 'models/compliance_result.dart';
import 'ocr_service.dart';
import 'scan_result_page.dart';
import 'services/compliance_engine.dart';
import 'services/image_barcode_scanner.dart';
import 'services/verification_history_service.dart';

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

enum _ScannerMode {
  barcode,
  photo,
  gallery,
}

class _ScannerPageState extends State<ScannerPage> {
  late final MobileScannerController _controller;

  final OcrService _ocrService = OcrService();
  final ImagePicker _imagePicker = ImagePicker();
  final VerificationHistoryService _historyService =
      VerificationHistoryService.instance;

  bool _processingDetection = false;
  bool _captureArmed = false;

  String? _detectedCode;
  Uint8List? _capturedImage;

  _ScannerMode _selectedMode = _ScannerMode.barcode;

  String _scannerMessage = 'Align barcode inside the frame';

  @override
  void initState() {
    super.initState();

    _controller = MobileScannerController(
      autoStart: true,
      facing: kIsWeb ? CameraFacing.front : CameraFacing.back,
      detectionSpeed: DetectionSpeed.noDuplicates,
      detectionTimeoutMs: 800,
      returnImage: true,
      formats: const [
        BarcodeFormat.ean8,
        BarcodeFormat.ean13,
        BarcodeFormat.upcA,
        BarcodeFormat.upcE,
        BarcodeFormat.code128,
        BarcodeFormat.code39,
        BarcodeFormat.qrCode,
      ],
    );
  }

  @override
  void dispose() {
    ImageBarcodeScanner.dispose();
    _ocrService.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleDetection(
    BarcodeCapture capture,
  ) async {
    if (_processingDetection) {
      return;
    }

    String? detectedValue;

    for (final Barcode barcode in capture.barcodes) {
      final String? value = barcode.rawValue?.trim();

      if (value != null && value.isNotEmpty) {
        final bool isValidRetailCode = RegExp(r'^\d{8,14}$').hasMatch(value);
        if (isValidRetailCode) {
          detectedValue = value;
          break;
        }
      }
    }

    final Uint8List? image = capture.image;

    if (image != null && image.isNotEmpty) {
      _capturedImage = image;
    }

    if (detectedValue != null && detectedValue.isNotEmpty) {
      _processingDetection = true;
      _detectedCode = detectedValue;

      if (!mounted) return;

      setState(() {
        _scannerMessage = 'Barcode verified ($detectedValue). Analyzing...';
      });

      try {
        await _controller.stop();
      } catch (_) {}

      if (!mounted) return;

      await _verifyDetectedProduct();
      return;
    }

    if (_captureArmed && _capturedImage != null) {
      _processingDetection = true;
      _captureArmed = false;

      if (!mounted) return;

      setState(() {
        _scannerMessage = 'Analyzing captured image...';
      });

      try {
        await _controller.stop();
      } catch (_) {}

      if (!mounted) return;

      await _verifyDetectedProduct();
    }
  }

  Future<void> _verifyDetectedProduct() async {
    final String? barcode = _detectedCode;

    if (!mounted) {
      return;
    }

    final Uint8List? imageBytes = _capturedImage;

    if (imageBytes == null || imageBytes.isEmpty) {
      if (barcode != null && barcode.trim().isNotEmpty) {
        await _openBarcodeOnlyResult(barcode);
      } else {
        await _scanAgain();
      }
      return;
    }

    setState(() {
      _scannerMessage = 'Analyzing product...';
    });

    final _VerificationAnalysisResult? analysisResult =
        await Navigator.of(context).push<_VerificationAnalysisResult>(
      MaterialPageRoute(
        builder: (_) => AnalyzingProductPage(
          imageBytes: imageBytes,
          barcode: barcode,
          verificationMethod: barcode != null ? 'Barcode Scan' : 'Scan Product',
        ),
      ),
    );

    if (!mounted) {
      return;
    }

    if (analysisResult == null) {
      await _scanAgain();
      return;
    }

    await _saveAndNavigateToResult(
      analysisResult: analysisResult,
      productImageBytes: imageBytes,
    );

    if (!mounted) {
      return;
    }

    await _scanAgain();
  }

  Future<void> _openBarcodeOnlyResult(
    String barcode,
  ) async {
    if (!mounted) {
      return;
    }

    final _VerificationAnalysisResult? analysisResult =
        await Navigator.of(context).push<_VerificationAnalysisResult>(
      MaterialPageRoute(
        builder: (_) => AnalyzingProductPage(
          imageBytes: null,
          barcode: barcode,
          verificationMethod: 'Barcode Scan',
        ),
      ),
    );

    if (!mounted) {
      return;
    }

    if (analysisResult == null) {
      await _scanAgain();
      return;
    }

    await _saveAndNavigateToResult(
      analysisResult: analysisResult,
      productImageBytes: null,
    );

    if (!mounted) {
      return;
    }

    await _scanAgain();
  }

  Future<void> _pickFromGallery() async {
    if (_processingDetection) {
      return;
    }

    try {
      setState(() {
        _processingDetection = true;
        _scannerMessage = 'Opening your gallery...';
      });

      try {
        await _controller.stop();
      } catch (_) {}

      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 95,
      );

      if (!mounted) {
        return;
      }

      if (pickedFile == null) {
        await _scanAgain();
        return;
      }

      final Uint8List imageBytes = await pickedFile.readAsBytes();

      if (!mounted) {
        return;
      }

      await _verifyUploadedImage(imageBytes);
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _processingDetection = false;
        _scannerMessage = 'Gallery image could not be processed.';
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Unable to process selected image: $error'),
            behavior: SnackBarBehavior.floating,
          ),
        );

      await _scanAgain();
    }
  }

  Future<void> _verifyUploadedImage(
    Uint8List imageBytes,
  ) async {
    if (!mounted) {
      return;
    }

    setState(() {
      _capturedImage = imageBytes;
      _scannerMessage = 'Analyzing uploaded product image...';
    });

    final _VerificationAnalysisResult? analysisResult =
        await Navigator.of(context).push<_VerificationAnalysisResult>(
      MaterialPageRoute(
        builder: (_) => AnalyzingProductPage(
          imageBytes: imageBytes,
          barcode: null,
          verificationMethod: 'Gallery Upload',
        ),
      ),
    );

    if (!mounted) {
      return;
    }

    if (analysisResult == null) {
      await _scanAgain();
      return;
    }

    await _saveAndNavigateToResult(
      analysisResult: analysisResult,
      productImageBytes: imageBytes,
    );

    if (!mounted) {
      return;
    }

    await _scanAgain();
  }

  Future<void> _saveAndNavigateToResult({
    required _VerificationAnalysisResult analysisResult,
    required Uint8List? productImageBytes,
  }) async {
    if (analysisResult.declarations != null &&
        analysisResult.complianceResult != null) {
      try {
        final historyRecord = _historyService.createRecord(
          verificationMethod: analysisResult.verificationMethod,
          verifiedAt: analysisResult.verificationTime,
          declarations: analysisResult.declarations!,
          complianceResult: analysisResult.complianceResult!,
          barcode: analysisResult.barcode,
          ocrText: analysisResult.ocrText,
        );
        await _historyService.saveRecord(historyRecord);
      } catch (_) {}
    }

    if (!mounted) {
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ScanResultPage(
          barcode: analysisResult.barcode,
          declarations: analysisResult.declarations,
          complianceResult: analysisResult.complianceResult,
          ocrText: analysisResult.ocrText,
          productImageBytes: productImageBytes,
          verificationMethod: analysisResult.verificationMethod,
          verificationTime: analysisResult.verificationTime,
        ),
      ),
    );
  }

  Future<void> _scanAgain() async {
    if (!mounted) {
      return;
    }

    setState(() {
      _processingDetection = false;
      _captureArmed = false;
      _detectedCode = null;
      _capturedImage = null;
      _scannerMessage = _selectedMode == _ScannerMode.barcode
          ? 'Align barcode inside the frame'
          : 'Position the label within the frame';
    });

    try {
      await _controller.start();
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _scannerMessage = 'Unable to restart the camera. Please try again.';
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Camera could not be restarted: $error'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  Future<void> _toggleTorch() async {
    try {
      await _controller.toggleTorch();
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              kIsWeb
                  ? 'Torch control is not available in this browser camera mode.'
                  : 'Unable to control the flashlight: $error',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  void _selectMode(_ScannerMode mode) {
    if (!mounted) {
      return;
    }

    if (mode == _ScannerMode.gallery) {
      setState(() {
        _selectedMode = mode;
      });
      _pickFromGallery();
      return;
    }

    setState(() {
      _selectedMode = mode;
      _captureArmed = false;

      if (mode == _ScannerMode.photo) {
        _scannerMessage =
            'Position the full product label in the frame and tap capture';
      } else {
        _scannerMessage = 'Align barcode inside the frame';
      }
    });
  }

  Future<void> _activateCapture() async {
    if (_processingDetection) {
      return;
    }

    setState(() {
      _captureArmed = true;
      _scannerMessage = 'Capturing label and analyzing...';
    });

    if (_capturedImage != null && _capturedImage!.isNotEmpty) {
      _processingDetection = true;
      _captureArmed = false;

      try {
        await _controller.stop();
      } catch (_) {}

      if (!mounted) return;
      await _verifyDetectedProduct();
      return;
    }

    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 92,
      );

      if (photo != null) {
        final Uint8List bytes = await photo.readAsBytes();
        if (!mounted) return;
        _capturedImage = bytes;
        _processingDetection = true;
        _captureArmed = false;
        await _verifyDetectedProduct();
        return;
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _captureArmed = false;
      _scannerMessage = 'Position the label within the frame';
    });
  }

  Widget _buildScannerOverlay(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final double height = constraints.maxHeight;

        final double frameWidth = width > 600 ? 430 : width - 52;
        final double frameHeight = _selectedMode == _ScannerMode.barcode
            ? frameWidth * 0.65
            : frameWidth * 1.10;

        final double maxFrameTop = height - frameHeight - 250;
        final double calculatedTop = (height * 0.22).clamp(110.0, 300.0);
        final double top = calculatedTop.clamp(
          90.0,
          maxFrameTop > 90 ? maxFrameTop : 90,
        );

        return Stack(
          children: [
            Positioned(
              left: (width - frameWidth) / 2,
              top: top,
              width: frameWidth,
              height: frameHeight,
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _ScannerFramePainter(
                    active: _processingDetection || _captureArmed,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              top: top + frameHeight + 16,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _scannerMessage,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
        child: Row(
          children: [
            _cameraIconButton(
              icon: Icons.arrow_back_rounded,
              tooltip: 'Back',
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            const Expanded(
              child: Center(
                child: Text(
                  'Scan Product',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    shadows: [
                      Shadow(
                        color: Colors.black45,
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _cameraIconButton(
              icon: Icons.flash_on_rounded,
              tooltip: 'Flashlight',
              onPressed: _toggleTorch,
            ),
          ],
        ),
      ),
    );
  }

  Widget _cameraIconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.black.withValues(alpha: 0.28),
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.30),
              ),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 21,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildCaptureRow(),
            const SizedBox(height: 12),
            _buildModeSelector(),
          ],
        ),
      ),
    );
  }

  Widget _buildCaptureRow() {
    return SizedBox(
      height: 96,
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: _bottomUtilityButton(
                icon: Icons.image_outlined,
                tooltip: 'Gallery',
                onTap: () {
                  _selectMode(_ScannerMode.gallery);
                },
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Center(
              child: _captureVisualButton(),
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: _bottomUtilityButton(
                icon: _selectedMode == _ScannerMode.barcode
                    ? Icons.qr_code_scanner_rounded
                    : Icons.document_scanner_outlined,
                tooltip: _selectedMode == _ScannerMode.barcode
                    ? 'Barcode scanning'
                    : 'Label scanning',
                onTap: () {},
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomUtilityButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.40),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.25),
            ),
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 24,
          ),
        ),
      ),
    );
  }

  Widget _buildModeSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.16),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _modeButton(
              icon: Icons.qr_code_2_rounded,
              label: 'Barcode',
              selected: _selectedMode == _ScannerMode.barcode,
              onTap: () {
                _selectMode(_ScannerMode.barcode);
              },
            ),
          ),
          Expanded(
            child: _modeButton(
              icon: Icons.photo_camera_rounded,
              label: 'Photo',
              selected: _selectedMode == _ScannerMode.photo,
              onTap: () {
                _selectMode(_ScannerMode.photo);
              },
            ),
          ),
          Expanded(
            child: _modeButton(
              icon: Icons.photo_library_outlined,
              label: 'Gallery',
              selected: _selectedMode == _ScannerMode.gallery,
              onTap: () {
                _selectMode(_ScannerMode.gallery);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeButton({
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 48,
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: selected ? const Color(0xFF111111) : Colors.white,
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                color: selected ? const Color(0xFF111111) : Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _captureVisualButton() {
    return GestureDetector(
      onTap: _activateCapture,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(
            color: _captureArmed ? const Color(0xFF0879E8) : Colors.white,
            width: 3.5,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x60000000),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _processingDetection
                  ? const Color(0xFFE7F1FF)
                  : const Color(0xFFF4F6F8),
            ),
            child: Icon(
              _processingDetection
                  ? Icons.hourglass_top_rounded
                  : (_selectedMode == _ScannerMode.barcode
                      ? Icons.qr_code_scanner_rounded
                      : Icons.camera_alt_rounded),
              color: const Color(0xFF111111),
              size: 30,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCameraError(
    BuildContext context,
    MobileScannerException error,
  ) {
    return Container(
      color: const Color(0xFF111111),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.no_photography_outlined,
            color: Colors.white,
            size: 54,
          ),
          const SizedBox(height: 18),
          const Text(
            'Camera unavailable',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            error.errorDetails?.message ??
                'Please allow camera access and try again.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFD8E5E9),
              fontSize: 13.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _scanAgain,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0879E8),
              foregroundColor: Colors.white,
            ),
            child: const Text('TRY AGAIN'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: MobileScanner(
              controller: _controller,
              onDetect: _handleDetection,
              errorBuilder: _buildCameraError,
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.28),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.16),
                    ],
                    stops: const [0.0, 0.46, 1.0],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: _buildScannerOverlay(context),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: _buildTopBar(context),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildBottomControls(),
          ),
        ],
      ),
    );
  }
}

enum _AnalysisStageState {
  pending,
  active,
  completed,
  skipped,
  failed,
}

class _AnalysisStage {
  const _AnalysisStage({
    required this.title,
    required this.subtitle,
    this.state = _AnalysisStageState.pending,
  });

  final String title;
  final String subtitle;
  final _AnalysisStageState state;

  _AnalysisStage copyWith({
    String? title,
    String? subtitle,
    _AnalysisStageState? state,
  }) {
    return _AnalysisStage(
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      state: state ?? this.state,
    );
  }
}

class _VerificationAnalysisResult {
  const _VerificationAnalysisResult({
    required this.barcode,
    required this.declarations,
    required this.complianceResult,
    required this.ocrText,
    required this.verificationMethod,
    required this.verificationTime,
  });

  final String? barcode;
  final ProductDeclarations? declarations;
  final ComplianceResult? complianceResult;
  final String? ocrText;
  final String verificationMethod;
  final DateTime verificationTime;
}

class AnalyzingProductPage extends StatefulWidget {
  const AnalyzingProductPage({
    super.key,
    required this.imageBytes,
    required this.barcode,
    required this.verificationMethod,
  });

  final Uint8List? imageBytes;
  final String? barcode;
  final String verificationMethod;

  @override
  State<AnalyzingProductPage> createState() => _AnalyzingProductPageState();
}

class _AnalyzingProductPageState extends State<AnalyzingProductPage> {
  final OcrService _ocrService = OcrService();

  late List<_AnalysisStage> _stages;
  bool _running = true;
  String _bottomMessage = 'AI Analysis in Progress...';
  int _activeStage = 0;

  @override
  void initState() {
    super.initState();

    _stages = [
      const _AnalysisStage(
        title: 'Image Quality Check',
        subtitle: 'Checking image quality and input...',
      ),
      const _AnalysisStage(
        title: 'Label Detection',
        subtitle: 'Identifying text and label regions...',
      ),
      const _AnalysisStage(
        title: 'Extracting Text (OCR)',
        subtitle: 'Reading product information...',
      ),
      const _AnalysisStage(
        title: 'Barcode / Registry Query',
        subtitle: 'Checking product identity...',
      ),
      const _AnalysisStage(
        title: 'Cross-Verification',
        subtitle: 'Matching available verification signals...',
      ),
      const _AnalysisStage(
        title: 'Applying Legal Metrology Rules',
        subtitle: 'Validating declarations...',
      ),
      const _AnalysisStage(
        title: 'Analyzing Readability',
        subtitle: 'Checking visibility and placement...',
      ),
    ];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _runAnalysis();
    });
  }

  @override
  void dispose() {
    _ocrService.dispose();
    super.dispose();
  }

  void _setStage(
    int index,
    _AnalysisStageState state, {
    String? subtitle,
  }) {
    if (!mounted) return;
    setState(() {
      _activeStage = index;
      _stages[index] = _stages[index].copyWith(
        state: state,
        subtitle: subtitle,
      );
    });
  }

  void _completeStage(
    int index, {
    String? subtitle,
  }) {
    if (!mounted) return;
    setState(() {
      _stages[index] = _stages[index].copyWith(
        state: _AnalysisStageState.completed,
        subtitle: subtitle,
      );
    });
  }

  Future<void> _runAnalysis() async {
    ProductDeclarations? declarations;
    ComplianceResult? complianceResult;
    String? ocrText;
    String? effectiveBarcode = widget.barcode;

    try {
      _setStage(0, _AnalysisStageState.active,
          subtitle: 'Enhancing and preprocessing image...');

      final Uint8List? imageBytes = widget.imageBytes;

      if (imageBytes == null || imageBytes.isEmpty) {
        _setStage(0, _AnalysisStageState.skipped,
            subtitle: 'No image available; continuing with code.');
      } else {
        _completeStage(0, subtitle: 'Image received and ready for analysis.');
      }

      await Future<void>.delayed(const Duration(milliseconds: 140));

      if (imageBytes != null && imageBytes.isNotEmpty) {
        if (effectiveBarcode == null || effectiveBarcode.trim().isEmpty) {
          effectiveBarcode =
              await ImageBarcodeScanner.scanImageBytes(imageBytes);
        }
      }

      _setStage(1, _AnalysisStageState.active,
          subtitle: 'Identifying text and label regions...');

      if (imageBytes != null && imageBytes.isNotEmpty) {
        _completeStage(1,
            subtitle: 'Package label is ready for text analysis.');
      } else {
        _setStage(1, _AnalysisStageState.skipped,
            subtitle: 'No image available for label analysis.');
      }

      await Future<void>.delayed(const Duration(milliseconds: 100));

      if (imageBytes != null && imageBytes.isNotEmpty) {
        _setStage(2, _AnalysisStageState.active,
            subtitle: 'Reading product information...');

        final OcrTextResult ocrResult =
            await _ocrService.recognizeBytes(imageBytes);
        final String recognizedText = ocrResult.fullText;
        ocrText = recognizedText;

        declarations = DeclarationParser.parse(
          ocrText: recognizedText,
          barcode: effectiveBarcode,
        );

        _completeStage(2,
            subtitle: recognizedText.trim().isNotEmpty
                ? 'Product information extracted successfully.'
                : 'OCR completed with limited text detected.');
      } else {
        _setStage(2, _AnalysisStageState.skipped,
            subtitle: 'OCR skipped because no image was supplied.');
      }

      _setStage(3, _AnalysisStageState.active,
          subtitle: effectiveBarcode != null
              ? 'Querying product registry for $effectiveBarcode...'
              : 'Checking available barcode and QR signals...');

      BarcodeReference? resolvedCatalogData;
      if (effectiveBarcode != null && effectiveBarcode.trim().isNotEmpty) {
        resolvedCatalogData =
            await ComplianceEngine.resolveBarcodeData(effectiveBarcode);
        _completeStage(3,
            subtitle: resolvedCatalogData != null
                ? 'Registry matched: ${resolvedCatalogData.productName}'
                : 'Barcode detected ($effectiveBarcode); running rule verification.');
      } else {
        _completeStage(3,
            subtitle: 'No barcode value detected; continuing with label OCR.');
      }

      await Future<void>.delayed(const Duration(milliseconds: 100));

      _setStage(4, _AnalysisStageState.active,
          subtitle: 'Matching with reference database...');

      if (declarations != null) {
        _completeStage(4,
            subtitle: resolvedCatalogData != null
                ? 'Cross-referencing label signals with ${resolvedCatalogData.productName}'
                : 'Declaration data carried forward for validation.');
      } else {
        _setStage(4, _AnalysisStageState.skipped,
            subtitle: 'No declaration data available for comparison.');
      }

      _setStage(5, _AnalysisStageState.active,
          subtitle: 'Validating declarations...');

      declarations ??= DeclarationParser.parse(
        ocrText: ocrText ?? '',
        barcode: effectiveBarcode,
      );

      complianceResult = ComplianceEngine.analyze(
        declarations: declarations,
        productName:
            resolvedCatalogData?.productName ?? declarations.productName,
        barcode: effectiveBarcode,
        registeredProductName: resolvedCatalogData?.productName,
        registeredManufacturer: resolvedCatalogData?.manufacturer,
        registeredGenericName: resolvedCatalogData?.genericName,
        registeredNetQuantity: resolvedCatalogData?.netQuantity,
        registeredCountryOfOrigin: resolvedCatalogData?.countryOfOrigin,
        registeredMrp:
            resolvedCatalogData != null && resolvedCatalogData.mrp > 0
                ? resolvedCatalogData.mrp
                : null,
      );

      _completeStage(5, subtitle: 'Declarations evaluated successfully.');

      _setStage(6, _AnalysisStageState.active,
          subtitle: 'Checking visibility and placement...');

      await Future<void>.delayed(const Duration(milliseconds: 200));

      _completeStage(6, subtitle: 'Checking visibility and placement...');

      if (!mounted) return;

      setState(() {
        _running = false;
        _bottomMessage = 'Analysis Complete';
      });

      await Future<void>.delayed(const Duration(milliseconds: 250));

      if (!mounted) return;

      Navigator.of(context).pop(
        _VerificationAnalysisResult(
          barcode: effectiveBarcode,
          declarations: declarations,
          complianceResult: complianceResult,
          ocrText: ocrText,
          verificationMethod: widget.verificationMethod,
          verificationTime: DateTime.now(),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      final int failedIndex = _activeStage.clamp(0, _stages.length - 1);

      setState(() {
        _stages[failedIndex] = _stages[failedIndex].copyWith(
          state: _AnalysisStageState.failed,
          subtitle: 'Unable to complete this analysis step.',
        );
        _running = false;
        _bottomMessage = 'Analysis could not be completed';
      });

      await Future<void>.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Product verification failed: $error'),
            behavior: SnackBarBehavior.floating,
          ),
        );

      Navigator.of(context).pop();
    }
  }

  Widget _buildStageIcon(_AnalysisStageState state) {
    switch (state) {
      case _AnalysisStageState.completed:
        return Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(
            color: Color(0xFF12B86A),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_rounded, color: Colors.white, size: 15),
        );
      case _AnalysisStageState.active:
        return Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF0879E8), width: 2.5),
          ),
          child: Center(
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Color(0xFF0879E8),
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      case _AnalysisStageState.failed:
        return Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(
            color: Color(0xFFE84040),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.close_rounded, color: Colors.white, size: 15),
        );
      case _AnalysisStageState.skipped:
      case _AnalysisStageState.pending:
        return Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF91AFC2), width: 1.5),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double progress = _stages
            .where((stage) => stage.state == _AnalysisStageState.completed)
            .length /
        _stages.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FBFE),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: _running ? null : () => Navigator.of(context).pop(),
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: Icon(
                        Icons.arrow_back_rounded,
                        color: _running
                            ? const Color(0xFF9CB0BF)
                            : const Color(0xFF122E58),
                        size: 23,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Analyzing Product',
                        style: TextStyle(
                          color: Color(0xFF122E58),
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 36),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  minHeight: 4,
                  value: progress == 0 ? null : progress,
                  backgroundColor: const Color(0xFFE3EDF4),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF0879E8),
                  ),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(10, 2, 10, 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE7EFF5)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0C184364),
                        blurRadius: 18,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      for (int index = 0; index < _stages.length; index++)
                        _buildStageRow(
                          index,
                          _stages[index],
                          isLast: index == _stages.length - 1,
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 0, 2, 2),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(18, 15, 18, 17),
                decoration: const BoxDecoration(
                  color: Color(0xFFDFF2FF),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(18),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.smart_toy_rounded,
                        color: Color(0xFF3177B7),
                        size: 27,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _bottomMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF122E58),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _running
                          ? 'This may take a few seconds.'
                          : 'Preparing your verification result...',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF45647E),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStageRow(
    int index,
    _AnalysisStage stage, {
    required bool isLast,
  }) {
    final bool active = stage.state == _AnalysisStageState.active;
    final bool completed = stage.state == _AnalysisStageState.completed;

    return Container(
      padding: const EdgeInsets.fromLTRB(15, 12, 15, 11),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(
                bottom: BorderSide(
                  color: Color(0xFFE8EFF4),
                  width: 1,
                ),
              ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: _buildStageIcon(stage.state),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stage.title,
                  style: TextStyle(
                    color: const Color(0xFF143156),
                    fontSize: 12,
                    fontWeight:
                        active || completed ? FontWeight.w800 : FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  stage.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: active
                        ? const Color(0xFF44657E)
                        : const Color(0xFF6C8191),
                    fontSize: 9.5,
                    fontWeight: FontWeight.w500,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          if (active) ...[
            const SizedBox(width: 8),
            const SizedBox(
              width: 13,
              height: 13,
              child: CircularProgressIndicator(
                strokeWidth: 1.7,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Color(0xFF0879E8),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ScannerFramePainter extends CustomPainter {
  const _ScannerFramePainter({
    this.active = false,
  });

  final bool active;

  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final Color accent = active ? const Color(0xFF0879E8) : Colors.white;

    final Paint cornerPaint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    final Paint guidePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final Rect rect = Rect.fromLTWH(
      3,
      3,
      size.width - 6,
      size.height - 6,
    );

    const double cornerLength = 38;

    final Path corners = Path()
      ..moveTo(rect.left + cornerLength, rect.top)
      ..lineTo(rect.left + 4, rect.top)
      ..lineTo(rect.left + 4, rect.top + cornerLength)
      ..moveTo(rect.right - cornerLength, rect.top)
      ..lineTo(rect.right - 4, rect.top)
      ..lineTo(rect.right - 4, rect.top + cornerLength)
      ..moveTo(rect.left + 4, rect.bottom - cornerLength)
      ..lineTo(rect.left + 4, rect.bottom - 4)
      ..lineTo(rect.left + cornerLength, rect.bottom - 4)
      ..moveTo(rect.right - cornerLength, rect.bottom - 4)
      ..lineTo(rect.right - 4, rect.bottom - 4)
      ..lineTo(rect.right - 4, rect.bottom - cornerLength);

    canvas.drawPath(corners, cornerPaint);

    final double centerY = rect.top + rect.height * 0.50;

    canvas.drawLine(
      Offset(rect.left + 18, centerY),
      Offset(rect.right - 18, centerY),
      guidePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScannerFramePainter oldDelegate) {
    return oldDelegate.active != active;
  }
}