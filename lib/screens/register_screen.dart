import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final nameController = TextEditingController();
  final surnameController = TextEditingController();
  final phoneController = TextEditingController();
  final referralController = TextEditingController();

  bool isVerificationSent = false;
  bool checkingVerification = false;
  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;
  String? errorMessage;

  final String selectedUserType = 'Customer';

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    nameController.dispose();
    surnameController.dispose();
    phoneController.dispose();
    referralController.dispose();
    super.dispose();
  }

  Future<void> registerUser() async {
    if (!_formKey.currentState!.validate()) return;

    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (password != confirmPassword) {
      setState(() {
        errorMessage = 'Passwords do not match';
      });
      return;
    }

    try {
      UserCredential userCredential =
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await userCredential.user?.sendEmailVerification();

      setState(() {
        isVerificationSent = true;
        errorMessage = null;
      });

      Fluttertoast.showToast(
        msg: 'Verification link sent. Check your inbox or spam.',
        backgroundColor: Colors.green,
        textColor: Colors.white,
      );
    } catch (e) {
      setState(() {
        errorMessage = 'Error: ${e.toString()}';
      });
    }
  }

  Future<void> verifyAndSaveUser() async {
    setState(() => checkingVerification = true);
    await _auth.currentUser?.reload();
    final user = _auth.currentUser;

    if (user != null && user.emailVerified) {
      try {
        String rawPhone = phoneController.text.trim();
        if (rawPhone.length != 10 || !RegExp(r'^\d{10}$').hasMatch(rawPhone)) {
          setState(() {
            errorMessage = 'Enter valid 10-digit phone number';
            checkingVerification = false;
          });
          return;
        }

        String formattedPhone = '+91$rawPhone';

        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'name': nameController.text.trim(),
          'surname': surnameController.text.trim(),
          'phone': formattedPhone,
          'email': emailController.text.trim(),
          'userType': selectedUserType,
          'timestamp': Timestamp.now(),
          if (referralController.text.trim().isNotEmpty)
            'referralCode': referralController.text.trim(),
        });

        Fluttertoast.showToast(
          msg: 'Registration Successful!',
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      } catch (e) {
        setState(() {
          errorMessage = 'Error saving data: ${e.toString()}';
        });
      }
    } else {
      setState(() {
        errorMessage = 'Email not verified yet.';
      });
    }

    setState(() => checkingVerification = false);
  }

  /// 🔹 Modern Input Field (white clean UI)
  Widget buildInputField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType inputType = TextInputType.text,
    bool obscureText = false,
    VoidCallback? toggleObscure,
  }) {
    return Column(
      children: [
        TextField(
          controller: controller,
          keyboardType: inputType,
          obscureText: obscureText,
          decoration: InputDecoration(
            labelText: label,
            labelStyle: const TextStyle(
              color: Color(0xFF455A64),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            prefixIcon: Icon(icon, color: Color(0xFF263238)),
            suffixIcon: toggleObscure != null
                ? IconButton(
              icon: Icon(
                obscureText ? Icons.visibility : Icons.visibility_off,
                color: Colors.grey,
              ),
              onPressed: toggleObscure,
            )
                : null,
            filled: true,
            fillColor: Colors.grey.shade100,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
              const BorderSide(color: Color(0xFFB0BEC5), width: 1.0),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
              const BorderSide(color: Color(0xFF263238), width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    double logoSize = size.width * 0.18;
    logoSize = logoSize.clamp(90, 170);

    double titleFont = size.width * 0.045;
    titleFont = titleFont.clamp(22, 36);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: size.width * 0.05,
                  vertical: 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    /// 🛒 Logo
                    Image.asset('assets/logo.png', height: logoSize),
                    const SizedBox(height: 20),

                    /// Title
                    Text(
                      'Create Account',
                      style: TextStyle(
                        fontSize: titleFont,
                        fontWeight: FontWeight.bold,
                        color: Colors.cyan,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),

                    const Text(
                      "Join ReadyKart and start shopping smarter!",
                      style: TextStyle(
                        color: Color(0xFF607D8B),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 30),

                    /// Form
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: buildInputField(
                                  label: "First Name",
                                  controller: nameController,
                                  icon: Icons.person,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: buildInputField(
                                  label: "Surname",
                                  controller: surnameController,
                                  icon: Icons.person_outline,
                                ),
                              ),
                            ],
                          ),

                          buildInputField(
                            label: "Phone Number",
                            controller: phoneController,
                            icon: Icons.phone,
                            inputType: TextInputType.phone,
                          ),

                          buildInputField(
                            label: "Email",
                            controller: emailController,
                            icon: Icons.email,
                            inputType: TextInputType.emailAddress,
                          ),

                          buildInputField(
                            label: "Password",
                            controller: passwordController,
                            icon: Icons.lock,
                            obscureText: !isPasswordVisible,
                            toggleObscure: () {
                              setState(() {
                                isPasswordVisible = !isPasswordVisible;
                              });
                            },
                          ),

                          buildInputField(
                            label: "Confirm Password",
                            controller: confirmPasswordController,
                            icon: Icons.lock_outline,
                            obscureText: !isConfirmPasswordVisible,
                            toggleObscure: () {
                              setState(() {
                                isConfirmPasswordVisible =
                                !isConfirmPasswordVisible;
                              });
                            },
                          ),



                          /// Error Message
                          if (errorMessage != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              errorMessage!,
                              style: const TextStyle(
                                color: Colors.redAccent,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],

                          const SizedBox(height: 20),

                          /// Verification Buttons
                          if (!isVerificationSent)
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: registerUser,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:  Colors.cyan,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  textStyle: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                child:
                                const Text("Submit & Send Verification"),
                              ),
                            )
                          else
                            TextButton(
                              onPressed: verifyAndSaveUser,
                              child: checkingVerification
                                  ? const CircularProgressIndicator(
                                color: Color(0xFF263238),
                              )
                                  : const Text(
                                'Click here after verifying email',
                                style: TextStyle(
                                  color: Colors.cyan,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                          const SizedBox(height: 25),

                          /// Already have account?
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                "Already have an account?",
                                style: TextStyle(
                                  color: Color(0xFF607D8B),
                                  fontSize: 14,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const LoginScreen(),
                                    ),
                                  );
                                },
                                child: const Text(
                                  'Login',
                                  style: TextStyle(
                                    color: Colors.cyan,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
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
