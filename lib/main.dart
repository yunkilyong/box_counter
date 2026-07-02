import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const BoxCounterApp());
}

class BoxCounterApp extends StatelessWidget {
  const BoxCounterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '박스 수량 검수',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
