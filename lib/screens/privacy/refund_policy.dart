import 'package:flutter/material.dart';

class RefundPolicyPage extends StatelessWidget {
  const RefundPolicyPage({super.key});

  // 🧾 Simulated "Download Policy" for mobile/web
  void _downloadRefundPolicy(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Refund Policy downloaded successfully."),
        backgroundColor: Color(0xFF607D8B),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // 📧 Contact Support Dialog
  void _contactSupport(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text(
          "Contact Support",
          style: TextStyle(
            color: Color(0xFF607D8B),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          "For any refund or order issues, please email us at:\n\nsupport@readykart.com",
          style: TextStyle(
            color: Color(0xFF455A64),
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              "OK",
              style: TextStyle(
                color: Color(0xFF607D8B),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // 🔥 Responsive scaling
    double titleFont = size.width * 0.045;
    double subTitleFont = size.width * 0.03;
    double contentFont = size.width * 0.02;

    titleFont = titleFont.clamp(22, 35);
    subTitleFont = subTitleFont.clamp(16, 26);
    contentFont = contentFont.clamp(13, 18);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.4,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFF263238)),
        title: Text(
          "Refund Policy",
          style: TextStyle(
            color: const Color(0xFF263238),
            fontWeight: FontWeight.w700,
            fontSize: subTitleFont,
          ),
        ),
      ),

      // 🧾 Main Responsive Content
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650), // Desktop center
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: size.width * 0.05,
                vertical: size.height * 0.04,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 🩵 App Name
                  Text(
                    "READY KART",
                    style: TextStyle(
                      fontSize: titleFont,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF263238),
                      letterSpacing: 1.3,
                    ),
                  ),

                  SizedBox(height: size.height * 0.01),

                  // 🔵 Section Subtitle
                  Text(
                    "Refund Policy",
                    style: TextStyle(
                      color: const Color(0xFF607D8B),
                      fontSize: subTitleFont,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),

                  SizedBox(height: size.height * 0.03),

                  // 📄 Intro Paragraph
                  Text(
                    "We value your satisfaction at ReadyKart. If you experience any issues with your order, please review our refund and cancellation terms below.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color(0xFF455A64),
                      fontSize: contentFont,
                      height: 1.6,
                    ),
                  ),

                  SizedBox(height: size.height * 0.04),

                  // ☑ Section 1
                  _sectionTitle("1. Refund Eligibility", subTitleFont),
                  Text(
                    "Refunds are applicable only for defective, damaged, or incorrect products reported within 3 days of delivery.",
                    textAlign: TextAlign.justify,
                    style: TextStyle(
                      color: const Color(0xFF455A64),
                      fontSize: contentFont,
                      height: 1.6,
                    ),
                  ),

                  SizedBox(height: size.height * 0.03),

                  // ☑ Section 2
                  _sectionTitle("2. Refund Process", subTitleFont),
                  Text(
                    "After approval, refunds will be credited to your original payment method within 7 working days.",
                    textAlign: TextAlign.justify,
                    style: TextStyle(
                      color: const Color(0xFF455A64),
                      fontSize: contentFont,
                      height: 1.6,
                    ),
                  ),

                  SizedBox(height: size.height * 0.03),

                  // ☑ Section 3
                  _sectionTitle("3. Cancellation Policy", subTitleFont),
                  Text(
                    "You can cancel orders before they are dispatched. Once shipped, cancellations cannot be processed.",
                    textAlign: TextAlign.justify,
                    style: TextStyle(
                      color: const Color(0xFF455A64),
                      fontSize: contentFont,
                      height: 1.6,
                    ),
                  ),

                  SizedBox(height: size.height * 0.05),

                  // 🟦 Buttons Row (Download + Contact Support)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // ⬇ Download Button
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF607D8B),
                          padding: EdgeInsets.symmetric(
                            horizontal: size.width * 0.06,
                            vertical: size.height * 0.015,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () => _downloadRefundPolicy(context),
                        child: Text(
                          "Download Policy",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: contentFont,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      SizedBox(width: size.width * 0.05),

                      // 📧 Contact Button
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF263238),
                          padding: EdgeInsets.symmetric(
                            horizontal: size.width * 0.06,
                            vertical: size.height * 0.015,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () => _contactSupport(context),
                        child: Text(
                          "Contact Support",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: contentFont,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: size.height * 0.08),

                  // 🧩 Footer
                  Text(
                    "© 2025 ReadyKart | All Rights Reserved",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: contentFont * 0.85,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ⭐ Responsive Section Title Widget
  Widget _sectionTitle(String title, double fontSize) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(
        title,
        style: TextStyle(
          color: const Color(0xFF607D8B),
          fontWeight: FontWeight.bold,
          fontSize: fontSize,
        ),
      ),
    );
  }
}
