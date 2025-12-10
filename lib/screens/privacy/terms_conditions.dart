import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class TermsConditionsPage extends StatelessWidget {
  const TermsConditionsPage({super.key});

  // 📥 Save terms locally
  Future<void> downloadTerms(BuildContext context) async {
    const content = '''
Terms & Conditions - ReadyKart

Welcome to ReadyKart. By using our services, you agree to comply with the following terms.

1. Account Responsibility
You must provide valid details. Misuse may result in suspension.

2. Product Information
We ensure accurate product details but are not liable for third-party errors.

3. Payments & Refunds
All transactions are processed securely. Refunds follow our refund policy.

4. Intellectual Property
All content, design, and branding belong to ReadyKart.
''';

    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/TermsConditions.txt');
      await file.writeAsString(content);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Terms & Conditions file saved successfully!"),
          backgroundColor: Colors.green.shade600,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error saving file: $e"),
          backgroundColor: Colors.red.shade600,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // 🔥 Responsive Text Sizes
    double titleFont = size.width * 0.045; // Main title
    titleFont = titleFont.clamp(22, 40);

    double subTitleFont = size.width * 0.025;
    subTitleFont = subTitleFont.clamp(15, 22);

    double contentFont = size.width * 0.018;
    contentFont = contentFont.clamp(13, 18);

    double sectionTitleFont = size.width * 0.022;
    sectionTitleFont = sectionTitleFont.clamp(16, 20);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          "Terms & Conditions",
          style: TextStyle(
            color: const Color(0xFF263238),
            fontWeight: FontWeight.w700,
            fontSize: subTitleFont,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF263238)),
      ),

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 750, // Desktop screens ke liye perfect width
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: size.width * 0.05,
                vertical: 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // 🩵 Header Title
                    Text(
                      "Welcome to ReadyKart!",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: titleFont,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF263238),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      "Please read our terms carefully before using the app.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: subTitleFont,
                        color: const Color(0xFF607D8B),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // 📋 Terms Content
                    _buildTermSection(
                      title: "1. Account Responsibility",
                      content:
                      "You are responsible for providing accurate account details and all activity under your account.",
                      size: size,
                      titleFont: sectionTitleFont,
                      contentFont: contentFont,
                    ),

                    _buildTermSection(
                      title: "2. Product Information",
                      content:
                      "We ensure product information is accurate, but minor variations may occur due to updates or third-party data.",
                      size: size,
                      titleFont: sectionTitleFont,
                      contentFont: contentFont,
                    ),

                    _buildTermSection(
                      title: "3. Payments & Refunds",
                      content:
                      "Payments are processed securely. Refunds follow our policy and may take a few business days.",
                      size: size,
                      titleFont: sectionTitleFont,
                      contentFont: contentFont,
                    ),

                    _buildTermSection(
                      title: "4. Intellectual Property",
                      content:
                      "All content, branding, and assets belong to ReadyKart and cannot be reused without permission.",
                      size: size,
                      titleFont: sectionTitleFont,
                      contentFont: contentFont,
                    ),

                    SizedBox(height: size.height * 0.06),

                    // 🩶 Footer
                    Text(
                      "© 2025 ReadyKart | All Rights Reserved",
                      style: TextStyle(
                        color: const Color(0xFF90A4AE),
                        fontSize: contentFont - 2,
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

  // 🧩 Responsive Section Builder
  Widget _buildTermSection({
    required String title,
    required String content,
    required Size size,
    required double titleFont,
    required double contentFont,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: const Color(0xFF263238),
              fontWeight: FontWeight.w700,
              fontSize: titleFont,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            content,
            style: TextStyle(
              color: const Color(0xFF455A64),
              fontSize: contentFont,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
