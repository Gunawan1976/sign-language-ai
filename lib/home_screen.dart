import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:learn_ai/camera_ai.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sign Language Translator")),
      body: Center(
        child: ElevatedButton(
          onPressed: () => _handleCameraPermission(context),
          child: const Text("Start Camera", style: TextStyle(fontSize: 18)),
        ),
      ),
    );
  }

  Future<void> _handleCameraPermission(BuildContext context) async {
    var status = await Permission.camera.status;

    if (status.isDenied) {
      status = await Permission.camera.request();
    }

    if (!context.mounted) return;

    if (status.isGranted) {
      // Mengambil daftar kamera yang aktif di HP
      final cameras = await availableCameras();
      if (!context.mounted) return;

      // Melempar data kamera ke layar berikutnya
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CameraScreen(cameras: cameras)),
      );
    } else if (status.isPermanentlyDenied) {
      openAppSettings();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Izin kamera dibutuhkan untuk lanjut.")),
      );
    }
  }
}