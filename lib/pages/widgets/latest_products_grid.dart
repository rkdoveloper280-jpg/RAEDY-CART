import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:ready_cart/pages/product_details_page.dart';
import 'package:ready_cart/pages/cart_tab.dart';
import 'cart_manager.dart';

class LatestProductsGrid extends StatelessWidget {
  final int crossAxisCount;

  const LatestProductsGrid({super.key, required this.crossAxisCount});

  @override
  Widget build(BuildContext context) {
    final cartManager = CartManager();

    final prods = FirebaseFirestore.instance
        .collection('products')
        .orderBy('createdAt', descending: true);

    return AnimatedBuilder(
      animation: cartManager,
      builder: (context, _) {
        return StreamBuilder<QuerySnapshot>(
          stream: prods.snapshots(),
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.cyan),
              );
            }

            final docs = snap.data!.docs;

            return Padding(
              padding: const EdgeInsets.all(8),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isDesktop = constraints.maxWidth > 900;
                  final aspect = isDesktop ? 1.10 : 0.68;
                  final maxW = isDesktop ? 330.0 : double.infinity;

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: docs.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      childAspectRatio: aspect,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                    ),
                    itemBuilder: (context, i) {
                      final d = docs[i].data() as Map<String, dynamic>;
                      final String id = docs[i].id;

                      return Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: maxW),
                          child: _ProductCard(
                            id: id,
                            data: d,
                            cartManager: cartManager,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

class _ProductCard extends StatelessWidget {
  final String id;
  final Map<String, dynamic> data;
  final CartManager cartManager;

  const _ProductCard({
    required this.id,
    required this.data,
    required this.cartManager,
  });

  @override
  Widget build(BuildContext context) {
    final img = data['imageUrl'] ?? '';
    final title = data['name'] ?? '';
    final qty = data['quantity']?.toString() ?? '';
    final price = data['price']?.toString() ?? '0';
    final int stock = int.tryParse(data['stock']?.toString() ?? '0') ?? 0;

    final isOutOfStock = stock <= 0;
    final inCart = cartManager.cart.containsKey(id);

    final isDesktop = MediaQuery.of(context).size.width > 900;

    return GestureDetector(
      onTap: () {
        // ⭐ Product Click = Product Details Page Open
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailsPage(
              product: data,
              productId: id,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
          ],
        ),
        child: Column(
          children: [
            // ⭐ IMAGE
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              child: Container(
                height: isDesktop ? 170 : 140,
                width: double.infinity,
                color: Colors.grey[200],
                child: img.isEmpty
                    ? Icon(Icons.image, color: Colors.grey[400], size: 50)
                    : CachedNetworkImage(imageUrl: img, fit: BoxFit.cover),
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                      const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 3),

                    Text(qty,
                        style:
                        const TextStyle(fontSize: 12, color: Colors.black54)),
                    const SizedBox(height: 3),

                    Text("₹$price",
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 16)),
                    const Spacer(),

                    // ⭐ BUTTON AREA
                    if (isOutOfStock)
                      Container(
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.08),
                          border: Border.all(color: Colors.red),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          "Out of Stock",
                          style: TextStyle(
                              color: Colors.red, fontWeight: FontWeight.bold),
                        ),
                      )
                    else if (!inCart)
                      SizedBox(
                        height: 38,
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.cyan,
                          ),
                          onPressed: () => cartManager.addToCart(id, data),
                          child: const Text("Add to Cart",
                              style: TextStyle(color: Colors.white)),
                        ),
                      )
                    else
                      SizedBox(
                        height: 38,
                        child: TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const CartTab()),
                          ),
                          child: const Text("View Cart",
                              style: TextStyle(color: Colors.cyan)),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
