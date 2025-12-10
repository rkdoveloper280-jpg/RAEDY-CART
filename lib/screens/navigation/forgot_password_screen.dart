import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  _ForgotPasswordScreenState createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController emailController = TextEditingController();

  // 🔥 Backend Logic (same)
  Future<void> resetPassword() async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      Fluttertoast.showToast(
        msg: 'Please enter your email',
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        Fluttertoast.showToast(
          msg: 'User not found',
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
        return;
      }

      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);

      Fluttertoast.showToast(
        msg: 'Reset link sent! Check your inbox or spam.',
        backgroundColor: Colors.green,
        textColor: Colors.white,
      );

      Navigator.pop(context);
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Error: ${e.toString()}',
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  // ============================ UI Widgets ============================

  Widget buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType inputType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: inputType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF263238)),
        filled: true,
        fillColor: const Color(0xFFF5F5F5),
        labelStyle: const TextStyle(color: Color(0xFF607D8B)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFCFD8DC)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2196F3), width: 1.5),
        ),
      ),
    );
  }

  Widget buildMainButton({
    required String text,
    required VoidCallback onPressed,
    IconData? icon,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white),
        label: Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor:  Colors.cyan,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 3,
        ),
      ),
    );
  }

  // ============================ MAIN UI ============================

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // Responsive sizing
    double logoSize = size.width * 0.22;
    logoSize = logoSize.clamp(110, 200);

    double titleFont = size.width * 0.045;
    titleFont = titleFont.clamp(22, 36);

    double subFont = size.width * 0.022;
    subFont = subFont.clamp(14, 20);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // 🔙 Back button
                    Align(
                      alignment: Alignment.topLeft,
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back,
                            color: Color(0xFF263238)),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),

                    SizedBox(height: size.height * 0.02),

                    // 🔷 Logo
                    Image.asset(
                      'assets/logo.png',
                      width: logoSize,
                      height: logoSize,
                    ),

                    SizedBox(height: size.height * 0.03),

                    // Title
                    Text(
                      "Forgot Password?",
                      style: TextStyle(
                        color: Colors.cyan,
                        fontSize: titleFont,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Subtitle
                    Text(
                      "Enter your registered email to receive a password reset link.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: const Color(0xFF607D8B),
                        fontSize: subFont,
                      ),
                    ),

                    SizedBox(height: size.height * 0.05),

                    // Email Field
                    buildInputField(
                      controller: emailController,
                      label: "Email Address",
                      icon: Icons.email_outlined,
                      inputType: TextInputType.emailAddress,
                    ),

                    SizedBox(height: size.height * 0.04),

                    // Button
                    buildMainButton(
                      text: "Send Reset Email",
                      icon: Icons.send_rounded,
                      onPressed: resetPassword,
                    ),

                    SizedBox(height: size.height * 0.06),

                    // Tagline
                    const Text(
                      "Your one-stop shopping destination – Fast, easy, and secure checkout!",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF90A4AE),
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
