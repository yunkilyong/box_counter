import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';

import '../models/inspection_result.dart';

class StorageService {
  static const _historyFileName = 'history.json';

  /// 앱 내부 저장소에 결과 이미지를 저장하고, 히스토리 목록에 기록한다.
  /// 또한 휴대폰 갤러리에도 저장한다 (검사 결과를 바로 공유/확인할 수 있도록).
  static Future<InspectionResult> saveResult({
    required Uint8List renderedJpgBytes,
    required int count,
    required int expectedCount,
  }) async {
    final dir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory('${dir.path}/inspections');
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }

    final now = DateTime.now();
    final id = now.millisecondsSinceEpoch.toString();
    final fileName = 'inspection_$id.jpg';
    final filePath = '${imagesDir.path}/$fileName';

    final file = File(filePath);
    await file.writeAsBytes(renderedJpgBytes);

    // 갤러리에도 저장 (사용자가 바로 확인/전송할 수 있도록)
    try {
      await Gal.putImageBytes(renderedJpgBytes, name: fileName);
    } catch (_) {
      // 갤러리 저장 권한이 없거나 실패해도 앱 내부 기록은 유지한다.
    }

    final result = InspectionResult(
      id: id,
      capturedAt: now,
      count: count,
      expectedCount: expectedCount,
      imagePath: filePath,
    );

    await _appendHistory(result);
    return result;
  }

  static Future<File> _historyFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_historyFileName');
  }

  static Future<void> _appendHistory(InspectionResult result) async {
    final list = await loadHistory();
    list.insert(0, result); // 최신순
    final file = await _historyFile();
    final jsonList = list.map((e) => e.toJson()).toList();
    await file.writeAsString(jsonEncode(jsonList));
  }

  static Future<List<InspectionResult>> loadHistory() async {
    final file = await _historyFile();
    if (!await file.exists()) return [];
    try {
      final content = await file.readAsString();
      final List<dynamic> jsonList = jsonDecode(content) as List<dynamic>;
      return jsonList
          .map((e) => InspectionResult.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }
}
