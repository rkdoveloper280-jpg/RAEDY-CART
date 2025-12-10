// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:html' as html;
import 'dart:js' as js;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../pages/widgets/cart_manager.dart';
import 'my_orders_tab.dart';

class PaymentPage extends StatefulWidget {
  final CartManager cartManager;
  final Map<String, dynamic> addressData;

  const PaymentPage({
    super.key,
    required this.cartManager,
    required this.addressData,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  final Razorpay _razorpay = Razorpay();
  bool _isProcessing = false;

  bool _orderPlaced = false;
  String _paymentId = "";

  final String backendUrl = "https://cfvgbhnjmk.onrender.com";

  @override
  void initState() {
    super.initState();

    if (kIsWeb) {
      _listenWebCallbacks();
    } else {
      _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleSuccess);
      _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleError);
    }
  }

  // WEB CALLBACK LISTENER
  void _listenWebCallbacks() {
    html.window.onMessage.listen((event) {
      Map<String, dynamic>? data;

      try {
        if (event.data is String) {
          data = jsonDecode(event.data);
        } else if (event.data is Map) {
          data = Map<String, dynamic>.from(event.data);
        }
      } catch (_) {
        return;
      }

      if (data == null) return;

      final evt = data["event"];

      if (evt == "complete") {
        final pid = data["data"]["razorpay_payment_id"];
        _onPaymentSuccess(pid);
      }

      if (evt == "error") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Payment Failed"), backgroundColor: Colors.red),
        );
      }
    });
  }

  @override
  void dispose() {
    if (!kIsWeb) _razorpay.clear();
    super.dispose();
  }

  Future<void> _startPayment() async {
    setState(() => _isProcessing = true);

    try {
      final res = await http.post(
        Uri.parse("$backendUrl/create-order"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "amount": widget.cartManager.totalPrice,
          "currency": "INR",
        }),
      );

      final data = jsonDecode(res.body);

      _openCheckout(data["orderId"], data["amount"], data["currency"]);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Payment Error: $e")),
      );
    }

    setState(() => _isProcessing = false);
  }

  void _openCheckout(String orderId, int amount, String currency) {
    final options = {
      "key": "rzp_live_RcaNPYteyZo2vt",
      "amount": amount,
      "currency": currency,
      "order_id": orderId,
      "name": "ReadyCart",
      "description": "Order Payment",
      "prefill": {
        "email": widget.addressData["email"],
        "contact": widget.addressData["phone"],
      },
    };

    if (kIsWeb) {
      js.context.callMethod("openRazorpayCheckout", [
        js.JsObject.jsify(options),
      ]);
    } else {
      _razorpay.open(options);
    }
  }

  Future<void> _handleSuccess(PaymentSuccessResponse res) async {
    _onPaymentSuccess(res.paymentId ?? "");
  }

  void _handleError(PaymentFailureResponse res) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Payment Failed"), backgroundColor: Colors.red),
    );
  }

  void _onPaymentSuccess(String paymentId) async {
    _saveOrder(paymentId);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Payment Successful!"),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _saveOrder(String paymentId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final id = _db.collection("orders").doc().id;

    await _db.collection("orders").doc(id).set({
      "orderId": id,
      "paymentId": paymentId,
      "userId": user.uid,
      "status": "Placed",
      "timestamp": FieldValue.serverTimestamp(),
      ...widget.addressData,
      "items": widget.cartManager.cart.values.map((e) => {
        "id": e["product"]["id"],
        "name": e["product"]["name"],
        "image": e["product"]["imageUrl"],
        "qty": e["qty"],
        "price": e["price"],
      }).toList(),
      "total": widget.cartManager.totalPrice,
    });

    widget.cartManager.clearCart();

    setState(() {
      _orderPlaced = true;
      _paymentId = paymentId;
    });
  }

  // ------------------------------------------------------------------
  // UI STARTS HERE (White clean layout like product cards)
  // ------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          "Payment",
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: _orderPlaced
          ? _buildSuccessUI()
          : _buildPaymentUI(isDesktop),
    );
  }

  // ⭐ White card UI like LatestProductsGrid
  Widget _buildPaymentUI(bool isDesktop) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          width: isDesktop ? 500 : double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Order Summary",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              _summaryRow("Subtotal", "₹${widget.cartManager.totalPrice}"),
              _summaryRow("Shipping", "Free"),
              const Divider(),
              _summaryRow("Total", "₹${widget.cartManager.totalPrice}", bold: true),

              const SizedBox(height: 25),

              const Text(
                "Delivery Address",
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),

              _addressSection(),

              const SizedBox(height: 25),

              const Text(
                "Payment Method",
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.credit_card, color: Colors.blue),
                title: const Text("Razorpay"),
                subtitle: const Text("UPI / Wallet / Cards"),
              ),

              const SizedBox(height: 20),

              _isProcessing
                  ? const Center(child: CircularProgressIndicator())
                  : SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton(
                  onPressed: _startPayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyan,
                  ),
                  child: const Text(
                    "Pay Now",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 14, color: Colors.black87)),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _addressSection() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.addressData["name"] ?? "",
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(widget.addressData["phone"] ?? ""),
          Text(widget.addressData["address"] ?? "",
              style: const TextStyle(color: Colors.black54)),
          Text(widget.addressData["email"] ?? ""),
        ],
      ),
    );
  }

  // ⭐ SUCCESS UI (White clean style)
  Widget _buildSuccessUI() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(maxWidth: 420),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 6),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, size: 80, color: Colors.green),
            const SizedBox(height: 12),
            const Text(
              "Payment Successful",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text("Payment ID: $_paymentId", style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const MyOrdersTab()),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child: const Text("View Orders", style: TextStyle(color: Colors.white)),
            )
          ],
        ),
      ),
    );
  }
}
