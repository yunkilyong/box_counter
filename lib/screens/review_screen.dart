import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

import '../services/image_counter.dart';
import '../services/result_renderer.dart';
import '../services/storage_service.dart';
import '../widgets/marker_overlay.dart';
import '../widgets/result_badge.dart';

class ReviewScreen extends StatefulWidget {
  final Uint8List photoBytes;
  final int expectedCount;

  const ReviewScreen({
    super.key,
    required this.photoBytes,
    this.expectedCount = 12,
  });

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  bool _analyzing = true;
  bool _saving = false;
  String? _error;

  img.Image? _baseImage;
  List<MarkerPoint> _markers = [];

  @override
  void initState() {
    super.initState();
    _runDetection();
  }

  Future<void> _runDetection() async {
    setState(() {
      _analyzing = true;
      _error = null;
    });
    try {
      final result = await ImageCounter.detect(
        widget.photoBytes,
        expectedCount: widget.expectedCount,
      );

      final markers = <MarkerPoint>[];
      for (int i = 0; i < result.markerXRatios.length; i++) {
        // 라벨이 겹치지 않도록 위/아래로 번갈아 배치
        final y = (i % 2 == 0) ? 0.62 : 0.50;
        markers.add(MarkerPoint(result.markerXRatios[i], y));
      }

      setState(() {
        _baseImage = result.baseImage;
        _markers = markers;
        _analyzing = false;
      });
    } catch (e) {
      setState(() {
        _error = '분석 중 오류가 발생했습니다: $e';
        _analyzing = false;
      });
    }
  }

  void _addMarker(Offset ratio) {
    setState(() {
      _markers.add(MarkerPoint(ratio.dx, ratio.dy));
      _markers.sort((a, b) => a.xRatio.compareTo(b.xRatio));
    });
  }

  void _removeMarker(int index) {
    setState(() {
      _markers.removeAt(index);
    });
  }

  Future<void> _save() async {
    if (_baseImage == null) return;
    setState(() => _saving = true);
    try {
      final bytes = ResultRenderer.render(
        baseImage: _baseImage!,
        markerXRatios: _markers.map((m) => m.xRatio).toList(),
        expectedCount: widget.expectedCount,
      );

      final result = await StorageService.saveResult(
        renderedJpgBytes: bytes,
        count: _markers.length,
        expectedCount: widget.expectedCount,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.isGood
                ? '저장 완료: 양품 (${result.count}개)'
                : '저장 완료: 수량부족 (${result.count}개, ${result.shortage}개 부족)',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('저장 실패: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('검수 결과 확인 / 보정')),
      body: _analyzing
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : Column(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: AspectRatio(
                          aspectRatio: _baseImage!.width / _baseImage!.height,
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.memory(widget.photoBytes, fit: BoxFit.fill),
                                MarkerOverlay(
                                  markers: _markers,
                                  onAddMarker: _addMarker,
                                  onRemoveMarker: _removeMarker,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        '빈 공간을 탭하면 번호가 추가되고, 번호를 탭하면 삭제됩니다.\n'
                        '자동 인식이 틀렸다면 직접 보정한 뒤 저장하세요.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54, fontSize: 13),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ResultBadge(
                      count: _markers.length,
                      expectedCount: widget.expectedCount,
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _analyzing ? null : _runDetection,
                              icon: const Icon(Icons.refresh),
                              label: const Text('다시 인식'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _saving ? null : _save,
                              icon: _saving
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Icon(Icons.save),
                              label: Text(_saving ? '저장 중...' : '저장'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}
