import 'package:flutter/material.dart';
import 'package:ready_cart/pages/cart_tab.dart';
import 'package:ready_cart/pages/widgets/cart_manager.dart';
import 'wid/search_bar.dart';
import 'wid/category_chips.dart';
import 'wid/product_grid.dart';

class SearchTab extends StatefulWidget {
  const SearchTab({super.key});

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  String _searchQuery = '';
  String? _selectedCategoryId;
  final CartManager cartManager = CartManager();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // Desktop or Web wide screen layout
    double horizontalPadding = size.width > 900 ? size.width * 0.15 : 16;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding:
                  EdgeInsets.symmetric(horizontal: horizontalPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 18),

                      const Center(
                        child: Text(
                          "Browse Products",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      /// 🔍 Search Bar
                      SearchInput(
                        onChanged: (v) =>
                            setState(() => _searchQuery = v.trim()),
                      ),

                      const SizedBox(height: 16),

                      /// 🏷 Category Chips
                      CategoryChips(
                        selectedId: _selectedCategoryId,
                        onCategorySelected: (id) {
                          setState(() {
                            _selectedCategoryId =
                            id == _selectedCategoryId ? null : id;
                          });
                        },
                      ),

                      const SizedBox(height: 20),

                      /// 🛒 Product Grid
                      ProductGrid(
                        searchQuery: _searchQuery,
                        categoryId: _selectedCategoryId,
                      ),

                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
            ),

            /// 🛒 Bottom Cart Summary
            AnimatedBuilder(
              animation: cartManager,
              builder: (context, _) {
                if (cartManager.cart.isEmpty) {
                  return const SizedBox.shrink();
                }

                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: 12,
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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.shopping_cart_outlined,
                              color: Colors.cyan),
                          const SizedBox(width: 8),
                          Text(
                            "${cartManager.totalItems} items",
                            style: const TextStyle(
                                fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            "₹${cartManager.totalPrice.toStringAsFixed(2)}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.cyan,
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.cyan,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 22, vertical: 12),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const CartTab()),
                          );
                        },
                        child: const Text(
                          "View Cart",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
