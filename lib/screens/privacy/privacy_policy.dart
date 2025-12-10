import 'package:flutter/material.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  void _downloadPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Download Policy"),
        content: const Text(
          "Privacy Policy download feature is available in the web version of ReadyKart. "
              "You can view or copy the policy content here.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "OK",
              style: TextStyle(color: Colors.cyan),
            ),
          ),
        ],
      ),
    );
  }

  void _contactSupport(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Contact Support"),
        content: const Text(
          "For any privacy concerns or queries, please reach out to:\n\n"
              "📧 support@readykart.com",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Close",
              style: TextStyle(color: Colors.cyan),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // 🔥 Responsive font sizes
    double titleFont = size.width * 0.045;
    titleFont = titleFont.clamp(20, 34);

    double headerFont = size.width * 0.028;
    headerFont = headerFont.clamp(16, 26);

    double bodyFont = size.width * 0.02;
    bodyFont = bodyFont.clamp(13, 20);

    double sectionSpacing = size.height * 0.02;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.8,
        centerTitle: true,
        title: Text(
          "Privacy Policy",
          style: TextStyle(
            color: const Color(0xFF263238),
            fontWeight: FontWeight.w600,
            fontSize: size.width * 0.045 > 22 ? 22 : size.width * 0.045,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF263238)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: size.width * 0.05 > 40 ? 40 : size.width * 0.05,
            vertical: 30,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🩵 Page Main Title
                  Text(
                    "Privacy Policy - ReadyKart",
                    style: TextStyle(
                      fontSize: titleFont,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF263238),
                    ),
                  ),

                  SizedBox(height: sectionSpacing * 0.5),

                  Text(
                    "At ReadyKart, we value your privacy. This document explains how we collect, "
                        "use, and protect your personal data.",
                    style: TextStyle(
                      fontSize: bodyFont,
                      color: const Color(0xFF607D8B),
                      height: 1.6,
                    ),
                  ),

                  SizedBox(height: sectionSpacing),

                  // 📌 Section 1
                  Text(
                    "1. Data Collection",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: headerFont,
                      color: const Color(0xFF263238),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "We collect basic information such as your name, email, phone number, "
                        "and address only for processing orders securely and efficiently.",
                    style: TextStyle(
                      fontSize: bodyFont,
                      color: const Color(0xFF607D8B),
                      height: 1.5,
                    ),
                  ),

                  SizedBox(height: sectionSpacing),

                  // 📌 Section 2
                  Text(
                    "2. Payment Security",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: headerFont,
                      color: const Color(0xFF263238),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "All payments are processed securely through Razorpay. "
                        "We never store your card or payment details.",
                    style: TextStyle(
                      fontSize: bodyFont,
                      color: const Color(0xFF607D8B),
                      height: 1.5,
                    ),
                  ),

                  SizedBox(height: sectionSpacing),

                  // 📌 Section 3
                  Text(
                    "3. Usage of Data",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: headerFont,
                      color: const Color(0xFF263238),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Your data is used only for order tracking, personalized updates, "
                        "and occasional offers. We never sell or misuse your data.",
                    style: TextStyle(
                      fontSize: bodyFont,
                      color: const Color(0xFF607D8B),
                      height: 1.5,
                    ),
                  ),

                  SizedBox(height: sectionSpacing),

                  // 📌 Section 4
                  Text(
                    "4. Third-Party Services",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: headerFont,
                      color: const Color(0xFF263238),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "We may work with trusted partners for analytics and delivery. "
                        "All such services are bound by strict data privacy terms.",
                    style: TextStyle(
                      fontSize: bodyFont,
                      color: const Color(0xFF607D8B),
                      height: 1.5,
                    ),
                  ),

                  SizedBox(height: sectionSpacing * 2),

                  // 🧾 Footer
                  Center(
                    child: Text(
                      "© 2025 ReadyKart | All Rights Reserved",
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: bodyFont - 1,
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
