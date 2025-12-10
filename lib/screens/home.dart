import 'package:flutter/material.dart';
import 'package:ready_cart/screens/widgets/custom_bottom_nav.dart';
import 'navigation/side_drawer.dart';
import '../pages/home_tab.dart';
import '../pages/search_tab.dart';
import '../pages/cart_tab.dart';
import '../pages/profile_tab.dart';
import '../pages/my_orders_tab.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final List<Widget> _pages = const [
    HomeTab(),
    SearchTab(),
    CartTab(),
    MyOrdersTab(),
    ProfileScreen(),
  ];

  void _changeTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isDesktop = width >= 900;

    return Scaffold(
      key: _scaffoldKey,
      drawer: const SideDrawer(),
      backgroundColor: const Color(0xFF0A1220),

      // ------------------ DESKTOP NAVIGATION (TOP BAR) ------------------
      appBar: isDesktop
          ? PreferredSize(
        preferredSize: const Size.fromHeight(82),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0A1220), Color(0xFF0F1B33)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.menu, color: Colors.white),
                iconSize: 30,
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              ),

              const SizedBox(width: 15),

              const Text(
                "Ready Kart",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const Spacer(),

              // ⭐ Desktop Nav Items (CustomBottomNav style)
              _desktopNavItem(Icons.home_rounded, "Home", 0),
              _desktopNavItem(Icons.search_rounded, "Search", 1),
              _desktopNavItem(Icons.shopping_cart_rounded, "Cart", 2),
              _desktopNavItem(Icons.receipt_long_rounded, "Orders", 3),
              _desktopNavItem(Icons.person_rounded, "Profile", 4),
            ],
          ),
        ),
      )
          : AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Color(0xFF263238)),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: const Text(
          "Ready Kart",
          style: TextStyle(
            color: Color(0xFF263238),
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined,
                color: Color(0xFF263238)),
            onPressed: () => _changeTab(2),
          ),
        ],
      ),

      // ------------------ MAIN BODY (Page Switching) ------------------
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _pages[_selectedIndex],
      ),

      // ------------------ MOBILE BOTTOM NAVIGATION ------------------
      bottomNavigationBar: isDesktop
          ? null
          : CustomBottomNav(
        selectedIndex: _selectedIndex,
        onItemTapped: _changeTab,
      ),
    );
  }

  // --------------------------- DESKTOP NAV ITEM ---------------------------
  Widget _desktopNavItem(IconData icon, String label, int index) {
    bool active = _selectedIndex == index;

    return InkWell(
      onTap: () => _changeTab(index),
      hoverColor: Colors.white12,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        decoration: active
            ? const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Color(0xFF00BCD4), // SAME CYAN COLOR
              width: 3,
            ),
          ),
        )
            : null,
        child: Row(
          children: [
            Icon(
              icon,
              size: 22,
              color: active ? const Color(0xFF00BCD4) : Colors.white70,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: active ? const Color(0xFF00BCD4) : Colors.white70,
                fontSize: 16,
                fontWeight: active ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
