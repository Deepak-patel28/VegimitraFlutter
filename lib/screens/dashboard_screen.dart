import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegimitra_app/core/theme/app_colors.dart';
import 'package:vegimitra_app/features/categories/presentation/widgets/all_categories_screen.dart';

import '../services/account_context_service.dart';
import '../features/categories/presentation/widgets/category_section.dart';
import '../features/products/presentation/widgets/product_section.dart';
import '../features/cart/presentation/providers/cart_provider.dart';
import '../features/cart/presentation/screens/cart_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _selectedIndex = 0;
  int selectedIndex = 0;
  String? userTypeName;
  int? userTypeId;

  // Selected category
  int? selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _loadAccountType();
  }

  Future<void> _loadAccountType() async {
    final id = await AccountContextService.getUserTypeId();
    final name = await AccountContextService.getUserTypeName();

    if (!mounted) return;

    setState(() {
      userTypeId = id;
      userTypeName = name;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cartItems = ref.watch(cartProvider);

    return Scaffold(
      backgroundColor: Colors.white,

      drawer: _buildDrawer(),

      appBar: _buildAppBar(),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSearchBar(),
            _buildBanner(),

            // CATEGORY SECTION
            CategorySection(
              selectedCategoryId: selectedCategoryId,
              onCategorySelected: (categoryId) {
                setState(() {
                  selectedCategoryId = categoryId;
                });
              },
            ),

            // PRODUCT SECTION
            if (userTypeId != null)
              ProductSection(
                userTypeId: userTypeId!,
                categoryId: selectedCategoryId,
              )
            else
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(child: CircularProgressIndicator()),
              ),

            const SizedBox(height: 20),
          ],
        ),
      ),

      bottomNavigationBar: _buildBottomNavigation(cartItems.length),
    );
  }

  // APP BAR
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,

      leading: Builder(
        builder: (context) => IconButton(
          icon: Icon(Icons.menu, color: AppColors.primary, size: 30),
          onPressed: () {
            Scaffold.of(context).openDrawer();
          },
        ),
      ),

      title: Image.asset(
        'assets/images/VegimitraLogo.png',
        width: 150,
        height: 55,
        fit: BoxFit.contain,
      ),

      actions: [
        Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.lightGreen,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.store, color: AppColors.secondary),
              const SizedBox(width: 5),
              Text(
                userTypeName ?? 'Account',
                style: const TextStyle(
                  color: Color(0xFF064E25),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Icon(Icons.keyboard_arrow_down, color: Color(0xFF064E25)),
            ],
          ),
        ),

        IconButton(
          onPressed: () {},
          icon: const Icon(
            Icons.notifications_none,
            color: Color(0xFF064E25),
            size: 28,
          ),
        ),
      ],
    );
  }

  // SEARCH BAR
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Search fruits, vegetables...',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: const Color(0xFFF5F5F5),
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  // PROMOTIONAL BANNER
  Widget _buildBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 190,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFFE8F5B8), Color(0xFFC5E89A)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 10,
            bottom: 10,
            child: Icon(
              Icons.eco,
              size: 130,
              color: Colors.green.withValues(alpha: 0.20),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Fresh & Healthy',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF16833B),
                  ),
                ),
                const Text(
                  'Vegetables & Fruits',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF064E25),
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Goodness from Farm to Your Door',
                  style: TextStyle(fontSize: 12, color: Color(0xFF064E25)),
                ),
                const SizedBox(height: 15),

                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16833B),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text('Shop Now'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // SIDE DRAWER
  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 25),
            decoration: BoxDecoration(color: AppColors.lightGreen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.white,
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/VegimitraLogo.png',
                      width: 70,
                      height: 70,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 15),

                const Text(
                  'VegiMitra',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF16833B),
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'Account Type: ${userTypeName ?? 'Loading...'}',
                  style: const TextStyle(
                    color: Color(0xFF064E25),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _drawerItem(Icons.home, 'Home'),
                _drawerItem(Icons.shopping_cart, 'My Cart'),
                _drawerItem(Icons.receipt_long, 'My Orders'),
                _drawerItem(Icons.person, 'My Profile'),
                _drawerItem(Icons.location_on, 'My Addresses'),
                _drawerItem(Icons.favorite, 'Wishlist'),

                const Divider(),

                _drawerItem(Icons.phone, 'Contact Us'),
                _drawerItem(Icons.info, 'About VegiMitra'),
                _drawerItem(Icons.privacy_tip, 'Privacy Policy'),
                _drawerItem(Icons.description, 'Terms & Conditions'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      onTap: () {
        Navigator.pop(context);
      },
    );
  }

  // BOTTOM NAVIGATION
  Widget _buildBottomNavigation(int cartItemCount) {
    return BottomNavigationBar(
      currentIndex: selectedIndex,
      backgroundColor: Colors.white,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: Colors.grey.shade600,
      selectedLabelStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 12,
      ),
      unselectedLabelStyle: const TextStyle(fontSize: 12),
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      elevation: 8,

      onTap: (index) {
        setState(() {
          selectedIndex = index;
        });

        if (index == 1) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AllCategoriesScreen(),
            ),
          );
        } else if (index == 2) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CartScreen()),
          );
        }
      },

      items: [
        const BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          label: 'Home',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.category_outlined),
          label: 'Categories',
        ),
        BottomNavigationBarItem(
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.shopping_cart_outlined),
              if (cartItemCount > 0)
                Positioned(
                  right: -8,
                  top: -8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Text(
                      cartItemCount.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          label: 'Cart',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          label: 'Profile',
        ),
      ],
    );
  }
}
