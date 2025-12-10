import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class RemovedItemsPage extends StatelessWidget {
  final List<Map<String, dynamic>> removedItems;
  final void Function(Map<String, dynamic>) onRestore;

  const RemovedItemsPage({
    super.key,
    required this.removedItems,
    required this.onRestore,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // 📌 Desktop/Web padding adjustment
    double horizontalPadding = size.width > 900 ? size.width * 0.18 : 14;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),

      appBar: AppBar(
        title: const Text(
          "Removed Products",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
        centerTitle: true,
      ),

      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: removedItems.isEmpty
            ? const Center(
          child: Text(
            "No removed products yet.",
            style: TextStyle(color: Colors.black54, fontSize: 16),
          ),
        )
            : ListView.separated(
          padding: const EdgeInsets.only(top: 18, bottom: 18),
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemCount: removedItems.length,
          itemBuilder: (context, index) {
            final item = removedItems[index];
            final product = item['product'] as Map<String, dynamic>;
            final name = product['name'] ?? 'Product';
            final img = product['imageUrl'] ?? '';
            final qty = item['qty'] ?? 1;
            final price = item['price'] ?? 0.0;

            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 🖼 Product Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: CachedNetworkImage(
                      imageUrl: img,
                      height: 70,
                      width: 70,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Container(
                        height: 70,
                        width: 70,
                        color: Colors.grey[200],
                        child:
                        const Icon(Icons.image, color: Colors.grey),
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  // 📝 Name + Price + QTY
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF263238),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Qty: $qty",
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "₹${price.toString()}",
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.cyan,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 🔄 Restore Button
                  TextButton(
                    onPressed: () {
                      onRestore(item);
                      Navigator.pop(context);
                    },
                    child: const Text(
                      "Restore",
                      style: TextStyle(
                        color: Colors.blueAccent,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
