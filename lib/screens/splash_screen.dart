import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _logoScaleAnimation;

  @override
  void initState() {
    super.initState();

    // 1. Setup Animasi (Total durasi 2.5 detik)
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000), // Sedikit dipercepat biar snappy
      vsync: this,
    );

    // Animasi Logo: Muncul memantul (Elastic)
    _logoScaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.7, curve: Curves.elasticOut),
    );

    _controller.forward(); // Jalankan animasi

    // 2. Cek Sesi Login
    _checkSession();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _checkSession() async {
    // Delay agar animasi selesai diputar sebelum pindah layar
    await Future.delayed(const Duration(seconds: 3));

    final prefs = await SharedPreferences.getInstance();
    final bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => isLoggedIn ? const HomeScreen() : const LoginScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          // Gradasi Hitam Arang ke Abu Gelap Premium (Cocok untuk Logo Putih)
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1A1A1A), // Hitam Arang
              Color(0xFF2C2C2C), // Abu Gelap
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // --- LOGO ANIMATION ---
            ScaleTransition(
              scale: _logoScaleAnimation,
              child: SizedBox(
                width: 180, // Ukuran diperbesar sedikit karena tanpa lingkaran
                height: 180,
                child: Image.asset(
                  'assets/logo_sepatu.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
            
            const SizedBox(height: 50),

            // --- LOADING INDICATOR ---
            // Loading saja, tanpa teks apapun
            const SizedBox(
              width: 25,
              height: 25,
              child: CircularProgressIndicator(
                color: Colors.white, // Loading putih
                strokeWidth: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}