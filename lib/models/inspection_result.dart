/// 한 박스에 대한 검사(카운트) 결과를 표현하는 모델
class InspectionResult {
  final String id;
  final DateTime capturedAt;
  final int count;
  final int expectedCount;
  final String imagePath; // 번호가 매겨진 결과 이미지 저장 경로 (앱 내부)

  InspectionResult({
    required this.id,
    required this.capturedAt,
    required this.count,
    required this.expectedCount,
    required this.imagePath,
  });

  bool get isGood => count == expectedCount;
  int get shortage => (expectedCount - count).clamp(0, expectedCount);

  Map<String, dynamic> toJson() => {
        'id': id,
        'capturedAt': capturedAt.toIso8601String(),
        'count': count,
        'expectedCount': expectedCount,
        'imagePath': imagePath,
      };

  factory InspectionResult.fromJson(Map<String, dynamic> json) {
    return InspectionResult(
      id: json['id'] as String,
      capturedAt: DateTime.parse(json['capturedAt'] as String),
      count: json['count'] as int,
      expectedCount: json['expectedCount'] as int,
      imagePath: json['imagePath'] as String,
    );
  }
}
