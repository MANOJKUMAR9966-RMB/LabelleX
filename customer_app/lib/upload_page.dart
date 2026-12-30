import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'declaration_parser.dart';
import 'models/compliance_result.dart';
import 'ocr_service.dart';
import 'scan_result_page.dart';
import 'services/compliance_engine.dart';
import 'services/image_code_service.dart';
import 'services/verification_history_service.dart';
import 'services/visual_food_quality_service.dart';

class UploadPage extends StatefulWidget {
  const UploadPage({
    super.key,
    this.visualFoodQualityMode = false,
  });

  final bool visualFoodQualityMode;

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  final ImagePicker _imagePicker = ImagePicker();
  final OcrService _ocrService = OcrService();
  final ImageCodeService _imageCodeService = const ImageCodeService();
  final VerificationHistoryService _historyService =
      VerificationHistoryService.instance;
  final VisualFoodQualityService _visualFoodQualityService =
      const VisualFoodQualityService();

  Uint8List? _imageBytes;
  String? _fileName;

  bool _picking = false;
  bool _analyzing = false;

  bool get _busy => _picking || _analyzing;

  Future<void> _pickFromGallery() async {
    if (_busy) return;

    setState(() {
      _picking = true;
    });

    try {
      final XFile? selected = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 92,
      );

      if (selected == null) return;

      final Uint8List bytes = await selected.readAsBytes();

      if (bytes.isEmpty) {
        _showMessage('The selected image could not be read.');
        return;
      }

      if (!mounted) return;

      setState(() {
        _imageBytes = bytes;
        _fileName = selected.name;
      });
    } catch (error) {
      if (!mounted) return;
      _showMessage(_friendlyImageError(error));
    } finally {
      if (mounted) {
        setState(() {
          _picking = false;
        });
      }
    }
  }

  Future<void> _takePhoto() async {
    if (_busy) return;

    if (kIsWeb) {
      _showMessage('Camera capture is available in the Android app.');
      return;
    }

    try {
      final CameraCaptureResult? result =
          await Navigator.of(context).push<CameraCaptureResult>(
        MaterialPageRoute(
          builder: (_) => _ProductCameraPage(
            visualFoodQualityMode: widget.visualFoodQualityMode,
          ),
        ),
      );

      if (result == null || result.bytes.isEmpty) return;

      if (!mounted) return;

      setState(() {
        _imageBytes = result.bytes;
        _fileName = 'camera_capture.jpg';
      });
    } catch (_) {
      if (!mounted) return;
      _showMessage('Could not capture the product photo.');
    }
  }

  Future<void> _analyzeLabel() async {
    final Uint8List? bytes = _imageBytes;

    if (bytes == null || bytes.isEmpty || _busy) return;

    setState(() {
      _analyzing = true;
    });

    try {
      if (widget.visualFoodQualityMode) {
        final VisualFoodQualityResult visualResult =
            await _visualFoodQualityService.analyze(bytes);

        final historyRecord = _historyService.createVisualFoodQualityRecord(
          result: visualResult,
        );

        await _historyService.saveRecord(historyRecord);

        if (!mounted) return;

        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => _VisualFoodQualityResultPage(
              result: visualResult,
            ),
          ),
        );

        return;
      }

      final ImageCodeResult? code = await _imageCodeService.detect(bytes);
      final String? barcode = _cleanString(code?.value);

      final OcrTextResult ocrResult = await _ocrService.recognizeBytes(bytes);
      final String ocrText = ocrResult.fullText.trim();

      final ProductDeclarations declarations = DeclarationParser.parse(
        ocrText: ocrText,
        barcode: barcode,
      );

      final ComplianceResult complianceResult = ComplianceEngine.analyze(
        declarations: declarations,
        productName: declarations.productName,
        barcode: barcode,
      );

      final DateTime verificationTime = DateTime.now();

      final historyRecord = _historyService.createRecord(
        verificationMethod: 'Upload Product',
        verifiedAt: verificationTime,
        declarations: declarations,
        complianceResult: complianceResult,
        barcode: barcode,
        ocrText: ocrText,
      );

      await _historyService.saveRecord(historyRecord);

      if (!mounted) return;

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ScanResultPage(
            barcode: barcode,
            declarations: declarations,
            complianceResult: complianceResult,
            ocrText: ocrText,
            productImageBytes: bytes,
            verificationMethod: 'Upload Product',
            verificationTime: verificationTime,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      _showMessage(_friendlyAnalysisError(error));
    } finally {
      if (mounted) {
        setState(() {
          _analyzing = false;
        });
      }
    }
  }

  void _clearImage() {
    if (_busy) return;
    setState(() {
      _imageBytes = null;
      _fileName = null;
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
  }

  String _friendlyImageError(Object error) {
    final String value = error.toString().toLowerCase();
    if (value.contains('permission') || value.contains('denied')) {
      return 'Image access was denied. Please allow image access and try again.';
    }
    return 'Could not select the product image. Please try again.';
  }

  String _friendlyAnalysisError(Object error) {
    final String value = error.toString().toLowerCase();
    if (value.contains('ocr') || value.contains('text')) {
      if (kIsWeb) {
        return 'Web OCR could not process this image. Try a clearer product-label image.';
      }
      return 'The product label could not be read reliably. Try a clearer photo.';
    }
    return 'Could not complete product analysis. Please try again.';
  }

  String? _cleanString(String? value) {
    if (value == null) return null;
    final String cleaned = value.trim();
    if (cleaned.isEmpty) return null;
    return cleaned;
  }

  @override
  void dispose() {
    _ocrService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool hasImage = _imageBytes != null && _imageBytes!.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F9FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F9FB),
        foregroundColor: const Color(0xFF163746),
        elevation: 0,
        titleSpacing: 20,
        title: Text(
          widget.visualFoodQualityMode ? 'Visual Food Quality' : 'Upload Product',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.visualFoodQualityMode
                    ? 'Screen food quality visually'
                    : 'Analyze a product label',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF163746),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                widget.visualFoodQualityMode
                    ? 'Upload or capture a clear food image for visual quality screening.'
                    : 'Upload a package image or capture one with your camera.',
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: Color(0xFF71818A),
                ),
              ),
              const SizedBox(height: 20),
              _InputCard(
                hasImage: hasImage,
                imageBytes: _imageBytes,
                fileName: _fileName,
                busy: _busy,
                onGallery: _pickFromGallery,
                onCamera: _takePhoto,
                onClear: _clearImage,
              ),
              if (hasImage) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton.icon(
                    onPressed: _analyzing ? null : _analyzeLabel,
                    icon: _analyzing
                        ? const SizedBox(
                            width: 19,
                            height: 19,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.document_scanner_rounded),
                    label: Text(
                      _analyzing
                          ? (widget.visualFoodQualityMode
                              ? 'SCREENING FOOD QUALITY...'
                              : 'ANALYZING LABEL...')
                          : (widget.visualFoodQualityMode
                              ? 'SCREEN FOOD QUALITY'
                              : 'ANALYZE LABEL'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF176B87),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              _InformationCard(
                icon: Icons.auto_awesome_rounded,
                title: 'What happens next',
                description: widget.visualFoodQualityMode
                    ? 'Metrify screens observable visual characteristics and stores the screening result in your local history.'
                    : 'Metrify reads the label, extracts declarations, applies the compliance rules and stores the completed verification in your local history.',
              ),
              const SizedBox(height: 12),
              _InformationCard(
                icon: Icons.info_outline_rounded,
                title: widget.visualFoodQualityMode
                    ? 'Visual screening limitation'
                    : 'Evidence-aware verification',
                description: widget.visualFoodQualityMode
                    ? 'This screening does not establish food safety, microbial contamination, exact freshness, expiry or remaining shelf life. Physical inspection may still be required.'
                    : 'Barcode data is used as an identity signal. Automated label checks remain separate from evidence that requires stronger visual or reference validation.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InputCard extends StatelessWidget {
  const _InputCard({
    required this.hasImage,
    required this.imageBytes,
    required this.fileName,
    required this.busy,
    required this.onGallery,
    required this.onCamera,
    required this.onClear,
  });

  final bool hasImage;
  final Uint8List? imageBytes;
  final String? fileName;
  final bool busy;
  final VoidCallback onGallery;
  final VoidCallback onCamera;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE1EAED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!hasImage)
            _EmptyImageArea(
              onGallery: onGallery,
              onCamera: onCamera,
              busy: busy,
            )
          else
            Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Image.memory(
                      imageBytes!,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.image_outlined,
                      size: 18,
                      color: Color(0xFF176B87),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        fileName ?? 'Product image',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF344952),
                        ),
                      ),
                    ),
                    if (!busy)
                      IconButton(
                        onPressed: onClear,
                        tooltip: 'Remove image',
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 20,
                        ),
                      ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _EmptyImageArea extends StatelessWidget {
  const _EmptyImageArea({
    required this.onGallery,
    required this.onCamera,
    required this.busy,
  });

  final VoidCallback onGallery;
  final VoidCallback onCamera;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF5F8),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Icon(
            Icons.add_photo_alternate_rounded,
            color: Color(0xFF176B87),
            size: 37,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Add product image',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF263942),
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Use a clear image showing the package label or food item.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            height: 1.4,
            color: Color(0xFF71818A),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 50,
                child: FilledButton.icon(
                  onPressed: busy ? null : onGallery,
                  icon: const Icon(
                    Icons.photo_library_outlined,
                    size: 20,
                  ),
                  label: const Text(
                    'GALLERY',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF176B87),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: busy ? null : onCamera,
                  icon: const Icon(
                    Icons.photo_camera_outlined,
                    size: 20,
                  ),
                  label: const Text(
                    'TAKE PHOTO',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF176B87),
                    side: const BorderSide(
                      color: Color(0xFFBFD6DE),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _InformationCard extends StatelessWidget {
  const _InformationCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE1EAED)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF5F8),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF176B87),
              size: 20,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF344952),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 11.5,
                    height: 1.45,
                    color: Color(0xFF71818A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CameraCaptureResult {
  const CameraCaptureResult({
    required this.bytes,
  });

  final Uint8List bytes;
}

class _ProductCameraPage extends StatefulWidget {
  const _ProductCameraPage({
    this.visualFoodQualityMode = false,
  });

  final bool visualFoodQualityMode;

  @override
  State<_ProductCameraPage> createState() => _ProductCameraPageState();
}

class _ProductCameraPageState extends State<_ProductCameraPage> {
  CameraController? _controller;
  bool _initializing = true;
  bool _capturing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final List<CameraDescription> cameras = await availableCameras();

      if (cameras.isEmpty) {
        throw StateError('No camera is available.');
      }

      CameraDescription selected = cameras.first;

      for (final CameraDescription camera in cameras) {
        if (camera.lensDirection == CameraLensDirection.back) {
          selected = camera;
          break;
        }
      }

      final CameraController controller = CameraController(
        selected,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _controller = controller;
        _initializing = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _initializing = false;
        _errorMessage = 'Camera could not be opened.';
      });
    }
  }

  Future<void> _capture() async {
    final CameraController? controller = _controller;

    if (controller == null || !controller.value.isInitialized || _capturing) {
      return;
    }

    setState(() {
      _capturing = true;
    });

    try {
      final XFile picture = await controller.takePicture();
      final Uint8List bytes = await picture.readAsBytes();

      if (!mounted) return;

      Navigator.of(context).pop(
        CameraCaptureResult(bytes: bytes),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _capturing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not capture the photo. Please try again.'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final CameraController? controller = _controller;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.visualFoodQualityMode
              ? 'Take Food Photo'
              : 'Take Product Photo',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (controller != null && controller.value.isInitialized)
            CameraPreview(controller)
          else
            Center(
              child: _CameraLoadingState(
                message: _errorMessage ?? 'Opening camera...',
              ),
            ),
          IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.55),
                  width: 2,
                ),
              ),
              margin: const EdgeInsets.fromLTRB(24, 70, 24, 135),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 25,
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  Text(
                    widget.visualFoodQualityMode
                        ? 'Capture the food item clearly for visual screening'
                        : 'Capture the product label clearly',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: controller != null &&
                            !_initializing &&
                            _errorMessage == null
                        ? _capture
                        : null,
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(
                          color: const Color(0xFF176B87),
                          width: 6,
                        ),
                      ),
                      child: _capturing
                          ? const Padding(
                              padding: EdgeInsets.all(18),
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Color(0xFF176B87),
                              ),
                            )
                          : const Icon(
                              Icons.photo_camera_rounded,
                              color: Color(0xFF176B87),
                              size: 28,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CameraLoadingState extends StatelessWidget {
  const _CameraLoadingState({
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (message.contains('Opening'))
          const CircularProgressIndicator(
            color: Colors.white,
          )
        else
          const Icon(
            Icons.no_photography_outlined,
            color: Colors.white,
            size: 46,
          ),
        const SizedBox(height: 14),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

class _VisualFoodQualityResultPage extends StatelessWidget {
  const _VisualFoodQualityResultPage({
    required this.result,
  });

  final VisualFoodQualityResult result;

  Color get _statusColor {
    switch (result.status) {
      case 'GOOD VISUAL CONDITION':
        return const Color(0xFF168A62);
      case 'QUALITY DEGRADATION INDICATORS':
        return const Color(0xFFC0392B);
      default:
        return const Color(0xFFD27A00);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F9FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F9FB),
        foregroundColor: const Color(0xFF163746),
        elevation: 0,
        title: const Text(
          'Visual Food Quality',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _statusColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _statusColor.withValues(alpha: 0.25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'VISUAL SCREENING RESULT',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                      color: Color(0xFF71818A),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    result.status,
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      color: _statusColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _VisualMetric(
                          label: 'Screening score',
                          value: '${result.score.toStringAsFixed(0)} / 100',
                        ),
                      ),
                      Expanded(
                        child: _VisualMetric(
                          label: 'Confidence',
                          value: result.confidence,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _VisualResultCard(
              title: 'Observable indicators',
              icon: Icons.visibility_outlined,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: result.observations
                    .map(
                      (String observation) => Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 6),
                              child: Icon(
                                Icons.circle,
                                size: 6,
                                color: Color(0xFF176B87),
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                observation,
                                style: const TextStyle(
                                  fontSize: 12,
                                  height: 1.45,
                                  color: Color(0xFF596E77),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 14),
            _VisualResultCard(
              title: 'Analysis record',
              icon: Icons.schedule_outlined,
              child: Text(
                'Analyzed: ${_formatDateTime(result.analyzedAt)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF596E77),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E8),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFE7C97A),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: Color(0xFF9A6A00),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      result.limitation,
                      style: const TextStyle(
                        fontSize: 11.5,
                        height: 1.45,
                        color: Color(0xFF725A20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime value) {
    final String day = value.day.toString().padLeft(2, '0');
    final String month = value.month.toString().padLeft(2, '0');
    final String year = value.year.toString();
    final String hour = value.hour.toString().padLeft(2, '0');
    final String minute = value.minute.toString().padLeft(2, '0');
    return '$day/$month/$year $hour:$minute';
  }
}

class _VisualMetric extends StatelessWidget {
  const _VisualMetric({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Color(0xFF71818A),
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF263942),
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _VisualResultCard extends StatelessWidget {
  const _VisualResultCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE1EAED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: const Color(0xFF176B87),
                size: 20,
              ),
              const SizedBox(width: 9),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF263942),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}