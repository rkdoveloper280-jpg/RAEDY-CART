import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:ready_cart/pages/cart_tab.dart';
import 'package:ready_cart/pages/widgets/cart_manager.dart';
import '../product_details_page.dart';
import 'product_tile.dart';

class ProductGrid extends StatelessWidget {
  final String searchQuery;
  final String? categoryId;

  const ProductGrid({
    super.key,
    required this.searchQuery,
    required this.categoryId,
  });

  @override
  Widget build(BuildContext context) {
    final cartManager = CartManager();

    Query col = FirebaseFirestore.instance.collection('products');

    if (categoryId != null) {
      col = col.where('categoryId', isEqualTo: categoryId);
    }

    return AnimatedBuilder(
      animation: cartManager,
      builder: (context, _) {
        return StreamBuilder<QuerySnapshot>(
          stream: col.snapshots(),
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(color: Colors.cyan),
                ),
              );
            }

            var docs = snap.data!.docs;

            /// 🔍 Search filter
            if (searchQuery.isNotEmpty) {
              docs = docs.where((d) {
                final name = (d['name'] ?? '')
                    .toString()
                    .toLowerCase();
                return name.contains(searchQuery.toLowerCase());
              }).toList();
            }

            if (docs.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: Text(
                    "No matching products",
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
              );
            }

            return LayoutBuilder(
              builder: (context, constraints) {
                int cross = 2;
                double aspect = 0.68;

                if (constraints.maxWidth > 600) {
                  cross = 3;
                  aspect = 0.75;
                }
                if (constraints.maxWidth > 950) {
                  cross = 4;
                  aspect = 0.90;
                }

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: docs.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cross,
                    childAspectRatio: aspect,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  itemBuilder: (context, i) {
                    final d =
                    docs[i].data() as Map<String, dynamic>;
                    final id = docs[i].id;

                    return ProductTile(
                      product: {...d, "id": id},
                      inCart: cartManager.cart.containsKey(id),
                      cartQty: cartManager.cart[id]?['qty'] ?? 0,
                      onAdd: () => cartManager.addToCart(id, d),
                      onRemove: () => cartManager.removeFromCart(id),
                      onViewCart: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CartTab(),
                        ),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductDetailsPage(
                              product: d,
                              productId: id,
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}
