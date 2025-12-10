import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:ready_cart/pages/product_details_page.dart';
import 'package:ready_cart/pages/widgets/cart_manager.dart';
import 'package:ready_cart/pages/cart_tab.dart';

class SimilarProductsInline extends StatelessWidget {
  final String categoryId;
  final String currentProductId;

  const SimilarProductsInline({
    super.key,
    required this.categoryId,
    required this.currentProductId,
  });

  @override
  Widget build(BuildContext context) {
    final cart = CartManager();
    final width = MediaQuery.of(context).size.width;

    // ⭐ Responsive Columns
    int crossAxis = width >= 1200
        ? 4
        : width >= 900
        ? 3
        : width >= 600
        ? 3
        : 2;

    final query = FirebaseFirestore.instance
        .collection('products')
        .where('categoryId', isEqualTo: categoryId);

    return AnimatedBuilder(
      animation: cart,
      builder: (_, __) {
        return StreamBuilder<QuerySnapshot>(
          stream: query.snapshots(),
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator(color: Colors.cyan)),
              );
            }

            final docs = snap.data!.docs
                .where((d) => d.id != currentProductId)
                .toList();

            if (docs.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Text("No similar products found",
                    style: TextStyle(color: Colors.grey)),
              );
            }

            return GridView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              physics: const NeverScrollableScrollPhysics(),
              itemCount: docs.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxis,
                childAspectRatio:
                width >= 1000 ? 0.82 : 0.68, // ⭐ Perfect matching ratio
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
              ),
              itemBuilder: (context, index) {
                final data = docs[index].data() as Map<String, dynamic>;
                final id = docs[index].id;

                final imageUrl = data['imageUrl'] ??
                    (data['imageUrls'] != null && data['imageUrls'].isNotEmpty
                        ? data['imageUrls'][0]
                        : "");

                final title = data['name'] ?? '';
                final qty = data['quantity']?.toString() ?? '';
                final price = data['price']?.toString() ?? '0';
                final stock =
                    int.tryParse(data['stock']?.toString() ?? '0') ?? 0;

                return _SimilarProductCard(
                  id: id,
                  imageUrl: imageUrl,
                  title: title,
                  qty: qty,
                  price: price,
                  stock: stock,
                  productData: data,
                  inCart: cart.cart.containsKey(id),
                  onAddToCart: () => cart.addToCart(id, data),
                  onViewCart: () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) => const CartTab())),
                  onOpenDetails: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ProductDetailsPage(product: data, productId: id),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _SimilarProductCard extends StatelessWidget {
  final String id, imageUrl, title, qty, price;
  final int stock;
  final bool inCart;
  final Map<String, dynamic> productData;
  final VoidCallback onAddToCart;
  final VoidCallback onViewCart;
  final VoidCallback onOpenDetails;

  const _SimilarProductCard({
    required this.id,
    required this.imageUrl,
    required this.title,
    required this.qty,
    required this.price,
    required this.stock,
    required this.productData,
    required this.inCart,
    required this.onAddToCart,
    required this.onViewCart,
    required this.onOpenDetails,
  });

  @override
  Widget build(BuildContext context) {
    final out = stock <= 0;

    return GestureDetector(
      onTap: onOpenDetails,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 7,
              offset: Offset(0, 3),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ⭐ IMAGE AREA
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(14)),
                  image: imageUrl.isNotEmpty
                      ? DecorationImage(
                    image: CachedNetworkImageProvider(imageUrl),
                    fit: BoxFit.cover,
                  )
                      : null,
                  color: Colors.grey.shade200,
                ),
              ),
            ),

            // ⭐ DETAILS AREA
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // TITLE
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xFF263238),
                    ),
                  ),

                  const SizedBox(height: 4),

                  // QTY
                  Text(
                    qty,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),

                  const SizedBox(height: 6),

                  // PRICE
                  Text(
                    "₹$price",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.cyan,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // ⭐ BUTTON AREA
                  SizedBox(
                    width: double.infinity,
                    height: 38,
                    child: out
                        ? Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.redAccent),
                      ),
                      child: const Text(
                        "Out of Stock",
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                        : inCart
                        ? OutlinedButton(
                      onPressed: onViewCart,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.cyan),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text(
                        "View Cart",
                        style: TextStyle(
                          color: Colors.cyan,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                        : ElevatedButton(
                      onPressed: onAddToCart,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.cyan,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text(
                        "Add to Cart",
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
