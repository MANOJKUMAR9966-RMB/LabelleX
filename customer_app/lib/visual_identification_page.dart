import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'services/vision_identity_service.dart';

class VisualIdentificationPage extends StatefulWidget {
  const VisualIdentificationPage({
    super.key,
  });

  @override
  State<VisualIdentificationPage> createState() =>
      _VisualIdentificationPageState();
}

class _VisualIdentificationPageState
    extends State<VisualIdentificationPage> {
  final ImagePicker _imagePicker = ImagePicker();

  final VisionIdentityService
      _visionIdentityService =
      const VisionIdentityService();

  Uint8List? _imageBytes;
  String? _fileName;

  VisionIdentityResult? _result;

  bool _picking = false;
  bool _analyzing = false;

  bool get _busy =>
      _picking || _analyzing;

  Future<void> _pickFromGallery() async {
    if (_busy) {
      return;
    }

    setState(() {
      _picking = true;
      _result = null;
    });

    try {
      final XFile? selected =
          await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 92,
      );

      if (selected == null) {
        return;
      }

      final Uint8List bytes =
          await selected.readAsBytes();

      if (bytes.isEmpty) {
        _showMessage(
          'The selected image could not be read.',
        );
        return;
      }

      if (!mounted) {
        return;
      }

      setState(() {
        _imageBytes = bytes;
        _fileName = selected.name;
        _result = null;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      _showMessage(
        _friendlyImageError(error),
      );
    } finally {
      if (mounted) {
        setState(() {
          _picking = false;
        });
      }
    }
  }

  Future<void> _takePhoto() async {
    if (_busy) {
      return;
    }

    if (kIsWeb) {
      _showMessage(
        'Camera capture is available in the Android app.',
      );
      return;
    }

    setState(() {
      _result = null;
    });

    try {
      final VisualCameraCaptureResult?
          result =
          await Navigator.of(context)
              .push<
                  VisualCameraCaptureResult>(
        MaterialPageRoute(
          builder: (_) =>
              const _VisualCameraPage(),
        ),
      );

      if (result == null ||
          result.bytes.isEmpty) {
        return;
      }

      if (!mounted) {
        return;
      }

      setState(() {
        _imageBytes = result.bytes;
        _fileName =
            'visual_capture.jpg';
        _result = null;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      _showMessage(
        'Could not capture the photo.',
      );
    }
  }

  Future<void> _identifyImage() async {
    final Uint8List? bytes =
        _imageBytes;

    if (bytes == null ||
        bytes.isEmpty ||
        _busy) {
      return;
    }

    setState(() {
      _analyzing = true;
      _result = null;
    });

    try {
      final VisionIdentityResult result =
          await _visionIdentityService
              .identify(
        imageBytes: bytes,
        mimeType: _guessMimeType(
          _fileName,
        ),
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _result = result;
      });
    } on VisionIdentityException catch (
        error) {
      if (!mounted) {
        return;
      }

      _showMessage(
        error.message,
      );
    } catch (_) {
      if (!mounted) {
        return;
      }

      _showMessage(
        'Could not identify the item. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _analyzing = false;
        });
      }
    }
  }

  void _clearImage() {
    if (_busy) {
      return;
    }

    setState(() {
      _imageBytes = null;
      _fileName = null;
      _result = null;
    });
  }

  void _showMessage(
    String message,
  ) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
  }

  String _friendlyImageError(
    Object error,
  ) {
    final String value =
        error.toString().toLowerCase();

    if (value.contains('permission') ||
        value.contains('denied')) {
      return 'Image access was denied. Please allow image access and try again.';
    }

    return 'Could not select the image. Please try again.';
  }

  String _guessMimeType(
    String? fileName,
  ) {
    final String name =
        fileName?.trim().toLowerCase() ??
            '';

    if (name.endsWith('.png')) {
      return 'image/png';
    }

    if (name.endsWith('.webp')) {
      return 'image/webp';
    }

    if (name.endsWith('.gif')) {
      return 'image/gif';
    }

    return 'image/jpeg';
  }

  String _formatConfidence(
    String value,
  ) {
    switch (value.trim().toUpperCase()) {
      case 'HIGH':
        return 'High';

      case 'MODERATE':
        return 'Moderate';

      case 'LOW':
        return 'Low';

      default:
        return value.trim().isEmpty
            ? 'Unknown'
            : value;
    }
  }

  String _formatPackaging(
    String value,
  ) {
    switch (value.trim().toUpperCase()) {
      case 'PACKAGED':
        return 'Packaged';

      case 'LOOSE_OR_LOCAL':
        return 'Loose / Local';

      case 'UNCLEAR':
        return 'Unclear';

      default:
        return value.trim().isEmpty
            ? 'Unclear'
            : value;
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final bool hasImage =
        _imageBytes != null &&
        _imageBytes!.isNotEmpty;

    return Scaffold(
      backgroundColor:
          const Color(0xFFF6F9FB),
      appBar: AppBar(
        backgroundColor:
            const Color(0xFFF6F9FB),
        foregroundColor:
            const Color(0xFF163746),
        elevation: 0,
        titleSpacing: 20,
        title: const Text(
          'What Is This?',
          style: TextStyle(
            fontWeight:
                FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child:
            SingleChildScrollView(
          padding:
              const EdgeInsets.fromLTRB(
            18,
            10,
            18,
            30,
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              const Text(
                'Identify an item from a photo',
                style: TextStyle(
                  fontSize: 28,
                  height: 1.15,
                  fontWeight:
                      FontWeight.w900,
                  color:
                      Color(0xFF163746),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Show Metrify an item and it will try to identify what is visible and describe its observable characteristics.',
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.5,
                  color:
                      Color(0xFF71818A),
                ),
              ),
              const SizedBox(height: 20),
              _ImageInputCard(
                hasImage: hasImage,
                imageBytes: _imageBytes,
                fileName: _fileName,
                busy: _busy,
                onGallery:
                    _pickFromGallery,
                onCamera:
                    _takePhoto,
                onClear:
                    _clearImage,
              ),
              if (hasImage) ...[
                const SizedBox(height: 15),
                SizedBox(
                  width:
                      double.infinity,
                  height: 54,
                  child:
                      FilledButton.icon(
                    onPressed:
                        _busy
                            ? null
                            : _identifyImage,
                    icon: _analyzing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child:
                                CircularProgressIndicator(
                              strokeWidth:
                                  2.3,
                              color:
                                  Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons
                                .auto_awesome_rounded,
                          ),
                    label: Text(
                      _analyzing
                          ? 'UNDERSTANDING IMAGE...'
                          : 'WHAT IS THIS?',
                      style:
                          const TextStyle(
                        fontWeight:
                            FontWeight.w900,
                        letterSpacing: 0.3,
                      ),
                    ),
                    style:
                        FilledButton.styleFrom(
                      backgroundColor:
                          const Color(
                        0xFF176B87,
                      ),
                      foregroundColor:
                          Colors.white,
                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(
                          16,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              if (_result != null) ...[
                const SizedBox(height: 24),
                _IdentificationResultCard(
                  result: _result!,
                  formatConfidence:
                      _formatConfidence,
                  formatPackaging:
                      _formatPackaging,
                ),
              ],
              const SizedBox(height: 20),
              _InformationCard(
                icon:
                    Icons.visibility_outlined,
                title:
                    'Visual understanding',
                description:
                    'This feature identifies and describes what is visible in the image. It is separate from Metrify compliance verification.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImageInputCard
    extends StatelessWidget {
  const _ImageInputCard({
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
  Widget build(
    BuildContext context,
  ) {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(16),
      decoration:
          BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(20),
        border: Border.all(
          color:
              const Color(0xFFE0E9EC),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          if (!hasImage)
            _EmptyVisualImageArea(
              busy: busy,
              onGallery:
                  onGallery,
              onCamera:
                  onCamera,
            )
          else
            Column(
              children: [
                ClipRRect(
                  borderRadius:
                      BorderRadius.circular(16),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child:
                        Image.memory(
                      imageBytes!,
                      fit:
                          BoxFit.cover,
                      gaplessPlayback:
                          true,
                    ),
                  ),
                ),
                const SizedBox(
                  height: 12,
                ),
                Row(
                  children: [
                    const Icon(
                      Icons
                          .image_outlined,
                      size: 18,
                      color:
                          Color(0xFF176B87),
                    ),
                    const SizedBox(
                      width: 8,
                    ),
                    Expanded(
                      child: Text(
                        fileName ??
                            'Item image',
                        maxLines: 1,
                        overflow:
                            TextOverflow
                                .ellipsis,
                        style:
                            const TextStyle(
                          fontSize: 12,
                          fontWeight:
                              FontWeight.w700,
                          color:
                              Color(
                            0xFF344952,
                          ),
                        ),
                      ),
                    ),
                    if (!busy)
                      IconButton(
                        onPressed:
                            onClear,
                        tooltip:
                            'Remove image',
                        icon:
                            const Icon(
                          Icons
                              .close_rounded,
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

class _EmptyVisualImageArea
    extends StatelessWidget {
  const _EmptyVisualImageArea({
    required this.busy,
    required this.onGallery,
    required this.onCamera,
  });

  final bool busy;
  final VoidCallback onGallery;
  final VoidCallback onCamera;

  @override
  Widget build(
    BuildContext context,
  ) {
    return Column(
      children: [
        Container(
          width: 78,
          height: 78,
          decoration:
              BoxDecoration(
            color:
                const Color(0xFFEAF5F8),
            borderRadius:
                BorderRadius.circular(23),
          ),
          child: const Icon(
            Icons
                .image_search_rounded,
            color:
                Color(0xFF176B87),
            size: 40,
          ),
        ),
        const SizedBox(
          height: 16,
        ),
        const Text(
          'Show me the item',
          textAlign:
              TextAlign.center,
          style: TextStyle(
            fontSize: 19,
            fontWeight:
                FontWeight.w800,
            color:
                Color(0xFF263942),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'You can show a package, a single food item, or another visible object.',
          textAlign:
              TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            height: 1.45,
            color:
                Color(0xFF71818A),
          ),
        ),
        const SizedBox(
          height: 18,
        ),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 50,
                child:
                    FilledButton.icon(
                  onPressed:
                      busy
                          ? null
                          : onGallery,
                  icon:
                      const Icon(
                    Icons
                        .photo_library_outlined,
                    size: 20,
                  ),
                  label: const Text(
                    'GALLERY',
                    style:
                        TextStyle(
                      fontWeight:
                          FontWeight.w800,
                    ),
                  ),
                  style:
                      FilledButton.styleFrom(
                    backgroundColor:
                        const Color(
                      0xFF176B87,
                    ),
                    foregroundColor:
                        Colors.white,
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius
                              .circular(
                        14,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(
              width: 10,
            ),
            Expanded(
              child: SizedBox(
                height: 50,
                child:
                    OutlinedButton
                        .icon(
                  onPressed:
                      busy
                          ? null
                          : onCamera,
                  icon:
                      const Icon(
                    Icons
                        .photo_camera_outlined,
                    size: 20,
                  ),
                  label: const Text(
                    'TAKE PHOTO',
                    style:
                        TextStyle(
                      fontWeight:
                          FontWeight.w800,
                    ),
                  ),
                  style:
                      OutlinedButton
                          .styleFrom(
                    foregroundColor:
                        const Color(
                      0xFF176B87,
                    ),
                    side:
                        const BorderSide(
                      color:
                          Color(
                        0xFFBFD6DE,
                      ),
                    ),
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius
                              .circular(
                        14,
                      ),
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

class _IdentificationResultCard
    extends StatelessWidget {
  const _IdentificationResultCard({
    required this.result,
    required this.formatConfidence,
    required this.formatPackaging,
  });

  final VisionIdentityResult result;

  final String Function(
    String value,
  ) formatConfidence;

  final String Function(
    String value,
  ) formatPackaging;

  @override
  Widget build(
    BuildContext context,
  ) {
    final bool hasEvidence =
        result.visualEvidence
            .isNotEmpty;

    final bool hasConflict =
        result.identityConflict;

    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(20),
      decoration:
          BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(22),
        border: Border.all(
          color:
              const Color(0xFFDCE5E9),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration:
                    BoxDecoration(
                  color:
                      const Color(
                    0xFFEAF5F8,
                  ),
                  borderRadius:
                      BorderRadius.circular(
                    14,
                  ),
                ),
                child: const Icon(
                  Icons
                      .auto_awesome_rounded,
                  color:
                      Color(0xFF176B87),
                  size: 25,
                ),
              ),
              const SizedBox(
                width: 12,
              ),
              const Expanded(
                child: Text(
                  'What is this?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight:
                        FontWeight.w900,
                    color:
                        Color(0xFF163746),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 20,
          ),
          _ResultField(
            label:
                'Name',
            value:
                result.productName,
            icon:
                Icons
                    .inventory_2_outlined,
          ),
          const SizedBox(
            height: 12,
          ),
          _ResultField(
            label:
                'Brand',
            value:
                result.brand,
            icon:
                Icons
                    .branding_watermark_outlined,
          ),
          const SizedBox(
            height: 12,
          ),
          _ResultField(
            label:
                'Category',
            value:
                result.category,
            icon:
                Icons
                    .category_outlined,
          ),
          const SizedBox(
            height: 12,
          ),
          _ResultField(
            label:
                'Packaging',
            value:
                formatPackaging(
              result.packagingType,
            ),
            icon:
                Icons
                    .inventory_2_outlined,
          ),
          const SizedBox(
            height: 12,
          ),
          _ResultField(
            label:
                'Identification confidence',
            value:
                formatConfidence(
              result.identityConfidence,
            ),
            icon:
                Icons
                    .verified_outlined,
          ),
          if (hasEvidence) ...[
            const SizedBox(
              height: 18,
            ),
            const Text(
              'Visible characteristics',
              style: TextStyle(
                fontSize: 15,
                fontWeight:
                    FontWeight.w900,
                color:
                    Color(0xFF344952),
              ),
            ),
            const SizedBox(
              height: 9,
            ),
            for (
              int i = 0;
              i <
                  result.visualEvidence
                      .length;
              i++
            )
              Padding(
                padding:
                    const EdgeInsets.only(
                  bottom: 7,
                ),
                child: Row(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    const Padding(
                      padding:
                          EdgeInsets.only(
                        top: 5,
                      ),
                      child:
                          Icon(
                        Icons
                            .circle,
                        size: 6,
                        color:
                            Color(
                          0xFF176B87,
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 9,
                    ),
                    Expanded(
                      child: Text(
                        result
                            .visualEvidence[i],
                        style:
                            const TextStyle(
                          fontSize:
                              12.5,
                          height: 1.45,
                          color:
                              Color(
                            0xFF52666E,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
          if (hasConflict) ...[
            const SizedBox(
              height: 14,
            ),
            Container(
              width:
                  double.infinity,
              padding:
                  const EdgeInsets.all(
                13,
              ),
              decoration:
                  BoxDecoration(
                color:
                    const Color(
                  0xFFFFF5E4,
                ),
                borderRadius:
                    BorderRadius.circular(
                  14,
                ),
                border:
                    Border.all(
                  color:
                      const Color(
                    0xFFF0D29A,
                  ),
                ),
              ),
              child: Row(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                children: [
                  const Icon(
                    Icons
                        .warning_amber_rounded,
                    color:
                        Color(0xFFD27A00),
                    size: 21,
                  ),
                  const SizedBox(
                    width: 9,
                  ),
                  Expanded(
                    child: Text(
                      result
                              .identityConflictReason
                              .trim()
                              .isNotEmpty
                          ? result
                              .identityConflictReason
                          : 'Some identification signals do not agree. Review the image.',
                      style:
                          const TextStyle(
                        fontSize: 12,
                        height: 1.45,
                        color:
                            Color(
                          0xFF765D35,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(
            height: 18,
          ),
          Container(
            width:
                double.infinity,
            padding:
                const EdgeInsets.all(
              13,
            ),
            decoration:
                BoxDecoration(
              color:
                  const Color(
                0xFFF1F7F9,
              ),
              borderRadius:
                  BorderRadius.circular(
                14,
              ),
            ),
            child: const Row(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                Icon(
                  Icons
                      .info_outline_rounded,
                  color:
                      Color(0xFF176B87),
                  size: 20,
                ),
                SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'This result describes what can be identified from the photo. It is not a compliance decision and does not prove authenticity, food safety, freshness or legal compliance.',
                    style:
                        TextStyle(
                      fontSize: 11.5,
                      height: 1.5,
                      color:
                          Color(
                        0xFF52666E,
                      ),
                    ),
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

class _ResultField
    extends StatelessWidget {
  const _ResultField({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(13),
      decoration:
          BoxDecoration(
        color:
            const Color(0xFFF8FAFB),
        borderRadius:
            BorderRadius.circular(14),
        border: Border.all(
          color:
              const Color(0xFFE4ECEF),
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color:
                const Color(0xFF176B87),
            size: 21,
          ),
          const SizedBox(
            width: 10,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style:
                      const TextStyle(
                    fontSize: 10.5,
                    fontWeight:
                        FontWeight.w700,
                    color:
                        Color(0xFF71818A),
                  ),
                ),
                const SizedBox(
                  height: 3,
                ),
                Text(
                  value.trim().isEmpty
                      ? 'Unknown'
                      : value,
                  style:
                      const TextStyle(
                    fontSize: 14,
                    fontWeight:
                        FontWeight.w800,
                    color:
                        Color(0xFF253A43),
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

class _InformationCard
    extends StatelessWidget {
  const _InformationCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(15),
      decoration:
          BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(16),
        border: Border.all(
          color:
              const Color(0xFFE0E9EC),
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration:
                BoxDecoration(
              color:
                  const Color(0xFFEAF5F8),
              borderRadius:
                  BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color:
                  const Color(0xFF176B87),
              size: 20,
            ),
          ),
          const SizedBox(
            width: 11,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style:
                      const TextStyle(
                    fontSize: 13,
                    fontWeight:
                        FontWeight.w800,
                    color:
                        Color(0xFF344952),
                  ),
                ),
                const SizedBox(
                  height: 4,
                ),
                Text(
                  description,
                  style:
                      const TextStyle(
                    fontSize: 11.5,
                    height: 1.45,
                    color:
                        Color(0xFF71818A),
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

class VisualCameraCaptureResult {
  const VisualCameraCaptureResult({
    required this.bytes,
  });

  final Uint8List bytes;
}

class _VisualCameraPage
    extends StatefulWidget {
  const _VisualCameraPage();

  @override
  State<_VisualCameraPage> createState() =>
      _VisualCameraPageState();
}

class _VisualCameraPageState
    extends State<_VisualCameraPage> {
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
      final List<CameraDescription>
          cameras =
          await availableCameras();

      if (cameras.isEmpty) {
        throw StateError(
          'No camera is available.',
        );
      }

      CameraDescription selected =
          cameras.first;

      for (
        final CameraDescription
            camera
        in cameras
      ) {
        if (camera.lensDirection ==
            CameraLensDirection.back) {
          selected = camera;
          break;
        }
      }

      final CameraController
          controller =
          CameraController(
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
      if (!mounted) {
        return;
      }

      setState(() {
        _initializing = false;
        _errorMessage =
            'Camera could not be opened.';
      });
    }
  }

  Future<void> _capture() async {
    final CameraController?
        controller =
        _controller;

    if (controller == null ||
        !controller.value.isInitialized ||
        _capturing) {
      return;
    }

    setState(() {
      _capturing = true;
    });

    try {
      final XFile picture =
          await controller.takePicture();

      final Uint8List bytes =
          await picture.readAsBytes();

      if (!mounted) {
        return;
      }

      Navigator.of(context).pop(
        VisualCameraCaptureResult(
          bytes: bytes,
        ),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _capturing = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Could not capture the photo. Please try again.',
          ),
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
  Widget build(
    BuildContext context,
  ) {
    final CameraController?
        controller =
        _controller;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Take Photo',
          style: TextStyle(
            fontWeight:
                FontWeight.w700,
          ),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (controller != null &&
              controller.value.isInitialized)
            CameraPreview(controller)
          else
            Center(
              child:
                  _VisualCameraLoadingState(
                message:
                    _errorMessage ??
                        'Opening camera...',
              ),
            ),
          IgnorePointer(
            child: Container(
              decoration:
                  BoxDecoration(
                border: Border.all(
                  color:
                      Colors.white.withValues(
                    alpha: 0.55,
                  ),
                  width: 2,
                ),
              ),
              margin:
                  const EdgeInsets.fromLTRB(
                24,
                70,
                24,
                150,
              ),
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
                  const Text(
                    'Show the item clearly',
                    textAlign:
                        TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight:
                          FontWeight.w700,
                    ),
                  ),
                  const SizedBox(
                    height: 12,
                  ),
                  GestureDetector(
                    onTap:
                        controller != null &&
                                !_initializing &&
                                _errorMessage ==
                                    null
                            ? _capture
                            : null,
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration:
                          BoxDecoration(
                        shape:
                            BoxShape.circle,
                        color: Colors.white,
                        border:
                            Border.all(
                          color:
                              const Color(
                            0xFF176B87,
                          ),
                          width: 6,
                        ),
                      ),
                      child: _capturing
                          ? const Padding(
                              padding:
                                  EdgeInsets.all(
                                18,
                              ),
                              child:
                                  CircularProgressIndicator(
                                strokeWidth:
                                    2.5,
                                color:
                                    Color(
                                  0xFF176B87,
                                ),
                              ),
                            )
                          : const Icon(
                              Icons
                                  .photo_camera_rounded,
                              color:
                                  Color(
                                0xFF176B87,
                              ),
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

class _VisualCameraLoadingState
    extends StatelessWidget {
  const _VisualCameraLoadingState({
    required this.message,
  });

  final String message;

  @override
  Widget build(
    BuildContext context,
  ) {
    return Column(
      mainAxisSize:
          MainAxisSize.min,
      children: [
        if (message.contains(
          'Opening',
        ))
          const CircularProgressIndicator(
            color: Colors.white,
          )
        else
          const Icon(
            Icons
                .no_photography_outlined,
            color: Colors.white,
            size: 46,
          ),
        const SizedBox(height: 14),
        Text(
          message,
          textAlign:
              TextAlign.center,
          style:
              const TextStyle(
            color: Colors.white,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}