import 'package:camera/camera.dart';
import 'package:image/image.dart' as img;

class ImageUtils {
  static List<List<List<List<int>>>> konversiKameraKeMatrix(CameraImage image) {
    img.Image imgImage = _konversiYUV420(image);
    // Resize ke 320x320 menyesuaikan bentuk input tflite pada umumnya
    img.Image resizedImage = img.copyResize(imgImage, width: 320, height: 320);
    return _imageKeMatrix(resizedImage);
  }

  static img.Image _konversiYUV420(CameraImage image) {
    final int width = image.width;
    final int height = image.height;
    final img.Image imgImage = img.Image(width: width, height: height);

    final int uvRowStride = image.planes[1].bytesPerRow;
    final int uvPixelStride = image.planes[1].bytesPerPixel!;

    for (int y = 0; y < height; y++) {
      int pY = y * image.planes[0].bytesPerRow;
      int pUV = (y >> 1) * uvRowStride;

      for (int x = 0; x < width; x++) {
        final int uvOffset = pUV + (x >> 1) * uvPixelStride;

        final int yp = image.planes[0].bytes[pY];
        final int up = image.planes[1].bytes[uvOffset];
        final int vp = image.planes[2].bytes[uvOffset];

        int r = (yp + vp * 1436 / 1024 - 179).round().clamp(0, 255);
        int g = (yp - up * 46549 / 131072 + 44 - vp * 93604 / 131072 + 91).round().clamp(0, 255);
        int b = (yp + up * 1814 / 1024 - 227).round().clamp(0, 255);

        imgImage.setPixelRgb(x, y, r, g, b);
        pY++;
      }
    }
    return imgImage;
  }

  static List<List<List<List<int>>>> _imageKeMatrix(img.Image image) {
    return List.generate(
      1,
          (_) => List.generate(
        image.height,
            (y) => List.generate(
          image.width,
              (x) {
            final pixel = image.getPixel(x, y);
            return [pixel.r.toInt(), pixel.g.toInt(), pixel.b.toInt()];
          },
        ),
      ),
    );
  }
}