import 'dart:typed_data';
import 'package:image/image.dart' as img;

class ResultRenderer {
  /// [baseImage] 위에 각 마커 위치마다 번호 배지를 그리고,
  /// 상단에 양품/수량부족 배너를 추가한 JPG 바이트를 반환한다.
  static Uint8List render({
    required img.Image baseImage,
    required List<double> markerXRatios,
    required int expectedCount,
  }) {
    final out = img.Image.from(baseImage);
    final w = out.width;
    final h = out.height;

    // 번호 라벨이 서로 겹치지 않도록 위/아래 두 줄로 번갈아 배치
    final lowerY = (h * 0.62).round();
    final upperY = (h * 0.50).round();

    for (int i = 0; i < markerXRatios.length; i++) {
      final x = (markerXRatios[i] * w).round().clamp(20, w - 20);
      final y = (i % 2 == 0) ? lowerY : upperY;
      _drawBadge(out, x, y, '${i + 1}');
    }

    final count = markerXRatios.length;
    final isGood = count == expectedCount;
    final label = isGood
        ? '양품 (${expectedCount}개)'
        : '수량부족 (${count}개 / ${expectedCount}개, ${expectedCount - count}개 부족)';
    _drawBanner(out, label, isGood);

    return Uint8List.fromList(img.encodeJpg(out, quality: 92));
  }

  static void _drawBadge(img.Image image, int cx, int cy, String text) {
    final red = img.ColorRgb8(220, 20, 20);
    final white = img.ColorRgb8(255, 255, 255);

    img.fillCircle(image, x: cx, y: cy, radius: 24, color: red);
    img.drawCircle(image, x: cx, y: cy, radius: 24, color: white);

    final textWidth = text.length * 12;
    img.drawString(
      image,
      text,
      font: img.arial24,
      x: cx - (textWidth ~/ 2),
      y: cy - 12,
      color: white,
    );
  }

  static void _drawBanner(img.Image image, String text, bool isGood) {
    final bg = isGood ? img.ColorRgb8(20, 140, 60) : img.ColorRgb8(200, 30, 30);
    img.fillRect(image, x1: 0, y1: 0, x2: image.width, y2: 56, color: bg);
    img.drawString(
      image,
      text,
      font: img.arial24,
      x: 16,
      y: 16,
      color: img.ColorRgb8(255, 255, 255),
    );
  }
}
