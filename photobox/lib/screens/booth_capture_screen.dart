import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import '../core/theme/y2k_theme.dart';
import '../models/booth_session.dart';
import '../providers/booth_session_provider.dart';
import '../utils/camera_image_converter.dart';
import '../widgets/ar_face_overlay.dart';
import '../widgets/camera_setup_overlay.dart';
import '../widgets/y2k_chrome_widgets.dart';
import 'strip_editor_screen.dart';

/// Step 2 & Step 3 — Live Camera Preview + AR Face Tracking + Filter
/// dilanjutkan Sesi Foto Multi-Shot otomatis (3... 2... 1... SMILE! + Screen Flash).
class BoothCaptureScreen extends ConsumerStatefulWidget {
  const BoothCaptureScreen({super.key, this.retakeSlotIndex});

  /// Jika diisi, hanya mengambil ulang satu slot tertentu lalu kembali ke Editor.
  final int? retakeSlotIndex;

  @override
  ConsumerState<BoothCaptureScreen> createState() => _BoothCaptureScreenState();
}

class _BoothCaptureScreenState extends ConsumerState<BoothCaptureScreen> {
  List<CameraDescription> _cameras = [];
  int _cameraIndex = 0;
  CameraController? _controller;
  bool _isInitializing = true;
  String? _cameraError;

  late final FaceDetector _faceDetector;
  bool _isDetecting = false;
  List<Face> _faces = [];
  Size _imageSize = Size.zero;

  bool _isCapturingSession = false;
  String _countdownLabel = '';
  int _currentSlotDisplay = 1;
  double _flashOpacity = 0.0;

