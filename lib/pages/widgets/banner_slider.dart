import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';

class BannerSlider extends StatefulWidget {
  const BannerSlider({super.key});

  @override
  State<BannerSlider> createState() => _BannerSliderState();
}

class _BannerSliderState extends State<BannerSlider> {
  final PageController _controller = PageController(viewportFraction: 1.0);
  Timer? _timer;
  int _current = 0;

  void _startAutoScroll(int count) {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (count == 0) return;

      _current = (_current + 1) % count;

      if (mounted) {
        _controller.animateToPage(
          _current,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // ⭐ Double type height (NO ERROR)
    final double bannerHeight = size.width > 900 ? 300.0 : 180.0;

    final slidesRef = FirebaseFirestore.instance
        .collection('slides')
        .orderBy('createdAt', descending: false);

    return StreamBuilder<QuerySnapshot>(
      stream: slidesRef.snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return SizedBox(
            height: bannerHeight,
            width: double.infinity,
            child: const Center(
              child: CircularProgressIndicator(color: Colors.cyan),
            ),
          );
        }

        final docs = snapshot.data!.docs;
        _startAutoScroll(docs.length);

        if (docs.isEmpty) {
          return Container(
            height: bannerHeight,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: const Text("No slides available"),
          );
        }

        return SizedBox(
          height: bannerHeight,
          width: double.infinity,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: PageView.builder(
              controller: _controller,
              itemCount: docs.length,
              itemBuilder: (context, i) {
                final data = docs[i].data() as Map<String, dynamic>;
                final image = data["imageUrl"] ?? "";

                return Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    image: image.isNotEmpty
                        ? DecorationImage(
                      image: CachedNetworkImageProvider(image),
                      fit: BoxFit.cover,
                    )
                        : null,
                  ),
                  child: image.isEmpty
                      ? const Center(
                    child: Text(
                      "No Image",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                  )
                      : null,
                );
              },
            ),
          ),
        );
      },
    );
  }
}
