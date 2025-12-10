import 'package:flutter/material.dart';

class CustomBottomNav extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;

  const CustomBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF4F5F7), // 🌤️ soft dark-white background
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: BottomNavigationBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        currentIndex: selectedIndex,
        onTap: onItemTapped,
        selectedItemColor: const Color(0xFF00BCD4), // 💠 cyan highlight
        unselectedItemColor: Colors.grey.shade600,
        selectedFontSize: 13,
        unselectedFontSize: 12,
        showUnselectedLabels: true,
        items: [
          _navItem(Icons.home_rounded, "Home", 0),
          _navItem(Icons.search_rounded, "Search", 1),
          _navItem(Icons.shopping_cart_rounded, "Cart", 2),
          _navItem(Icons.receipt_long_rounded, "My Orders", 3),
          _navItem(Icons.person_rounded, "Profile", 4),
        ],
      ),
    );
  }

  BottomNavigationBarItem _navItem(IconData icon, String label, int index) {
    return BottomNavigationBarItem(
      icon: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Icon(icon, size: 26),
      ),
      activeIcon: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Color(0xFF00BCD4), // cyan accent underline
              width: 2,
            ),
          ),
        ),
        child: Icon(icon, size: 26, color: Color(0xFF00BCD4)),
      ),
      label: label,
    );
  }
}
