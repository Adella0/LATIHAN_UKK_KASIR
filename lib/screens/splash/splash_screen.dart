import 'package:flutter/material.dart';
import 'dart:async';

// Nama class HARUS SplashScreen agar cocok dengan main.dart
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Berpindah ke login setelah 3 detik
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B3E), // Biru tua LuxeBun
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo burger LuxeBun
            Image.asset(
              'asset/images/logo_lux.png',
              width: 180,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.fastfood, size: 100, color: Colors.orange),
            ),
            const SizedBox(height: 20),
            // Loading indicator kuning
            const CircularProgressIndicator(
              color: Color(0xFFFFC107),
              strokeWidth: 3,
            ),
          ],
        ),
      ),
    );
  }
}