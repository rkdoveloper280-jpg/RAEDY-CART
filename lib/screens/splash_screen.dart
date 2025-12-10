import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'home.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkUser();
  }

  Future<void> _checkUser() async {
    // ⏳ Splash duration (2 minutes as per your requirement)
    await Future.delayed(const Duration(minutes: 2));

    if (!mounted) return;

    User? user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // 🔥 Responsive sizes
    double logoSize = size.width * 0.25; // 25% of width
    if (logoSize < 120) logoSize = 120; // Minimum size
    if (logoSize > 250) logoSize = 250; // Maximum size

    double titleFont = size.width * 0.04;
    titleFont = titleFont.clamp(22, 40);

    double taglineFont = size.width * 0.018;
    taglineFont = taglineFont.clamp(12, 20);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 600, // avoid too wide UI on desktop
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 🛒 Logo
                Image.asset(
                  'assets/logo.png',
                  width: logoSize,
                  height: logoSize,
                  fit: BoxFit.contain,
                ),

                SizedBox(height: size.height * 0.03),

                // 🔵 App Name
                Text(
                  "READY KART",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.cyan,
                    fontSize: titleFont,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),

                SizedBox(height: size.height * 0.02),

                // 🛍️ Tagline
                Text(
                  "Shop smart, shop fast — you're always Ready with ReadyKart!",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color(0xFF607D8B),
                    fontSize: taglineFont,
                    fontStyle: FontStyle.italic,
                  ),
                ),

                SizedBox(height: size.height * 0.05),

                // ⏳ Loading Indicator
                const SizedBox(
                  width: 55,
                  height: 55,
                  child: CircularProgressIndicator(
                    strokeWidth: 4,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFF263238),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
