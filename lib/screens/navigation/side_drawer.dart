import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:ready_cart/pages/profile_tab.dart';
import 'package:ready_cart/screens/navigation/update_password_section.dart';
import 'package:url_launcher/url_launcher.dart';

import '../login_screen.dart';
import '../privacy/privacy_policy.dart';
import '../privacy/terms_conditions.dart';
import '../privacy/refund_policy.dart';

class SideDrawer extends StatefulWidget {
  final GlobalKey<ScaffoldState>? scaffoldKey;

  const SideDrawer({super.key, this.scaffoldKey});

  @override
  _SideDrawerState createState() => _SideDrawerState();
}

class _SideDrawerState extends State<SideDrawer> {
  String userName = "Loading...";
  String userEmail = "Loading...";
  String? profileImageUrl;

  final String privacyPolicyVersion = "1.2";
  final String termsConditionsVersion = "1.2";
  final String refundPolicyVersion = "1.0";

  @override
  void initState() {
    super.initState();
    _fetchUserDetails();
  }

  Future<void> _fetchUserDetails() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        final data = doc.data();
        if (doc.exists && data != null && mounted) {
          setState(() {
            userName = data['name'] ?? 'No Name';
            userEmail = data['email'] ?? user.email ?? 'No Email';
            profileImageUrl = data['profileImage'];
          });
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        userName = 'Error';
        userEmail = 'Error';
      });
    }
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    try {
      bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) throw Exception('Could not launch');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to open link. Please check your internet.'),
        ),
      );
    }
  }

  void _showInfoDialog({required String title, required String content}) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Text(content, style: const TextStyle(fontSize: 15)),
        ),
        actions: [
          TextButton(
            child: const Text('Close', style: TextStyle(color: Colors.blueAccent)),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Log Out', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            child: const Text('Cancel', style: TextStyle(color: Colors.blueAccent)),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text('OK', style: TextStyle(color: Colors.redAccent)),
            onPressed: () async {
              Navigator.pop(context);
              await FirebaseAuth.instance.signOut();
              if (!mounted) return;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTile(IconData icon, String title, VoidCallback onTap,
      {Color? iconColor}) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? Colors.blueGrey[700]),
      title: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
      onTap: onTap,
    );
  }

  Widget _buildHeader() {
    return UserAccountsDrawerHeader(
      decoration: const BoxDecoration(color: Colors.white),
      currentAccountPicture: CircleAvatar(
        radius: 40,
        backgroundColor: Colors.grey.shade300,
        backgroundImage:
        profileImageUrl != null ? NetworkImage(profileImageUrl!) : null,
        child: profileImageUrl == null
            ? const Icon(Icons.person, size: 60, color: Colors.black54)
            : null,
      ),
      accountName: Text(
        userName,
        style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      ),
      accountEmail: Text(
        userEmail,
        style: const TextStyle(color: Colors.black87),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Container(
          color: Colors.white,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _buildHeader(),

              _buildTile(Icons.person_outline, 'Profile', () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              }),

              const UpdatePasswordSection(),

              const Divider(),

              _buildTile(Icons.description_outlined, 'Terms & Conditions (v1.2)', () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TermsConditionsPage()),
                );
              }),
              _buildTile(Icons.privacy_tip_outlined, 'Privacy Policy (v1.2)', () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PrivacyPolicyPage()),
                );
              }),
              _buildTile(Icons.receipt_long_outlined, 'Refund Policy (v1.0)', () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RefundPolicyPage()),
                );
              }),

              const Divider(),

              // ✅ WhatsApp Updated
              _buildTile(FontAwesomeIcons.whatsapp, 'WhatsApp Support', () {
                _launchURL('https://wa.me/917099035412');
              }, iconColor: Colors.green),

              // ❌ Telegram Removed

              // ❌ Share App Removed

              // ✅ Email Updated
              _buildTile(FontAwesomeIcons.envelope, 'Email Support', () {
                _launchURL('mailto:girisankar222@gmail.com');
              }, iconColor: Colors.orange),

              const Divider(),

              // ✅ Instagram Updated
              _buildTile(FontAwesomeIcons.instagram, 'Instagram', () {
                _launchURL(
                    'https://www.instagram.com/ready.kart?igsh=NmI3bDNwYW8wOTh2&utm_source=qr');
              }, iconColor: Colors.pink),

              // ❌ YouTube Removed

              _buildTile(Icons.info_outline, 'About Us', () {
                _showInfoDialog(
                  title: 'About Ready Kart',
                  content:
                  'Ready Kart brings you a seamless and secure shopping experience.\n\nApp Version: 1.0.0\nPrivacy v$privacyPolicyVersion | Terms v$termsConditionsVersion | Refund v$refundPolicyVersion',
                );
              }),

              const Divider(),

              _buildTile(Icons.logout, 'Logout', _showLogoutConfirmDialog,
                  iconColor: Colors.redAccent),
            ],
          ),
        ),
      ),
    );
  }
}
