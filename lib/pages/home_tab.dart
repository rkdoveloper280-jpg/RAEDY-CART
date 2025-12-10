import 'package:flutter/material.dart';
import 'package:ready_cart/pages/cart_tab.dart';
import 'widgets/banner_slider.dart';
import 'widgets/section_title.dart';
import 'widgets/delivery_badge.dart';
import 'widgets/categories_list.dart';
import 'widgets/cart_manager.dart';
import 'widgets/category_products_inline.dart';
import 'widgets/latest_products_grid.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String? selectedCategoryId;
  final CartManager cartManager = CartManager();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // 📌 Desktop/Web padding adjustment
    double horizontalPadding = size.width > 900 ? size.width * 0.15 : 12;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: size.height * 0.015),

                      // 🖼 Banner slider
                      const BannerSlider(),
                      SizedBox(height: size.height * 0.025),

                      /// 🎯 Categories Section
                      const SectionTitle(title: 'Shop by Category'),
                      const SizedBox(height: 10),

                      CategoriesList(
                        onCategorySelected: (catId) {
                          setState(() {
                            selectedCategoryId =
                            (selectedCategoryId == catId) ? null : catId;
                          });
                        },
                        selectedId: selectedCategoryId,
                      ),

                      const SizedBox(height: 16),

                      /// 🛍 Products Section
                      if (selectedCategoryId == null) ...[
                        SectionTitle(
                          title: 'Latest Products',
                          trailing: const DeliveryBadge(),
                        ),

                        const SizedBox(height: 12),

                        // 🟩 Responsive Grid
                        LayoutBuilder(
                          builder: (context, constraints) {
                            int columnCount = 2;

                            // Tablet
                            if (constraints.maxWidth > 600) {
                              columnCount = 3;
                            }
                            // Desktop/Web
                            if (constraints.maxWidth > 950) {
                              columnCount = 4;
                            }

                            return LatestProductsGrid(
                              crossAxisCount: columnCount,
                            );
                          },
                        ),
                      ] else ...[
                        SectionTitle(
                          title: 'Products',
                          trailing: TextButton(
                            onPressed: () {
                              setState(() => selectedCategoryId = null);
                            },
                            child: const Text(
                              "Clear Filter",
                              style: TextStyle(color: Colors.cyan),
                            ),
                          ),
                        ),

                        const SizedBox(height: 8),

                        // 🔥 Inline list stays auto responsive
                        CategoryProductsInline(
                          categoryId: selectedCategoryId!,
                        ),
                      ],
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
                      /// 🛒 Cart Info
                      Row(
                        children: [
                          const Icon(
                            Icons.shopping_cart_outlined,
                            color: Colors.cyan,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "${cartManager.totalItems} items",
                            style: const TextStyle(fontWeight: FontWeight.w600),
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

                      /// 📦 View Cart Button
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.cyan,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 12,
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const CartTab()),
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
