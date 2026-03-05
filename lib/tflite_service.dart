import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class TFLiteService {
  Interpreter? _interpreter;
  List<String>? _labels;

  Future<void> initModel() async {
    try {
      _interpreter = await Interpreter.fromAsset('assets/model.tflite');
      final labelData = await rootBundle.loadString('assets/labels.txt');
      _labels = labelData.split('\n');
      print("AI Siap! Model dan Label berhasil dimuat.");
    } catch (e) {
      print("Gagal memuat model: $e");
    }
  }

  // Sekarang fungsi ini mengembalikan String hasil tebakan ke UI
  String runObjectDetection(List<dynamic> imageMatrix) {
    if (_interpreter == null || _labels == null) return "";

    // Wadah output standar AutoML
    var outputBoxes = List.filled(1 * 10 * 4, 0.0).reshape([1, 10, 4]);
    var outputClasses = List.filled(1 * 10, 0.0).reshape([1, 10]);
    var outputScores = List.filled(1 * 10, 0.0).reshape([1, 10]);
    var numDetections = List.filled(1, 0.0).reshape([1]);

    Map<int, Object> outputs = {
      0: outputBoxes,
      1: outputClasses,
      2: outputScores,
      3: numDetections,
    };

    try {
      _interpreter!.runForMultipleInputs([imageMatrix], outputs);

      double maxScore = outputScores[0][0];
      int bestClassIndex = outputClasses[0][0].toInt();

      // Jika AI yakin di atas 50%, kembalikan hurufnya
      if (maxScore > 0.50) {
        String tebakan = _labels![bestClassIndex];
        String yakin = (maxScore * 100).toStringAsFixed(1);
        print("Log: $tebakan ($yakin%)");
        return "$tebakan ($yakin%)";
      }
    } catch (e) {
      print("Error saat inference: $e");
    }
    return ""; // Kosongkan jika tidak ada yang yakin
  }
}