import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'views/vegetables_screen.dart';

void main() {
  runApp(const ProviderScope(child: MomoKingApp()));
}

class MomoKingApp extends StatelessWidget {
  const MomoKingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vegetables',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Poppins',
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2AB3B1),
        ),
      ),
      home: const VegetablesScreen(),
    );
  }
}
