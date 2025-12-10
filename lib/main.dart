import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Your files
import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'screens/home.dart'; // Make sure this file contains HomePage class
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const ReadyKartApp());
}

class ReadyKartApp extends StatelessWidget {
  const ReadyKartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'READY KART',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: const Color(0xFF1877F2),
        scaffoldBackgroundColor: const Color(0xFFFFFFFF),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1877F2),
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Color(0xFF1C1E21)),
          bodyMedium: TextStyle(color: Color(0xFF1C1E21)),
        ),
        drawerTheme: const DrawerThemeData(
          backgroundColor: Color(0xFFFFFFFF),
        ),
        fontFamily: 'Roboto',
      ),

      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF1877F2),
        scaffoldBackgroundColor: const Color(0xFF1C1E21),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1C1E21),
          iconTheme: IconThemeData(color: Color(0xFF1877F2)),
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white),
          bodyMedium: TextStyle(color: Colors.white),
        ),
        drawerTheme: const DrawerThemeData(
          backgroundColor: Color(0xFF1C1E21),
        ),
        fontFamily: 'Roboto',
      ),

      themeMode: ThemeMode.system,
      home: const AppWithSplashAndAuth(),
    );
  }
}

class AppWithSplashAndAuth extends StatefulWidget {
  const AppWithSplashAndAuth({super.key});

  @override
  State<AppWithSplashAndAuth> createState() => _AppWithSplashAndAuthState();
}

class _AppWithSplashAndAuthState extends State<AppWithSplashAndAuth> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _startSplashTimer();
  }

  void _startSplashTimer() {
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _showSplash = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return const SplashScreen();
    }

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }

        if (snapshot.hasData) {
          return const HomePage(); // Make sure HomePage exists
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}
