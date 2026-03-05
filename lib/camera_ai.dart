import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:learn_ai/tflite_service.dart';
import 'package:learn_ai/image_utils.dart'; // Jangan lupa import utils-nya

class CameraScreen extends StatefulWidget {
  final List<CameraDescription> cameras;
  const CameraScreen({Key? key, required this.cameras}) : super(key: key);

  @override
  _CameraScreenState createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  final TFLiteService _tfLiteService = TFLiteService();

  bool _isProcessing = false;
  String _hasilTebakan = ""; // Variabel untuk menyimpan text di layar

  @override
  void initState() {
    super.initState();
    _inisialisasiSemua();
  }

  Future<void> _inisialisasiSemua() async {
    await _tfLiteService.initModel();
    _initializeCamera();
  }

  void _initializeCamera() async {
    // Membuka kamera (index 0 biasanya kamera belakang, ganti 1 untuk depan)
    _controller = CameraController(widget.cameras[0], ResolutionPreset.medium);
    await _controller!.initialize();

    _controller!.startImageStream((CameraImage image) {
      if (!_isProcessing) {
        _isProcessing = true;

        try {
          // 1. Ubah format gambar
          var imageMatrix = ImageUtils.konversiKameraKeMatrix(image);

          // 2. Lempar ke TFLite
          String tebakan = _tfLiteService.runObjectDetection(imageMatrix);

          // 3. Update UI jika ada tebakan baru
          if (tebakan.isNotEmpty && tebakan != _hasilTebakan) {
            setState(() {
              _hasilTebakan = tebakan;
            });
            print("Log: $_hasilTebakan");
          } else if (tebakan.isEmpty && _hasilTebakan.isNotEmpty) {
            // Hilangkan tulisan kalau tangan sudah tidak ada
            setState(() {
              _hasilTebakan = "";
            });
          }
        } catch (e) {
          print("Error stream: $e");
        } finally {
          _isProcessing = false;
        }
      }
    });

    setState(() {});
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Sign Language Scanner")),
      body: Stack(
        children: [
          // Background: Layar Kamera
          Positioned.fill(child: CameraPreview(_controller!)),

          // Foreground: Text tebakan mengambang di bawah
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _hasilTebakan.isEmpty ? "Arahkan kamera ke tangan..." : _hasilTebakan,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}