  @override
  void initState() {
    super.initState();
    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        enableLandmarks: true,
        enableTracking: true,
        performanceMode: FaceDetectorMode.fast,
      ),
    );
    _initCameras();
  }

  Future<void> _initCameras() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() {
          _cameraError = 'Kamera tidak ditemukan pada perangkat ini.';
          _isInitializing = false;
        });
        return;
      }

      // Prioritaskan kamera depan untuk photobooth selfie
      final frontIdx = _cameras.indexWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
      );
      _cameraIndex = frontIdx >= 0 ? frontIdx : 0;
      await _startCamera(_cameras[_cameraIndex]);
    } catch (e) {
      if (mounted) {
        setState(() {
          _cameraError = 'Gagal mengakses kamera: $e';
          _isInitializing = false;
        });
      }
    }
  }

  Future<void> _startCamera(CameraDescription description) async {
    setState(() => _isInitializing = true);
    final old = _controller;
    if (old != null) {
      if (old.value.isStreamingImages) {
        await old.stopImageStream();
      }
      await old.dispose();
    }

    final controller = CameraController(
      description,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: Platform.isAndroid
          ? ImageFormatGroup.nv21
          : ImageFormatGroup.bgra8888,
    );

    _controller = controller;
    try {
      await controller.initialize();
      if (!mounted) return;
      await _startImageStream();
      setState(() {
        _isInitializing = false;
        _cameraError = null;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _cameraError = 'Inisialisasi kamera gagal: $e';
          _isInitializing = false;
        });
      }
    }
  }

  Future<void> _startImageStream() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (controller.value.isStreamingImages) return;

    await controller.startImageStream((CameraImage image) async {
      final session = ref.read(boothSessionProvider);
      if (!session.arEnabled || _isDetecting || _isCapturingSession) return;
      _isDetecting = true;

      try {
        final inputImage = CameraImageConverter.convert(
          image: image,
          camera: controller.description,
        );
        if (inputImage != null) {
          final faces = await _faceDetector.processImage(inputImage);
          if (mounted) {
            final isRotated =
                controller.description.sensorOrientation == 90 ||
                    controller.description.sensorOrientation == 270;
            setState(() {
              _faces = faces;
              _imageSize = Size(
                isRotated ? image.height.toDouble() : image.width.toDouble(),
                isRotated ? image.width.toDouble() : image.height.toDouble(),
              );
            });
          }
        }
      } catch (_) {
        // Abaikan frame yang gagal diproses agar stream tetap mulus
      } finally {
        _isDetecting = false;
      }
    });
  }

  Future<void> _flipCamera() async {
    if (_cameras.length < 2 || _isCapturingSession) return;
    _cameraIndex = (_cameraIndex + 1) % _cameras.length;
    await _startCamera(_cameras[_cameraIndex]);
  }

  Future<void> _runMultiShotSession() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (_isCapturingSession) return;

    final session = ref.read(boothSessionProvider);
    final notifier = ref.read(boothSessionProvider.notifier);

    final targetSlots = widget.retakeSlotIndex != null
        ? <int>[widget.retakeSlotIndex!]
        : List<int>.generate(session.layout.slotCount, (i) => i);

    setState(() => _isCapturingSession = true);

    for (final slotIdx in targetSlots) {
      if (!mounted) return;
      setState(() => _currentSlotDisplay = slotIdx + 1);

      // Hitung mundur besar: 3... 2... 1... SMILE!
      for (final label in ['3', '2', '1']) {
        if (!mounted) return;
        setState(() => _countdownLabel = label);
        await Future<void>.delayed(const Duration(milliseconds: 850));
      }

      if (!mounted) return;
      setState(() => _countdownLabel = 'SMILE!');
      await Future<void>.delayed(const Duration(milliseconds: 350));

      // Hentikan image stream sejenak sebelum takePicture agar stabil di semua perangkat
      if (controller.value.isStreamingImages) {
        await controller.stopImageStream();
      }

      // Efek Screen Flash putih penuh
      if (mounted) {
        setState(() => _flashOpacity = 0.96);
      }

      final burstPaths = <String>[];
      final mainFile = await controller.takePicture();
      burstPaths.add(mainFile.path);

      if (session.boomerangMode) {
        for (int b = 0; b < 3; b++) {
          await Future<void>.delayed(const Duration(milliseconds: 140));
          if (!mounted) break;
          final burstFile = await controller.takePicture();
          burstPaths.add(burstFile.path);
        }
      }

      if (mounted) {
        setState(() => _flashOpacity = 0.0);
      }

      notifier.setSlotPhoto(
        slotIdx,
        CapturedSlot(
          slotIndex: slotIdx,
          imagePath: mainFile.path,
          burstPaths: burstPaths,
          capturedAt: DateTime.now(),
        ),
      );

      await Future<void>.delayed(const Duration(milliseconds: 550));
      if (slotIdx != targetSlots.last && mounted) {
        await _startImageStream();
      }
    }

    if (!mounted) return;
    setState(() {
      _isCapturingSession = false;
      _countdownLabel = '';
    });

    if (widget.retakeSlotIndex != null) {
      Navigator.of(context).pop(true);
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const StripEditorScreen()),
      );
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _faceDetector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(boothSessionProvider);
    final isFront = _controller?.description.lensDirection ==
        CameraLensDirection.front;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_cameraError != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Y2KChromeBox(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.videocam_off_rounded,
                        color: Y2KColors.neonPink,
                        size: 46,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _cameraError!,
                        textAlign: TextAlign.center,
                        style: Y2KTheme.retroMono(size: 13),
                      ),
                      const SizedBox(height: 14),
                      Y2KPixelButton(
                        label: 'COBA LAGI',
                        onPressed: _initCameras,
                      ),
                    ],
                  ),
                ),
              ),
            )
          else if (_isInitializing ||
              _controller == null ||
              !_controller!.value.isInitialized)
            const Center(
              child: CircularProgressIndicator(color: Y2KColors.cyberCyan),
            )
          else
            ColorFiltered(
              colorFilter: session.filterPreset.colorFilter,
              child: SizedBox.expand(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _controller!.value.previewSize?.height ?? 720,
                    height: _controller!.value.previewSize?.width ?? 1280,
                    child: CameraPreview(_controller!),
                  ),
                ),
              ),
            ),

          if (session.filmGrainEnabled) const FilmGrainOverlay(intensity: 0.12),

          if (session.arEnabled)
            ArFaceOverlay(
              faces: _faces,
              imageSize: _imageSize,
              propType: session.arProp,
              isFrontCamera: isFront,
            ),

          const CrtScanlineOverlay(opacity: 0.08),

          DigicamHudOverlay(
            filterLabel: session.filterPreset.label,
            arActive: session.arEnabled,
            boomerangActive: session.boomerangMode,
          ),

          // Tombol back di pojok kiri atas saat setup
          if (!_isCapturingSession)
            Positioned(
              top: 42,
              left: 12,
              child: SafeArea(
                top: false,
                child: IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black54,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
              ),
            ),

          // Step 2: Camera Setup Overlay sebelum mulai sesi
          if (!_isCapturingSession && _cameraError == null && !_isInitializing)
            CameraSetupOverlay(
              onStartSession: _runMultiShotSession,
              onFlipCamera: _flipCamera,
              isSingleRetake: widget.retakeSlotIndex != null,
            ),

          // Step 3: Hitung Mundur Besar (3... 2... 1... SMILE!)
          if (_isCapturingSession)
            IgnorePointer(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Y2KColors.cyberCyan, width: 1.5),
                    ),
                    child: Text(
                      'POSE $_currentSlotDisplay / ${session.layout.slotCount}',
                      style: Y2KTheme.pixelTitle(
                        size: 11,
                        color: Y2KColors.cyberCyan,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    transitionBuilder: (child, anim) => ScaleTransition(
                      scale: anim,
                      child: FadeTransition(opacity: anim, child: child),
                    ),
                    child: Text(
                      _countdownLabel,
                      key: ValueKey(_countdownLabel),
                      style: Y2KTheme.pixelTitle(
                        size: _countdownLabel == 'SMILE!' ? 34 : 74,
                        color: _countdownLabel == 'SMILE!'
                            ? Y2KColors.acidLime
                            : Y2KColors.neonPink,
                      ).copyWith(
                        shadows: const [
                          Shadow(
                            color: Colors.black,
                            blurRadius: 16,
                            offset: Offset(3, 3),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Efek Kilatan Layar Putih Penuh (Screen Flash)
          IgnorePointer(
            child: AnimatedOpacity(
              opacity: _flashOpacity,
              duration: const Duration(milliseconds: 120),
              child: const ColoredBox(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
