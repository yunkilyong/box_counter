import 'package:flutter/material.dart';

/// 이미지 위에 표시되는 하나의 마커 (비율 좌표 0.0~1.0 기준)
class MarkerPoint {
  double xRatio;
  double yRatio;
  MarkerPoint(this.xRatio, this.yRatio);
}

/// 사진 위에 번호 마커들을 그리고, 탭으로 추가/삭제할 수 있게 하는 위젯.
/// - 빈 곳을 탭하면 마커 추가
/// - 기존 마커를 탭하면 삭제
class MarkerOverlay extends StatelessWidget {
  final List<MarkerPoint> markers;
  final ValueChanged<Offset> onAddMarker; // ratio 좌표 전달
  final ValueChanged<int> onRemoveMarker; // index 전달

  const MarkerOverlay({
    super.key,
    required this.markers,
    required this.onAddMarker,
    required this.onRemoveMarker,
  });

  static const double _hitRadius = 26;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) {
            final local = details.localPosition;

            // 기존 마커 근처를 탭했는지 확인
            for (int i = 0; i < markers.length; i++) {
              final mx = markers[i].xRatio * w;
              final my = markers[i].yRatio * h;
              final dist = (Offset(mx, my) - local).distance;
              if (dist <= _hitRadius) {
                onRemoveMarker(i);
                return;
              }
            }

            // 새 마커 추가
            final ratio = Offset(
              (local.dx / w).clamp(0.0, 1.0),
              (local.dy / h).clamp(0.0, 1.0),
            );
            onAddMarker(ratio);
          },
          child: Stack(
            children: [
              for (int i = 0; i < markers.length; i++)
                Positioned(
                  left: markers[i].xRatio * w - 18,
                  top: markers[i].yRatio * h - 18,
                  child: _Badge(number: i + 1),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Badge extends StatelessWidget {
  final int number;
  const _Badge({required this.number});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFDC1414),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black45, blurRadius: 3, offset: Offset(0, 1)),
        ],
      ),
      child: Text(
        '$number',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
      ),
    );
  }
}
