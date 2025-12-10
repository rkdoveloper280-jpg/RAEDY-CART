import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';

class CategoriesList extends StatelessWidget {
  final Function(String) onCategorySelected;
  final String? selectedId;

  const CategoriesList({
    super.key,
    required this.onCategorySelected,
    this.selectedId,
  });

  @override
  Widget build(BuildContext context) {
    final col = FirebaseFirestore.instance.collection('categories');

    print('🟢 CategoriesList build() called — listening to Firestore...');

    return SizedBox(
      height: 110,
      child: StreamBuilder<QuerySnapshot>(
        stream: col.snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            print('⏳ Waiting for Firestore data...');
          }

          if (snap.hasError) {
            print('❌ Firestore Error: ${snap.error}');
          }

          if (!snap.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.cyanAccent),
            );
          }

          final docs = snap.data!.docs;
          print('✅ Firestore snapshot received: ${docs.length} categories');
          for (var d in docs) {
            final data = d.data() as Map<String, dynamic>;
            print(
              '📦 Category => ID: ${d.id}, Name: ${data['name']}, Icon: ${data['iconUrl']}',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            scrollDirection: Axis.horizontal,
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final d = docs[i].data() as Map<String, dynamic>;
              final name = d['name'] ?? '';
              final iconUrl = d['iconUrl'] ?? '';
              final isSelected = selectedId == docs[i].id;

              return Column(
                children: [
                  GestureDetector(
                    onTap: () {
                      print('👉 Category tapped: ${docs[i].id}');
                      onCategorySelected(docs[i].id);
                    },
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.cyanAccent : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(color: Colors.black12, blurRadius: 6),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: iconUrl.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: iconUrl,
                                fit: BoxFit.contain,
                                errorWidget: (_, __, ___) =>
                                    const Icon(Icons.error, color: Colors.red),
                              )
                            : const Icon(
                                Icons.local_offer,
                                color: Colors.cyanAccent,
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 80,
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
