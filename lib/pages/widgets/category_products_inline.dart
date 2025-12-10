import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:ready_cart/pages/product_details_page.dart';
import 'package:ready_cart/pages/cart_tab.dart';
import 'cart_manager.dart';

class CategoryProductsInline extends StatelessWidget {
  final String categoryId;

  const CategoryProductsInline({super.key, required this.categoryId});

  @override
  Widget build(BuildContext context) {
    final cartManager = CartManager();

    final prods = FirebaseFirestore.instance
        .collection('products')
        .where('categoryId', isEqualTo: categoryId);

    return AnimatedBuilder(
      animation: cartManager,
      builder: (context, _) {
        return StreamBuilder<QuerySnapshot>(
          stream: prods.snapshots(),
          builder: (context, snap) {
            if (!snap.hasData) {
              return const SizedBox(
                height: 200,
                child: Center(
                  child: CircularProgressIndicator(color: Colors.cyan),
                ),
              );
            }

            final docs = snap.data!.docs;

            if (docs.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(
                  child: Text(
                    "No products found in this category.",
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
              );
            }

            return Padding(
              padding: const EdgeInsets.all(10),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isDesktop = constraints.maxWidth > 900;
                  final cross = isDesktop ? 4 : 2;
                  final aspect = isDesktop ? 0.95 : 0.68;

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: docs.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cross,
                      childAspectRatio: aspect,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                    ),
                    itemBuilder: (context, i) {
                      final d = docs[i].data() as Map<String, dynamic>;
                      final id = docs[i].id;

                      final img = d['imageUrl'] ??
                          ((d['imageUrls']?.isNotEmpty ?? false)
                              ? d['imageUrls'][0]
                              : '');

                      final title = d['name'] ?? '';
                      final price = d['price']?.toString() ?? '0';
                      final qty = d['quantity']?.toString() ?? '';
                      final stock =
                          int.tryParse(d['stock']?.toString() ?? '0') ?? 0;

                      return _ProductCard(
                        img: img,
                        title: title,
                        qty: qty,
                        price: price,
                        inCart: cartManager.cart.containsKey(id),
                        availableStock: stock,
                        onAddToCart: () => cartManager.addToCart(id, d),
                        onViewCart: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const CartTab()),
                        ),
                        onTapProduct: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ProductDetailsPage(product: d, productId: id),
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
  final String img, title, qty, price;
  final bool inCart;
  final int availableStock;
  final VoidCallback onAddToCart;
  final VoidCallback onViewCart;
  final VoidCallback onTapProduct;

  const _ProductCard({
    required this.img,
    required this.title,
    required this.qty,
    required this.price,
    required this.inCart,
    required this.availableStock,
    required this.onAddToCart,
    required this.onViewCart,
    required this.onTapProduct,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final isOutOfStock = availableStock <= 0;

    return GestureDetector(
      onTap: onTapProduct,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 5,
              offset: Offset(0, 3),
            )
          ],
        ),
        child: Column(
          children: [
            /// FIX: Image fixed height prevents overflow
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(14),
              ),
              child: Container(
                height: isDesktop ? 170 : 140,
                width: double.infinity,
                color: Colors.grey[200],
                child: img.isEmpty
                    ? Icon(Icons.image, size: 50, color: Colors.grey[400])
                    : CachedNetworkImage(
                  imageUrl: img,
                  fit: BoxFit.cover,
                ),
              ),
            ),

            /// FIX: Expanded makes content flexible → No overflow ever
            Expanded(
              child: Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      qty,
                      style:
                      const TextStyle(color: Colors.black54, fontSize: 12),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      "₹$price",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    const Spacer(),

                    /// FIX: Buttons never overflow now
                    if (isOutOfStock)
                      Container(
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.red),
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.red.withOpacity(0.1),
                        ),
                        child: const Text(
                          "Out of Stock",
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    else if (!inCart)
                      SizedBox(
                        height: 40,
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: onAddToCart,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.cyan,
                          ),
                          child: const Text(
                            "Add to Cart",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      )
                    else
                      SizedBox(
                        height: 40,
                        width: double.infinity,
                        child: TextButton(
                          onPressed: onViewCart,
                          child: const Text(
                            "View Cart",
                            style: TextStyle(
                              color: Colors.cyan,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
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
