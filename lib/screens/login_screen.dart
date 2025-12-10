import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'home.dart';
import 'navigation/forgot_password_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final emailOrPhoneController = TextEditingController();
  final passwordController = TextEditingController();

  bool isPasswordVisible = false;
  bool rememberMe = false;
  String? errorMessage;
  bool isPasswordError = false;
  bool isLoading = false;

  @override
  void dispose() {
    emailOrPhoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // 🔐 Login Function
  Future<void> loginUser() async {
    final identifier = emailOrPhoneController.text.trim();
    final password = passwordController.text.trim();

    setState(() {
      errorMessage = null;
      isPasswordError = false;
    });

    if (identifier.isEmpty || password.isEmpty) {
      setState(() {
        errorMessage = 'Please enter identifier and password.';
      });
      return;
    }

    setState(() => isLoading = true);

    try {
      String loginEmail = '';

      final phoneOnly = RegExp(r'^\d{10}$');
      final emailRegex = RegExp(
          r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@"
          r"[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?"
          r"(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$");

      if (phoneOnly.hasMatch(identifier)) {
        final formattedPhone = '+91$identifier';
        final querySnapshot = await FirebaseFirestore.instance
            .collection('users')
            .where('phone', isEqualTo: formattedPhone)
            .limit(1)
            .get();

        if (querySnapshot.docs.isEmpty) {
          setState(() {
            errorMessage =
            'No account found for this phone number. Please sign up.';
            isLoading = false;
          });
          return;
        }

        final userDoc = querySnapshot.docs.first;
        final storedEmail = userDoc['email'];

        loginEmail = storedEmail;
      } else if (emailRegex.hasMatch(identifier)) {
        loginEmail = identifier;
      } else {
        setState(() {
          errorMessage = 'Enter a valid email or phone number.';
          isLoading = false;
        });
        return;
      }

      await _auth.signInWithEmailAndPassword(
          email: loginEmail, password: password);

      Fluttertoast.showToast(
          msg: 'Login successful!',
          backgroundColor: Colors.green,
          textColor: Colors.white);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    } on FirebaseAuthException catch (e) {
      setState(() {
        if (e.code == 'wrong-password') {
          errorMessage = 'Incorrect password.';
          isPasswordError = true;
        } else if (e.code == 'user-not-found') {
          errorMessage = 'No account found.';
        } else {
          errorMessage = e.message;
        }
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  // 🌐 Google Login
  Future<void> signInWithGoogle() async {
    try {
      await _googleSignIn.signOut();

      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        Fluttertoast.showToast(msg: 'Google sign-in cancelled');
        return;
      }

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final cred = await _auth.signInWithCredential(credential);
      final user = cred.user;

      final querySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: user?.email)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        await user?.delete();
        await _auth.signOut();

        Fluttertoast.showToast(
            msg: 'Account not found. Please sign up.',
            backgroundColor: Colors.red,
            textColor: Colors.white);

        return;
      }

      Fluttertoast.showToast(
          msg: 'Google Login Successful',
          backgroundColor: Colors.green,
          textColor: Colors.white);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    } catch (e) {
      Fluttertoast.showToast(
          msg: "Google Sign-In Error: $e",
          backgroundColor: Colors.red,
          textColor: Colors.white);
    }
  }

  // 🔧 Reusable Input field
  Widget inputField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword && !isPasswordVisible,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.grey.shade100,
        prefixIcon: Icon(icon),
        suffixIcon: isPassword
            ? IconButton(
          icon: Icon(
              isPasswordVisible
                  ? Icons.visibility
                  : Icons.visibility_off,
              color: Colors.black54),
          onPressed: () =>
              setState(() => isPasswordVisible = !isPasswordVisible),
        )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // Responsiveness
    double logoSize = size.width * 0.22;
    logoSize = logoSize.clamp(100, 200);

    double titleFont = size.width * 0.04;
    titleFont = titleFont.clamp(22, 38);

    double subTitleFont = size.width * 0.02;
    subTitleFont = subTitleFont.clamp(13, 18);

    double maxContentWidth = size.width > 600 ? 500 : size.width * 0.9;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: maxContentWidth,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // LOGO
                Image.asset(
                  "assets/logo.png",
                  height: logoSize,
                ),

                const SizedBox(height: 20),

                Text(
                  "READY KART",
                  style: TextStyle(
                      fontSize: titleFont,
                      fontWeight: FontWeight.bold,
                      color: Colors.cyan,
                      letterSpacing: 1.5),
                ),

                const SizedBox(height: 10),

                Text(
                  "Welcome back! Please log in to continue shopping.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: subTitleFont,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 30),

                inputField(
                    label: "Email or Mobile Number",
                    icon: Icons.person,
                    controller: emailOrPhoneController),

                const SizedBox(height: 20),

                inputField(
                    label: "Password",
                    icon: Icons.lock,
                    controller: passwordController,
                    isPassword: true),

                const SizedBox(height: 10),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Checkbox(
                            value: rememberMe,
                            onChanged: (v) =>
                                setState(() => rememberMe = v ?? false)),

                      ],
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => ForgotPasswordScreen()),
                        );
                      },
                      child: const Text("Forgot Password?",
                          style: TextStyle(color: Colors.cyan)),
                    )
                  ],
                ),

                const SizedBox(height: 20),

                // LOGIN BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : loginUser,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.cyan,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12))),
                    child: isLoading
                        ? const CircularProgressIndicator(
                        color: Colors.white)
                        : const Text("Login",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),

                if (errorMessage != null) ...[
                  const SizedBox(height: 10),
                  Text(errorMessage!,
                      textAlign: TextAlign.center,
                      style:
                      const TextStyle(color: Colors.red, fontSize: 14)),
                ],

                const SizedBox(height: 30),

                Row(
                  children: [
                    Expanded(child: Divider(color: Colors.grey.shade400)),
                    const Text("  or  "),
                    Expanded(child: Divider(color: Colors.grey.shade400)),
                  ],
                ),

                const SizedBox(height: 25),

                // GOOGLE BUTTON
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: signInWithGoogle,
                    icon: Image.asset("assets/google.png", height: 24),
                    label: const Text(
                      "Continue with Google",
                      style: TextStyle(fontSize: 16, color: Colors.black87),
                    ),
                    style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12))),
                  ),
                ),

                const SizedBox(height: 35),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Don't have an account?"),
                    TextButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const RegisterScreen()));
                        },
                        child: const Text("Sign Up",
                            style: TextStyle(
                                color: Colors.cyan,
                                fontWeight: FontWeight.bold)))
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
