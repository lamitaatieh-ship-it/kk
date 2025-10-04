// Import necessary packages
import 'package:badges/badges.dart' as custom_badge; // For cart badge icon
import 'package:flutter/material.dart'; // Flutter UI toolkit
import 'package:flutter_iconly/flutter_iconly.dart'; // Icon package for clean icons
import 'package:grocery_app/screens/categories.dart'; // Categories page
import 'package:grocery_app/screens/home_screen.dart'; // Home page
import 'package:grocery_app/screens/user.dart'; // Profile page
import 'package:grocery_app/widgets/text_widget.dart'; // Custom text widget
import 'package:provider/provider.dart'; // For managing state

import '../providers/dark_theme_provider.dart'; // Theme provider
import '../providers/cart_provider.dart'; // Cart provider
import 'cart/cart_screen.dart'; // Cart page

// This is the main class for the bottom navigation bar screen
class BottomBarScreen extends StatefulWidget {
  const BottomBarScreen({Key? key}) : super(key: key);

  @override
  State<BottomBarScreen> createState() => _BottomBarScreenState();
}

class _BottomBarScreenState extends State<BottomBarScreen> with TickerProviderStateMixin {
  int _selectedIndex = 0; // Index to keep track of which tab is selected

  late AnimationController _animationController; // Animation controller for effects
  late Animation<double> _animation; // Actual animation

  // List of all pages that will be shown in bottom navigation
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

    // Create the animation controller for smooth transitions
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    // Add curved animation to make it smooth
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    // Start the animation on screen load
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose(); // Always dispose animation controllers
    super.dispose();
  }

  // Function to change the page when user taps a tab
  void _selectedPage(int index) {
    if (index != _selectedIndex) {
      setState(() {
        _selectedIndex = index;
      });

      // Restart animation
      _animationController.reset();
      _animationController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeState = Provider.of<DarkThemeProvider>(context); // For dark/light mode
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _pages[_selectedIndex]['page'], // Show selected page
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.1),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Container(
            height: 80,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_pages.length, (index) {
                final isSelected = index == _selectedIndex; // Check if this tab is selected
                final page = _pages[index];

                return Expanded(
                  child: GestureDetector(
                    onTap: () => _selectedPage(index), // When tapped, change page
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? theme.primaryColor.withOpacity(0.1) // Highlight selected tab
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                        border: isSelected
                            ? Border.all(
                                color: theme.primaryColor.withOpacity(0.2),
                                width: 1,
                              )
                            : null,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Icon animation (scales slightly if selected)
                          AnimatedScale(
                            scale: isSelected ? 1.1 : 1.0,
                            duration: const Duration(milliseconds: 300),
                            child: _buildIcon(index, isSelected, page, theme),
                          ),
                          const SizedBox(height: 4),
                          // Text label for each tab
                          AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 300),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              color: isSelected
                                  ? theme.primaryColor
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

  // Function to build the icon widget for each tab
  Widget _buildIcon(int index, bool isSelected, Map<String, dynamic> page, ThemeData theme) {
    // Special handling for Cart tab to show badge
    if (index == 2) {
      return Consumer<CartProvider>(
        builder: (_, cartProvider, __) {
          final cartItemsCount = cartProvider.getCartItems.length;

          // Icon to show (either active or normal)
          Widget iconWidget = Icon(
            isSelected ? page['activeIcon'] : page['icon'],
            color: isSelected
                ? theme.primaryColor
                : theme.colorScheme.onSurface.withOpacity(0.6),
            size: 24,
          );

          // If cart has items, show a red badge with count
          if (cartItemsCount > 0) {
            return custom_badge.Badge(
              badgeStyle: custom_badge.BadgeStyle(
                badgeColor: Colors.red.shade600,
                borderRadius: BorderRadius.circular(12),
                elevation: 0,
                padding: const EdgeInsets.all(4),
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

          return iconWidget; // Return icon without badge if cart is empty
        },
      );
    }

    // For other tabs, return normal icon
    return Icon(
      isSelected ? page['activeIcon'] : page['icon'],
      color: isSelected
          ? theme.primaryColor
          : theme.colorScheme.onSurface.withOpacity(0.6),
      size: 24,
    );
  }
}
