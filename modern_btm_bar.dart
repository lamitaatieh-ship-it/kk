// Import required packages
import 'package:flutter/material.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:badges/badges.dart' as custom_badge; // For showing badge on cart icon
import 'package:provider/provider.dart';

import '../consts/modern_theme.dart'; // Custom theme constants
import '../providers/cart_provider.dart'; // For accessing cart item count
import '../widgets/modern_text_widget.dart'; // Custom text widget

// Import screens
import 'categories.dart';
import 'home_screen.dart';
import 'user.dart';
import 'cart/cart_screen.dart';

// This screen shows the modern-style bottom navigation bar
// It helps users switch between 4 main pages: Home, Categories, Cart, and Profile
class ModernBottomBarScreen extends StatefulWidget {
  const ModernBottomBarScreen({Key? key}) : super(key: key);

  @override
  State<ModernBottomBarScreen> createState() => _ModernBottomBarScreenState();
}

class _ModernBottomBarScreenState extends State<ModernBottomBarScreen>
    with TickerProviderStateMixin {
  int _selectedIndex = 0; // Keeps track of which tab is selected

  // Animation controller for the bottom bar transitions
  late AnimationController _animationController;
  late Animation<double> _animation;

  // List of all bottom bar tabs and their properties
  final List<Map<String, dynamic>> _pages = [
    {
      'page': const HomeScreen(),
      'title': 'Home',
      'icon': IconlyLight.home,
      'activeIcon': IconlyBold.home,
    },
    {
      'page': const CategoriesScreen(),
      'title': 'Categories',
      'icon': IconlyLight.category,
      'activeIcon': IconlyBold.category,
    },
    {
      'page': const CartScreen(),
      'title': 'Cart',
      'icon': IconlyLight.bag,
      'activeIcon': IconlyBold.bag,
    },
    {
      'page': const UserScreen(),
      'title': 'Profile',
      'icon': IconlyLight.profile,
      'activeIcon': IconlyBold.profile,
    },
  ];

  @override
  void initState() {
    super.initState();

    // Animation to make bottom navigation smooth
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    // Apply curved animation effect
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    // Start the animation
    _animationController.forward();
  }

  @override
  void dispose() {
    // Always dispose animation controller to prevent memory leaks
    _animationController.dispose();
    super.dispose();
  }

  // Called when a user taps on a bottom navigation icon
  void _selectedPage(int index) {
    if (index != _selectedIndex) {
      setState(() {
        _selectedIndex = index;
      });
      // Reset and restart animation when switching tab
      _animationController.reset();
      _animationController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context); // Get current theme (light/dark)
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      // This handles page switching with animation
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _pages[_selectedIndex]['page'], // Display current selected page
      ),

      // Modern bottom navigation bar UI
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.1),
              blurRadius: 20,
              offset: const Offset(0, -5), // Shadow on top of nav bar
            ),
          ],
        ),
        child: SafeArea(
          child: Container(
            height: 80, // Height of bottom bar
            padding: const EdgeInsets.symmetric(
              horizontal: ModernTheme.spaceM, // Horizontal spacing
              vertical: ModernTheme.spaceS,   // Vertical spacing
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_pages.length, (index) {
                final isSelected = index == _selectedIndex;
                final page = _pages[index];

                return Expanded(
                  child: GestureDetector(
                    onTap: () => _selectedPage(index), // On tap switch page
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      padding: const EdgeInsets.symmetric(
                        horizontal: ModernTheme.spaceS,
                        vertical: ModernTheme.spaceS,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? ModernTheme.primaryColor.withOpacity(0.1)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(ModernTheme.radiusMedium),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Icon with scale animation
                          AnimatedScale(
                            scale: isSelected ? 1.1 : 1.0,
                            duration: const Duration(milliseconds: 300),
                            child: _buildIcon(index, isSelected, page),
                          ),
                          const SizedBox(height: 4),
                          // Tab label with animated text style
                          AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 300),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              color: isSelected
                                  ? ModernTheme.primaryColor
                                  : theme.colorScheme.onSurface.withOpacity(0.6),
                            ),
                            child: Text(page['title']),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  // This builds the tab icon
  // If it's the cart tab, show a badge with number of items
  Widget _buildIcon(int index, bool isSelected, Map<String, dynamic> page) {
    if (index == 2) { // If it's the Cart tab
      return Consumer<CartProvider>(
        builder: (_, cartProvider, __) {
          final cartItemsCount = cartProvider.getCartItems.length;

          // Normal icon
          Widget iconWidget = Icon(
            isSelected ? page['activeIcon'] : page['icon'],
            color: isSelected
                ? ModernTheme.primaryColor
                : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            size: 24,
          );

          // If cart is not empty, show red badge with count
          if (cartItemsCount > 0) {
            return custom_badge.Badge(
              badgeStyle: custom_badge.BadgeStyle(
                badgeColor: ModernTheme.errorColor, // Red badge
                borderRadius: BorderRadius.circular(10),
                elevation: 0,
              ),
              position: custom_badge.BadgePosition.topEnd(top: -8, end: -8),
              badgeContent: Text(
                cartItemsCount > 99 ? '99+' : cartItemsCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              child: iconWidget,
            );
          }

          return iconWidget;
        },
      );
    }

    // For all other tabs (Home, Categories, Profile)
    return Icon(
      isSelected ? page['activeIcon'] : page['icon'],
      color: isSelected
          ? ModernTheme.primaryColor
          : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
      size: 24,
    );
  }
}
