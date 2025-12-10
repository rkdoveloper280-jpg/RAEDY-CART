import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class MyOrdersTab extends StatelessWidget {
  const MyOrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text(
            "⚠️ Please login to view your orders",
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF607D8B),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    final orderStream = FirebaseFirestore.instance
        .collection('orders')
        .where('userId', isEqualTo: user.uid)
        .orderBy('timestamp', descending: true)
        .snapshots();

    final size = MediaQuery.of(context).size;
    double horizontalPadding = size.width > 900 ? size.width * 0.15 : 12; // ⭐ Same as HomeTab

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          'My Orders',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),

      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: StreamBuilder<QuerySnapshot>(
          stream: orderStream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.cyan),
              );
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Text(
                  '📦 No orders found',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF607D8B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }

            final orders = snapshot.data!.docs;

            return ListView.builder(
              padding: const EdgeInsets.only(top: 16),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                return OrderCard(
                  order: orders[index].data() as Map<String, dynamic>,
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class OrderCard extends StatelessWidget {
  final Map<String, dynamic> order;
  const OrderCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final timestamp = order['timestamp'] as Timestamp?;
    final date = timestamp != null
        ? '${timestamp.toDate().day}/${timestamp.toDate().month}/${timestamp.toDate().year}'
        : 'N/A';

    final items = (order['items'] as List? ?? [])
        .map((e) => e as Map<String, dynamic>)
        .toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 3),
          )
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// 🔹 ORDER ID + DATE
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  "Order ID: ${order['orderId'] ?? ''}",
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                    fontSize: 14,
                  ),
                ),
              ),
              Text(
                date,
                style: const TextStyle(color: Colors.black45, fontSize: 12),
              )
            ],
          ),

          const SizedBox(height: 10),
          Divider(color: Colors.grey.shade300),

          const SizedBox(height: 6),

          /// 🔹 ITEMS LIST
          ...items.map((item) {
            final image = item["image"] ?? "";
            final name = item["name"] ?? "";
            final qty = item["qty"] ?? 0;
            final price = item["price"] ?? 0;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: image != ""
                        ? CachedNetworkImage(
                      imageUrl: image,
                      height: 60,
                      width: 60,
                      fit: BoxFit.cover,
                    )
                        : Container(
                      height: 60,
                      width: 60,
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.image_not_supported),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                              fontSize: 15),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Qty: $qty",
                          style: const TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "₹$price",
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Colors.green,
                          ),
                        )
                      ],
                    ),
                  )
                ],
              ),
            );
          }),

          Divider(color: Colors.grey.shade300),

          const SizedBox(height: 6),

          /// 🔹 TOTAL + STATUS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Total: ₹${order['total'] ?? 0}",
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.green),
              ),

              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.cyan.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "Status: ${order['status'] ?? 'Placed'}",
                  style: const TextStyle(
                      color: Colors.cyan,
                      fontWeight: FontWeight.w700,
                      fontSize: 13),
                ),
              ),
            ],
          ),

          if (order["paymentId"] != null) ...[
            const SizedBox(height: 6),
            Text(
              "Payment ID: ${order['paymentId']}",
              style: const TextStyle(color: Colors.black45, fontSize: 12),
            )
          ]
        ],
      ),
    );
  }
}
