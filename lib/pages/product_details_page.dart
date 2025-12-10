// ignore_for_file: use_build_context_synchronously

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:ready_cart/pages/cart_tab.dart';
import 'package:ready_cart/pages/widgets/cart_manager.dart';
import 'package:ready_cart/pages/widgets/similar_products_inline.dart';

// ---------------------------------------------------------
// FULL SCREEN IMAGE VIEWER WIDGET
// ---------------------------------------------------------
class FullScreenImageViewer extends StatefulWidget {
  final List<String> images;
  final int startIndex;

  const FullScreenImageViewer({
    super.key,
    required this.images,
    required this.startIndex,
  });

  @override
  State<FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<FullScreenImageViewer> {
  late PageController _controller;
  int _currentIndex = 0;
  Timer? _slider;

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: widget.startIndex);
    _currentIndex = widget.startIndex;
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _slider?.cancel();
    if (widget.images.length <= 1) return;

    _slider = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!mounted) return;
      int nextIndex = (_currentIndex + 1) % widget.images.length;

      _controller.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );

      setState(() => _currentIndex = nextIndex);
    });
  }

  @override
  void dispose() {
    _slider?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.images.length,
            onPageChanged: (i) => setState(() => _currentIndex = i),
            itemBuilder: (_, i) {
              return Center(
                child: CachedNetworkImage(
                  imageUrl: widget.images[i],
                  fit: BoxFit.contain,
                ),
              );
            },
          ),

          Positioned(
            top: 40,
            right: 20,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 32),
              onPressed: () => Navigator.pop(context),
            ),
          ),

          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                widget.images.length,
                    (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentIndex == index ? 14 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: _currentIndex == index ? Colors.white : Colors.grey,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------
// MAIN PRODUCT PAGE
// ---------------------------------------------------------
class ProductDetailsPage extends StatefulWidget {
  final Map<String, dynamic>? product;
  final String productId;

  const ProductDetailsPage({
    super.key,
    this.product,
    required this.productId,
  });

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  final cartManager = CartManager();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Map<String, dynamic>? product;
  List<String> imageUrls = [];

  final PageController _pageController = PageController();
  int _currentImageIndex = 0;
  Timer? _autoSlider;

  @override
  void initState() {
    super.initState();
    cartManager.addListener(_update);
    _loadProductData();
  }

  @override
  void dispose() {
    cartManager.removeListener(_update);
    _pageController.dispose();
    _autoSlider?.cancel();
    super.dispose();
  }

  void _update() => setState(() {});

  Future<void> _loadProductData() async {
    try {
      final String id = widget.productId.isNotEmpty
          ? widget.productId
          : widget.product?['id'] ?? '';

      if (id.isEmpty) {
        setState(() => product = widget.product);
        return;
      }

      final doc = await _db.collection('products').doc(id).get();

      if (doc.exists) {
        setState(() {
          product = {...doc.data()!, 'id': id};
          imageUrls = List<String>.from(product?['imageUrls'] ?? []);
        });
      } else {
        setState(() {
          product = widget.product;
          imageUrls = List<String>.from(widget.product?['imageUrls'] ?? []);
        });
      }

      _startAutoSlide();
    } catch (_) {
      setState(() => product = widget.product);
    }
  }

  void _startAutoSlide() {
    _autoSlider?.cancel();
    if (imageUrls.isEmpty) return;

    _autoSlider = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!mounted) return;

      int nextIndex = (_currentImageIndex + 1) % imageUrls.length;

      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );

      setState(() => _currentImageIndex = nextIndex);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (product == null) {
      return const Scaffold(
        backgroundColor: Color(0xFFF5F6FA),
        body: Center(
          child: CircularProgressIndicator(color: Colors.cyan),
        ),
      );
    }

    final id = product?['id'] ?? '';
    final title = product?['name'] ?? '';
    final price = double.tryParse(product?['price']?.toString() ?? '0') ?? 0.0;
    final qty = product?['quantity']?.toString() ?? '';
    final stock = int.tryParse(product?['stock']?.toString() ?? '0') ?? 0;
    final isOutOfStock = stock <= 0;
    final inCart = cartManager.cart.containsKey(id);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Text(
          title,
          style: const TextStyle(
            color: Color(0xFF263238),
            fontWeight: FontWeight.w700,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF263238)),
        centerTitle: true,
      ),

      body: LayoutBuilder(
        builder: (context, constraints) {
          bool isDesktop = constraints.maxWidth > 900;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                if (isDesktop)
                  _buildDesktopLayout(id, title, price, qty, isOutOfStock, inCart)
                else
                  _buildMobileLayout(id, title, price, qty, isOutOfStock, inCart),

                const SizedBox(height: 30),

                SimilarProductsInline(
                  categoryId: product!['categoryId'],
                  currentProductId: id,
                ),
              ],
            ),
          );
        },
      ),

      bottomNavigationBar: _buildCartSummary(),
    );
  }

  // DESKTOP LAYOUT
  Widget _buildDesktopLayout(
      String id, String title, double price, String qty, bool isOutOfStock, bool inCart) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: _buildImageSlider(height: 280),
        ),
        const SizedBox(width: 25),
        Expanded(
          flex: 5,
          child: _buildDetailsSection(id, title, price, qty, isOutOfStock, inCart),
        ),
      ],
    );
  }

  // MOBILE LAYOUT
  Widget _buildMobileLayout(
      String id, String title, double price, String qty, bool isOutOfStock, bool inCart) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildImageSlider(height: 250),
        const SizedBox(height: 20),
        _buildDetailsSection(id, title, price, qty, isOutOfStock, inCart),
      ],
    );
  }

  // IMAGE SLIDER WITH FULLSCREEN BUTTON
  Widget _buildImageSlider({required double height}) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          // Slider
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: PageView.builder(
              controller: _pageController,
              itemCount: imageUrls.length,
              onPageChanged: (i) => setState(() => _currentImageIndex = i),
              itemBuilder: (_, i) => CachedNetworkImage(
                imageUrl: imageUrls[i],
                fit: BoxFit.contain,
              ),
            ),
          ),

          // FULL SCREEN ICON
          Positioned(
            top: 10,
            right: 10,
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FullScreenImageViewer(
                      images: imageUrls,
                      startIndex: _currentImageIndex,
                    ),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.fullscreen,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ),
          ),

          // Indicator
          Positioned(
            bottom: 10,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                imageUrls.length,
                    (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: _currentImageIndex == index ? 14 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color:
                    _currentImageIndex == index ? Colors.cyan : Colors.grey,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // DETAILS SECTION
  Widget _buildDetailsSection(
      String id, String title, double price, String qty, bool isOutOfStock, bool inCart) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF263238),
                  ),
                ),
              ),
              Text(
                "₹${price.toStringAsFixed(2)}",
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.cyan,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                qty,
                style: const TextStyle(
                  color: Color(0xFF607D8B),
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child:
                isOutOfStock ? _buildOutOfStockButton() : _buildCartButton(id, inCart),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOutOfStockButton() {
    return Container(
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.redAccent),
        color: Colors.redAccent.withOpacity(0.15),
      ),
      child: const Text(
        "Out of Stock",
        style: TextStyle(
          color: Colors.redAccent,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildCartButton(String id, bool inCart) {
    return SizedBox(
      height: 44,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.cyan,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        icon: const Icon(Icons.shopping_cart_outlined),
        label: Text(
          inCart ? "View Cart" : "Add to Cart",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        onPressed: () {
          if (!inCart) {
            cartManager.addToCart(id, {...product!, 'id': id});
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text("Added to cart!")));
          } else {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const CartTab()));
          }
        },
      ),
    );
  }

  Widget _buildCartSummary() {
    return AnimatedBuilder(
      animation: cartManager,
      builder: (_, __) {
        if (cartManager.cart.isEmpty) return const SizedBox.shrink();
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(color: Colors.white),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.shopping_cart_outlined, color: Colors.cyan),
                  const SizedBox(width: 8),
                  Text("${cartManager.totalItems} items"),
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
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CartTab()),
                  );
                },
                child: const Text("View Cart"),
              ),
            ],
          ),
        );
      },
    );
  }
}
