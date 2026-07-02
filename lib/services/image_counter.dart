import 'dart:typed_data';
import 'package:image/image.dart' as img;

/// 자동 검출 결과.
/// [markerXRatios]는 각 제품(경계)의 x좌표를 이미지 폭에 대한 비율(0.0~1.0)로 표현.
/// 좌->우 순서로 정렬되어 있음.
class DetectionResult {
  final img.Image baseImage;
  final List<double> markerXRatios;

  DetectionResult(this.baseImage, this.markerXRatios);
}

/// 트레이에 세로로 꽂힌 제품(카드/보드)의 개수를 이미지 처리로 추정한다.
///
/// 원리:
/// 1) 이미지 중앙의 가로 밴드(트레이가 지나가는 영역)를 흑백으로 샘플링해서
///    x축에 따른 평균 밝기 프로파일을 만든다.
/// 2) 제품의 상단면(반사되는 금속/카드 모서리)은 밝고, 제품 사이 틈(그림자)은 어둡기
///    때문에 프로파일에 규칙적인 밝은 봉우리(peak)가 생긴다.
/// 3) 봉우리를 찾아 개수를 센다. (최소 간격을 두어 같은 제품을 중복 카운트하지 않음)
///
/// 촬영 각도/조명에 따라 완벽하지 않을 수 있으므로, 화면에서 사용자가
/// 직접 마커를 추가/삭제해 보정할 수 있도록 UI를 함께 제공한다.
class ImageCounter {
  static Future<DetectionResult> detect(Uint8List bytes,
      {int expectedCount = 12}) async {
    final original = img.decodeImage(bytes);
    if (original == null) {
      throw Exception('이미지를 불러올 수 없습니다.');
    }

    // 처리 속도를 위해 축소 (좌표는 이후 비율로 환산하므로 문제 없음)
    final resized =
        original.width > 1000 ? img.copyResize(original, width: 1000) : original;

    final gray = img.grayscale(img.Image.from(resized));
    final w = gray.width;
    final h = gray.height;

    // 트레이가 대략 위치할 가로 밴드 (사진 중앙 30%~70% 높이)
    final bandTop = (h * 0.30).round();
    final bandBottom = (h * 0.70).round();

    final profile = List<double>.filled(w, 0);
    for (int x = 0; x < w; x++) {
      double sum = 0;
      int count = 0;
      for (int y = bandTop; y < bandBottom; y++) {
        sum += img.getLuminance(gray.getPixel(x, y));
        count++;
      }
      profile[x] = count > 0 ? sum / count : 0;
    }

    final smoothed = _movingAverage(profile, (w * 0.01).round().clamp(3, 25));

    final expectedSpacing = w / expectedCount;
    final minSpacing = (expectedSpacing * 0.5).round().clamp(5, w);

    final peakIndices = _findPeaks(smoothed, minSpacing);
    final ratios = peakIndices.map((p) => p / w).toList()..sort();

    return DetectionResult(resized, ratios);
  }

  static List<double> _movingAverage(List<double> data, int window) {
    final result = List<double>.filled(data.length, 0);
    final half = window ~/ 2;
    for (int i = 0; i < data.length; i++) {
      double sum = 0;
      int count = 0;
      for (int j = i - half; j <= i + half; j++) {
        if (j >= 0 && j < data.length) {
          sum += data[j];
          count++;
        }
      }
      result[i] = sum / count;
    }
    return result;
  }

  static List<int> _findPeaks(List<double> data, int minSpacing) {
    final mean = data.reduce((a, b) => a + b) / data.length;

    final candidates = <int>[];
    for (int i = 1; i < data.length - 1; i++) {
      if (data[i] > mean && data[i] >= data[i - 1] && data[i] >= data[i + 1]) {
        candidates.add(i);
      }
    }

    // 값이 높은 순으로 정렬 후, 이미 선택된 지점과 너무 가까우면 제외 (비최대 억제)
    candidates.sort((a, b) => data[b].compareTo(data[a]));
    final chosen = <int>[];
    for (final c in candidates) {
      final tooClose = chosen.any((k) => (k - c).abs() < minSpacing);
      if (!tooClose) chosen.add(c);
    }
    chosen.sort();
    return chosen;
  }
}
