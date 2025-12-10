import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ready_cart/pages/widgets/cart_manager.dart';
import 'package:ready_cart/pages/payment_page.dart';

class CheckoutPage extends StatefulWidget {
  final CartManager cartManager;
  const CheckoutPage({super.key, required this.cartManager});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  final nameCtrl = TextEditingController();
  final surnameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final altPhoneCtrl = TextEditingController();
  final address1Ctrl = TextEditingController();
  final address2Ctrl = TextEditingController();
  final pincodeCtrl = TextEditingController();

  bool _loading = true;
  bool _isEditing = true;

  @override
  void initState() {
    super.initState();
    _loadUserDetails();
  }

  Future<void> _loadUserDetails() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        final doc = await _db.collection('users').doc(user.uid).get();
        if (doc.exists) {
          final data = doc.data()!;
          nameCtrl.text = data['name'] ?? '';
          surnameCtrl.text = data['surname'] ?? '';
          emailCtrl.text = data['email'] ?? user.email ?? '';
          phoneCtrl.text = data['phone'] ?? '';
        }
      }
    } catch (e) {
      debugPrint("Error loading user details: $e");
    } finally {
      setState(() => _loading = false);
    }
  }

  void _showConfirmAddressPopup() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          "Confirm Delivery Address",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: ListBody(
            children: [
              Text("${nameCtrl.text} ${surnameCtrl.text}"),
              Text(emailCtrl.text),
              Text("📞 ${phoneCtrl.text}"),
              if (altPhoneCtrl.text.isNotEmpty)
                Text("Alt: ${altPhoneCtrl.text}"),
              const SizedBox(height: 8),
              Text("${address1Ctrl.text}, ${address2Ctrl.text}"),
              Text("Pincode: ${pincodeCtrl.text}"),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _isEditing = true);
            },
            child: const Text("Edit Address"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan),
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PaymentPage(
                    cartManager: widget.cartManager,
                    addressData: {
                      'name': nameCtrl.text,
                      'surname': surnameCtrl.text,
                      'email': emailCtrl.text,
                      'phone': phoneCtrl.text,
                      'altPhone': altPhoneCtrl.text,
                      'address1': address1Ctrl.text,
                      'address2': address2Ctrl.text,
                      'pincode': pincodeCtrl.text,
                    },
                  ),
                ),
              );
            },
            child: const Text("Confirm & Pay"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    /// 📌 Responsive Desktop Padding
    double horizontalPadding =
    size.width > 900 ? size.width * 0.22 : 16; // desktop center

    if (_loading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator(color: Colors.cyan)),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        title: const Text('Confirm Your Order'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 16),
        child: Form(
          key: _formKey,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12.withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),

            /// MAIN COLUMN (always centered)
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildEditableField("First Name", nameCtrl),
                _buildEditableField("Surname", surnameCtrl),
                _buildEditableField("Email", emailCtrl,
                    keyboard: TextInputType.emailAddress),
                _buildEditableField("Mobile Number", phoneCtrl,
                    keyboard: TextInputType.phone),
                _buildEditableField("Alternate Mobile", altPhoneCtrl,
                    keyboard: TextInputType.phone),
                _buildEditableField("Address Line 1", address1Ctrl, maxLines: 2),
                _buildEditableField("Address Line 2", address2Ctrl, maxLines: 2),
                _buildEditableField("Pincode", pincodeCtrl,
                    keyboard: TextInputType.number),

                const SizedBox(height: 25),

                SizedBox(
                  height: 55,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.location_on_outlined, size: 22),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.cyan,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    label: const Text(
                      "Confirm Address & Pay",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        color: Colors.white,
                      ),
                    ),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        setState(() => _isEditing = false);
                        _showConfirmAddressPopup();
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEditableField(
      String label,
      TextEditingController ctrl, {
        TextInputType keyboard = TextInputType.text,
        int maxLines = 1,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: ctrl,
        enabled: _isEditing,
        keyboardType: keyboard,
        maxLines: maxLines,
        validator: (v) => v == null || v.isEmpty ? "Required" : null,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.grey.shade50,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.cyan, width: 1.4),
          ),
        ),
      ),
    );
  }
}
