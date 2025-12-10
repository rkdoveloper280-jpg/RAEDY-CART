import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UpdatePasswordSection extends StatefulWidget {
  const UpdatePasswordSection({super.key});

  @override
  _UpdatePasswordSectionState createState() => _UpdatePasswordSectionState();
}

class _UpdatePasswordSectionState extends State<UpdatePasswordSection> {
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isVisible = false;
  bool isLoading = false;

  bool showCurrentPassword = false;
  bool showNewPassword = false;
  bool showConfirmPassword = false;

  Future<void> _updatePassword() async {
    final currentPassword = currentPasswordController.text.trim();
    final newPassword = newPasswordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (currentPassword.isEmpty ||
        newPassword.isEmpty ||
        confirmPassword.isEmpty) {
      _showSnack("❗ कृपया सभी पासवर्ड फ़ील्ड भरें");
      return;
    }

    if (newPassword != confirmPassword) {
      _showSnack("❗ नया पासवर्ड और पुष्टि मेल नहीं खा रहे हैं");
      return;
    }

    setState(() => isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || user.email == null) {
        _showSnack("❌ उपयोगकर्ता लॉगिन नहीं है");
        return;
      }

      final cred = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );

      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(newPassword);

      _showSnack("✅ पासवर्ड सफलतापूर्वक अपडेट किया गया");
      currentPasswordController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();
      setState(() => isVisible = false);
    } catch (e) {
      _showSnack("❌ पासवर्ड अपडेट में त्रुटि: ${e.toString()}");
    }

    setState(() => isLoading = false);
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required bool showPassword,
    required VoidCallback toggleVisibility,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          obscureText: !showPassword,
          decoration: InputDecoration(
            labelText: label,
            labelStyle: const TextStyle(color: Colors.black54),
            prefixIcon: const Icon(Icons.lock_outline, color: Colors.blueGrey),
            suffixIcon: IconButton(
              icon: Icon(
                showPassword ? Icons.visibility : Icons.visibility_off,
                color: Colors.blueGrey,
              ),
              onPressed: toggleVisibility,
            ),
            filled: true,
            fillColor: Colors.grey.shade100,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.blueAccent, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final arrowIcon =
    isVisible ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        children: [
          // Header row (expand/collapse)
          ListTile(
            leading: CircleAvatar(
              radius: 22,
              backgroundColor: Colors.blueAccent.withOpacity(0.1),
              child: const Icon(Icons.lock, size: 22, color: Colors.black54),
            ),
            title: const Text(
              "Update Password",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            trailing: Icon(arrowIcon, color: Colors.black54),
            onTap: () => setState(() => isVisible = !isVisible),
          ),

          // Expanded section
          if (isVisible)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              child: Column(
                children: [
                  _buildPasswordField(
                    label: "Current Password",
                    controller: currentPasswordController,
                    showPassword: showCurrentPassword,
                    toggleVisibility: () {
                      setState(() =>
                      showCurrentPassword = !showCurrentPassword);
                    },
                  ),
                  _buildPasswordField(
                    label: "New Password",
                    controller: newPasswordController,
                    showPassword: showNewPassword,
                    toggleVisibility: () {
                      setState(() => showNewPassword = !showNewPassword);
                    },
                  ),
                  _buildPasswordField(
                    label: "Confirm Password",
                    controller: confirmPasswordController,
                    showPassword: showConfirmPassword,
                    toggleVisibility: () {
                      setState(() =>
                      showConfirmPassword = !showConfirmPassword);
                    },
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _updatePassword,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black54,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Text("Update Password"),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
