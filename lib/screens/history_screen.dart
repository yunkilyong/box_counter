import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/inspection_result.dart';
import '../services/storage_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<InspectionResult>> _future;

  @override
  void initState() {
    super.initState();
    _future = StorageService.loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('검수 기록')),
      body: FutureBuilder<List<InspectionResult>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data!;
          if (items.isEmpty) {
            return const Center(child: Text('아직 검수 기록이 없습니다.'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = items[index];
              return ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.file(
                    File(item.imagePath),
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.broken_image, size: 40),
                  ),
                ),
                title: Text(
                  item.isGood
                      ? '양품 (${item.count}/${item.expectedCount})'
                      : '수량부족 (${item.count}/${item.expectedCount}, ${item.shortage}개 부족)',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: item.isGood ? Colors.green.shade700 : Colors.red.shade700,
                  ),
                ),
                subtitle: Text(
                  DateFormat('yyyy-MM-dd HH:mm').format(item.capturedAt),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
