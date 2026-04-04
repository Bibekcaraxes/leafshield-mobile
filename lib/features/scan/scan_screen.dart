import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:leafshield_tomato_ai/l10n/app_localizations.dart';

import 'tflite_service.dart';
import 'result_screen.dart';

enum ScanMode { camera, gallery }

class ScanScreen extends StatefulWidget {
  final ScanMode mode;

  const ScanScreen({super.key, required this.mode});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  CameraController? _controller;
  bool _initializing = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.mode == ScanMode.camera) {
      _initCamera();
    } else {
      _initializing = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _pickFromGallery();
      });
    }
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      _controller = CameraController(
        back,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _controller!.initialize();
    } catch (e) {
      _error = e.toString();
    } finally {
      setState(() => _initializing = false);
    }
  }

  Future<void> _predictAndGo(Uint8List bytes) async {
    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final pred = await TfliteService.predictFromImageBytes(bytes);

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            modelLabel: pred.modelLabel,
            confidence: pred.confidence,
            greenRatio: pred.greenRatio,
          ),
        ),
      );
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _busy = false);
    }
  }

  Future<void> _captureFromCamera() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    final file = await _controller!.takePicture();
    final bytes = await XFile(file.path).readAsBytes();
    await _predictAndGo(bytes);
  }

  Future<void> _pickFromGallery() async {
    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final picker = ImagePicker();
      final xfile = await picker.pickImage(source: ImageSource.gallery);
      if (xfile == null) {
        if (mounted) Navigator.of(context).pop();
        return;
      }
      final bytes = await xfile.readAsBytes();
      await _predictAndGo(bytes);
    } catch (e) {
      setState(() => _error = e.toString());
      setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!; // ✅ Added localization

    // ✅ Fixed: using localization instead of hardcoded English
    final title = widget.mode == ScanMode.camera
        ? l.scanCamera
        : l.scanGallery;

    if (_initializing) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (widget.mode == ScanMode.gallery) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(
          child: _busy
              ? const CircularProgressIndicator()
              : _error != null
                  ? Text(_error!, style: const TextStyle(color: Colors.red))
                  : Text(l.openingGallery), // ✅ localized
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Column(
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
          if (_controller != null && _controller!.value.isInitialized)
            Expanded(child: CameraPreview(_controller!))
          else
            const Expanded(
              child: Center(child: Text("Camera not available")),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _busy ? null : _captureFromCamera,
                icon: const Icon(Icons.camera_alt),
                label: Text(_busy ? l.processing : l.capture), // ✅ localized
              ),
            ),
          ),
        ],
      ),
    );
  }
}