import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:ready_cart/pages/widgets/cart_manager.dart';
import 'package:ready_cart/pages/checkout_page.dart';

class BillDetailsPage extends StatelessWidget {
  final CartManager cartManager;

  const BillDetailsPage({super.key, required this.cartManager});

  @override
  Widget build(BuildContext context) {
    final items = cartManager.items;
    final size = MediaQuery.of(context).size;

    // ⭐ Desktop / Tablet responsive padding
    double horizontalPadding = size.width > 900 ? size.width * 0.15 : 16;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: const Text("Bill Details"),
        backgroundColor: Colors.white,
        elevation: 1,
        foregroundColor: Colors.black,
      ),

      body: items.isEmpty
          ? const Center(
        child: Text(
          "🛒 No items in cart",
          style: TextStyle(fontSize: 16, color: Colors.black54),
        ),
      )
          : Column(
        children: [
          // ======== LIST SECTION ==========
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                ),
                separatorBuilder: (_, __) =>
                const Divider(thickness: 0.3, height: 18),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final id = items[index].key;
                  final item = items[index].value;
                  final product = item['product'] as Map<String, dynamic>;
                  final qty = item['qty'] as int;
                  final price = item['price'] as double;
                  final total = price * qty;

                  final name = product['name'] ?? 'Product';
                  final weight = product['quantity']?.toString() ?? '';
                  final img = product['imageUrl'] ?? '';

                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),

                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // 🖼 Image
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: CachedNetworkImage(
                            imageUrl: img,
                            height: 65,
                            width: 65,
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) => Container(
                              height: 65,
                              width: 65,
                              color: Colors.grey[200],
                              child: const Icon(Icons.image),
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        // 📄 Product Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                              if (weight.isNotEmpty)
                                Text(
                                  weight,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black54,
                                  ),
                                ),
                              const SizedBox(height: 4),

                              Text(
                                "₹${price.toStringAsFixed(2)} x $qty",
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // 💰 Total Price
                        Text(
                          "₹${total.toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),

          // ======== BOTTOM SUMMARY SECTION ==========
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 16,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                  offset: Offset(0, -2),
                ),
              ],
            ),

            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Subtotal
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Subtotal",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                    Text(
                      "₹${cartManager.totalPrice.toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),

                const Divider(height: 18, thickness: 0.4),

                // Grand Total
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Total (Including Taxes)",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "₹${cartManager.totalPrice.toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        color: Colors.cyan,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Proceed Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.cyan,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              CheckoutPage(cartManager: cartManager),
                        ),
                      );
                    },
                    child: const Text(
                      "Proceed to Pay",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
