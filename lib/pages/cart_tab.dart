import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:ready_cart/pages/BillDetailsPage.dart';
import 'package:ready_cart/pages/widgets/cart_manager.dart';
import 'package:ready_cart/pages/removed_items_page.dart';
import 'package:ready_cart/pages/checkout_page.dart';

class CartTab extends StatefulWidget {
  const CartTab({super.key});

  @override
  State<CartTab> createState() => _CartTabState();
}

class _CartTabState extends State<CartTab> {
  final cartManager = CartManager();
  final List<Map<String, dynamic>> removedItems = [];
  bool _removedPopupVisible = false;

  @override
  void initState() {
    super.initState();
    cartManager.addListener(_update);
  }

  @override
  void dispose() {
    cartManager.removeListener(_update);
    super.dispose();
  }

  void _update() => setState(() {});

  void _showRemovedPopup() {
    setState(() => _removedPopupVisible = true);
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) setState(() => _removedPopupVisible = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = cartManager.items;
    final size = MediaQuery.of(context).size;

    // 🖥 Desktop Responsive Padding (same as HomeTab)
    double horizontalPadding = size.width > 900 ? size.width * 0.15 : 14;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          "My Cart",
          style: TextStyle(
            color: Color(0xFF263238),
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFF263238)),
      ),
      body: Stack(
        children: [
          items.isEmpty
              ? const Center(
            child: Text(
              "🛒 Your Cart is Empty",
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF607D8B),
                fontWeight: FontWeight.w500,
              ),
            ),
          )
              : Column(
            children: [
              Expanded(
                child: Padding(
                  padding:
                  EdgeInsets.symmetric(horizontal: horizontalPadding),
                  child: ListView.separated(
                    padding: const EdgeInsets.only(top: 16, bottom: 120),
                    separatorBuilder: (_, __) =>
                    const SizedBox(height: 14),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final id = items[index].key;
                      final item = items[index].value;
                      final product =
                      item['product'] as Map<String, dynamic>;
                      final qty = item['qty'] as int;
                      final price = item['price'] as double;
                      final total = price * qty;

                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            )
                          ],
                        ),
                        child: Row(
                          children: [
                            /// 📦 Image
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: CachedNetworkImage(
                                imageUrl:
                                product['imageUrl'] ?? '',
                                width: 75,
                                height: 75,
                                fit: BoxFit.cover,
                                errorWidget: (_, __, ___) => Container(
                                  width: 75,
                                  height: 75,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.image),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),

                            /// 📝 Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product['name'] ?? 'Product',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if ((product['quantity'] ?? '')
                                      .toString()
                                      .isNotEmpty)
                                    Text(
                                      product['quantity'] ?? '',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                ],
                              ),
                            ),

                            /// 🔢 Qty & Price
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.grey.shade300,
                                    ),
                                    borderRadius:
                                    BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      IconButton(
                                        iconSize: 20,
                                        padding: EdgeInsets.zero,
                                        icon: const Icon(Icons.remove),
                                        onPressed: () {
                                          if (qty <= 1) {
                                            cartManager.removeFromCart(id);
                                            removedItems.add({
                                              'key': id,
                                              'product': product,
                                              'qty': qty,
                                              'price': price,
                                            });
                                            _showRemovedPopup();
                                          } else {
                                            cartManager
                                                .removeFromCart(id);
                                          }
                                        },
                                      ),
                                      Padding(
                                        padding:
                                        const EdgeInsets.symmetric(
                                            horizontal: 8),
                                        child: Text(
                                          "$qty",
                                          style: const TextStyle(
                                              fontWeight:
                                              FontWeight.w600),
                                        ),
                                      ),
                                      IconButton(
                                        iconSize: 20,
                                        padding: EdgeInsets.zero,
                                        icon: const Icon(Icons.add),
                                        onPressed: () =>
                                            cartManager.addToCart(
                                                id, product),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  "₹${total.toStringAsFixed(0)}",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                )
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),

              /// 🧾 Bottom Bill Summary — Centered Like Desktop
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 14,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                  BorderRadius.vertical(top: Radius.circular(20)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, -3),
                    )
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Total: ₹${cartManager.totalPrice.toStringAsFixed(0)}",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BillDetailsPage(
                                    cartManager: cartManager),
                              ),
                            );
                          },
                          child: const Text(
                            "View Bill",
                            style: TextStyle(
                              color: Colors.cyan,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.cyan,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CheckoutPage(
                                  cartManager: cartManager),
                            ),
                          );
                        },
                        child: const Text(
                          "Proceed to Checkout",
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ],
          ),

          /// ❗ Removed Popup
          if (_removedPopupVisible)
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
                padding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                        color: Colors.black12,
                        blurRadius: 6,
                        offset: Offset(0, -2))
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.remove_shopping_cart_outlined,
                            color: Colors.redAccent),
                        SizedBox(width: 8),
                        Text(
                          "Product removed",
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF263238)),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () async {
                        setState(() => _removedPopupVisible = false);
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RemovedItemsPage(
                              removedItems: removedItems,
                              onRestore: (item) {
                                final id = item['key'];
                                final product = item['product'];
                                cartManager.addToCart(id, product);
                                removedItems.remove(item);
                              },
                            ),
                          ),
                        );
                      },
                      child: const Text(
                        "View Removed",
                        style: TextStyle(
                            color: Colors.cyan, fontWeight: FontWeight.bold),
                      ),
                    )
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
