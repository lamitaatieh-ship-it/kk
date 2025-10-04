// IMPORTS SECTION - These are the tools we need for this widget
import 'dart:convert'; // For converting data formats
import 'package:flutter/cupertino.dart'; // iOS-style widgets
import 'package:flutter/material.dart'; // Android-style widgets and basic Flutter
import 'package:flutter/services.dart'; // For text input formatting
import 'package:grocery_app/inner_screens/product_details.dart'; // Product details page
import 'package:grocery_app/models/cart_model.dart'; // Cart data structure
import 'package:grocery_app/providers/products_provider.dart'; // Manages all products
import 'package:grocery_app/widgets/heart_btn.dart'; // Favorite/wishlist button
import 'package:grocery_app/widgets/text_widget.dart'; // Custom text styling
import 'package:provider/provider.dart'; // State management
import 'package:flutter_iconly/flutter_iconly.dart'; // Icon pack

// More imports for other features
import '../../inner_screens/on_sale_screen.dart'; // Sale items screen
import '../../models/products_model.dart'; // Product data structure
import '../../providers/cart_provider.dart'; // Manages cart operations
import '../../providers/wishlist_provider.dart'; // Manages favorite items
import '../../services/global_methods.dart'; // Helper functions
import '../../services/utils.dart'; // Utility functions
import '../../widgets/base64_image_widget.dart'; // For displaying images

// CART WIDGET CLASS - This shows ONE item in the shopping cart
// Think of this as a single row in your shopping cart list
class CartWidget extends StatefulWidget {
  // Constructor - receives the quantity (q) when created
  const CartWidget({Key? key, required this.q}) : super(key: key);
  
  // This stores the quantity of this item
  final int q;
  
  @override
  State<CartWidget> createState() => _CartWidgetState();
}

// STATE CLASS - This manages the widget's changing data
class _CartWidgetState extends State<CartWidget> {
  // TEXT CONTROLLER - This manages the quantity input field
  // It's like a manager for the text box where users type quantity
  final _quantityTextController = TextEditingController();
  
  // INIT STATE - Runs once when widget is first created
  // Like setting up your workspace before starting work
  @override
  void initState() {
    // SET INITIAL QUANTITY
    // Put the quantity number into the text field
    _quantityTextController.text = widget.q.toString();
    super.initState();
  }

  // DISPOSE - Cleanup when widget is removed
  // Like cleaning up your workspace after work
  @override
  void dispose() {
    // CLEAN UP TEXT CONTROLLER
    // This prevents memory leaks (wasted phone memory)
    _quantityTextController.dispose();
    super.dispose();
  }

  // BUILD METHOD - This creates the visual appearance
  // This is called every time the widget needs to update
  @override
  Widget build(BuildContext context) {
    // GET THEME COLOR AND SCREEN SIZE
    final Color color = Utils(context).color; // Text color based on theme
    Size size = Utils(context).getScreenSize; // Screen dimensions
    
    // GET DATA PROVIDERS
    final productProvider = Provider.of<ProductsProvider>(context); // All products
    final cartModel = Provider.of<CartModel>(context); // This cart item's data
    
    // FIND THE PRODUCT DETAILS
    // We need to get full product info using the product ID
    ProductModel? getCurrProduct;
    try {
      // TRY TO FIND THE PRODUCT
      getCurrProduct = productProvider.findProdById(cartModel.productId);
    } catch (e) {
      // IF PRODUCT NOT FOUND, SHOW ERROR MESSAGE
      return const ListTile(
        title: Text("Product no longer available"),
      );
    }
    
    // DOUBLE CHECK PRODUCT EXISTS
    if (getCurrProduct == null) {
      return const ListTile(
        title: Text("Product not found"),
      );
    }
    
    // CALCULATE PRICE TO USE
    // If product is on sale, use sale price. Otherwise, use regular price
    double usedPrice = getCurrProduct.isOnSale
        ? getCurrProduct.salePrice  // Sale price
        : getCurrProduct.price;      // Regular price
        
    // GET MORE PROVIDERS
    final cartProvider = Provider.of<CartProvider>(context);
    final wishlistProvider = Provider.of<WishlistProvider>(context);
    
    // CHECK IF ITEM IS IN WISHLIST (favorites)
    bool? _isInWishlist =
        wishlistProvider.getWishlistItems.containsKey(getCurrProduct.id);
        
    // BUILD THE CART ITEM UI
    return GestureDetector(
      // WHEN USER TAPS THE ITEM
      onTap: () {
        // GO TO PRODUCT DETAILS PAGE
        Navigator.pushNamed(context, ProductDetails.routeName,
            arguments: cartModel.productId); // Pass product ID to details page
      },
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(3.0),
              child: Container(
                // ITEM CONTAINER STYLING
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor.withOpacity(0.3), // Semi-transparent background
                  borderRadius: BorderRadius.circular(12), // Rounded corners
                ),
                child: Row(
                  children: [
                    // PRODUCT IMAGE SECTION
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12.0), // Round image corners
                      child: SizedBox(
                        height: size.width * 0.25, // 25% of screen width
                        width: size.width * 0.25,  // Square image
                        child: Base64ImageWidget(
                          base64String: getCurrProduct.imageUrl, // Image data
                          fit: BoxFit.contain, // Show full image
                          // LOADING PLACEHOLDER
                          placeholder: Container(
                            color: Colors.grey.shade300,
                            child: Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                          ),
                          // ERROR PLACEHOLDER
                          errorWidget: Container(
                            color: Colors.grey.shade200,
                            child: Icon(
                              Icons.image_not_supported,
                              color: Colors.grey.shade400,
                              size: 30,
                            ),
                          ),
                        ),
                      ),
                    ),
                    
                    // PRODUCT INFO SECTION
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // PRODUCT NAME
                        TextWidget(
                          text: getCurrProduct.title,
                          color: color,
                          textSize: 20,
                          isTitle: true, // Bold text
                        ),
                        const SizedBox(
                          height: 16.0, // Space below title
                        ),
                        
                        // QUANTITY CONTROLS SECTION
                        SizedBox(
                          width: size.width * 0.3, // 30% of screen width
                          child: Row(
                            children: [
                              // MINUS BUTTON
                              _quantityController(
                                fct: () {
                                  // DON'T GO BELOW 1
                                  if (_quantityTextController.text == '1') {
                                    return; // Stop here
                                  } else {
                                    // REDUCE QUANTITY BY 1
                                    cartProvider.reduceQuantityByOne(
                                        cartModel.productId);
                                    // UPDATE TEXT FIELD
                                    setState(() {
                                      _quantityTextController.text = (int.parse(
                                                  _quantityTextController
                                                      .text) -
                                              1)
                                          .toString();
                                    });
                                  }
                                },
                                color: Colors.red, // Red minus button
                                icon: CupertinoIcons.minus,
                              ),
                              
                              // QUANTITY INPUT FIELD
                              Flexible(
                                flex: 1,
                                child: TextField(
                                  controller: _quantityTextController,
                                  keyboardType: TextInputType.number, // Number keyboard
                                  maxLines: 1, // Single line
                                  decoration: const InputDecoration(
                                    focusedBorder: UnderlineInputBorder(
                                      borderSide: BorderSide(),
                                    ),
                                  ),
                                  // ONLY ALLOW NUMBERS
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                      RegExp('[0-9]'), // Only 0-9 allowed
                                    ),
                                  ],
                                  // WHEN USER TYPES
                                  onChanged: (v) {
                                    setState(() {
                                      // IF EMPTY, SET TO 1
                                      if (v.isEmpty) {
                                        _quantityTextController.text = '1';
                                      } else {
                                        return; // Accept the input
                                      }
                                    });
                                  },
                                ),
                              ),
                              
                              // PLUS BUTTON
                              _quantityController(
                                fct: () {
                                  // INCREASE QUANTITY BY 1
                                  cartProvider.increaseQuantityByOne(
                                      cartModel.productId);
                                  // UPDATE TEXT FIELD
                                  setState(() {
                                    _quantityTextController.text = (int.parse(
                                                _quantityTextController.text) +
                                            1)
                                        .toString();
                                  });
                                },
                                color: Colors.green, // Green plus button
                                icon: CupertinoIcons.plus,
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                    
                    const Spacer(), // Push next section to the right
                    
                    // RIGHT SIDE CONTROLS
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Column(
                        children: [
                          // DELETE BUTTON
                          InkWell(
                            onTap: () async {
                              // SHOW CONFIRMATION DIALOG
                              bool? confirmDelete = await showDialog<bool>(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: const Text('Confirm Deletion'),
                                    content: const Text('Are you sure you want to remove this item from your cart?'),
                                    actions: <Widget>[
                                      // CANCEL BUTTON
                                      TextButton(
                                        child: const Text('Cancel'),
                                        onPressed: () {
                                          Navigator.of(context).pop(false); // Return false
                                        },
                                      ),
                                      // CONFIRM REMOVE BUTTON
                                      TextButton(
                                        style: TextButton.styleFrom(foregroundColor: Colors.red),
                                        child: const Text('Remove'),
                                        onPressed: () {
                                          Navigator.of(context).pop(true); // Return true
                                        },
                                      ),
                                    ],
                                  );
                                },
                              );

                              // IF USER CONFIRMED DELETION
                              if (confirmDelete == true) {
                                // GET PROVIDERS WITHOUT REBUILDING
                                final cartProvider = Provider.of<CartProvider>(context, listen: false);
                                final cartModel = Provider.of<CartModel>(context, listen: false);

                                try {
                                  // REMOVE ITEM FROM CART
                                  await cartProvider.removeOneItem(cartModel.productId);
                                  // SHOW SUCCESS MESSAGE
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Item removed from cart'), 
                                      duration: Duration(seconds: 1)
                                    ),
                                  );
                                } catch (error) {
                                  // SHOW ERROR IF SOMETHING GOES WRONG
                                  GlobalMethods.errorDialog(
                                    subtitle: error.toString(), 
                                    context: context
                                  );
                                }
                              }
                            },
                            child: Icon(
                              IconlyLight.delete,
                              color: Colors.red,
                              size: 22,
                            ),
                          ),
                          
                          const SizedBox(
                            height: 5, // Space between buttons
                          ),
                          
                          // WISHLIST (HEART) BUTTON
                          HeartBTN(
                            productId: getCurrProduct.id,
                            isInWishlist: _isInWishlist,
                          ),
                          
                          // TOTAL PRICE FOR THIS ITEM
                          TextWidget(
                            text:
                                '\$${(usedPrice * int.parse(_quantityTextController.text)).toStringAsFixed(2)}',
                            color: color,
                            textSize: 18,
                            maxLines: 1,
                          )
                        ],
                      ),
                    ),
                    const SizedBox(
                      width: 5, // Right padding
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // QUANTITY CONTROLLER WIDGET - Creates the plus/minus buttons
  // This is a helper method to avoid repeating code
  Widget _quantityController({
    required Function fct, // What happens when button is pressed
    required IconData icon, // Which icon to show (plus or minus)
    required Color color, // Button color
  }) {
    return Flexible(
      flex: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Material(
          color: color, // Button background color
          borderRadius: BorderRadius.circular(12), // Rounded corners
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              fct(); // Call the function passed in
            },
            child: Padding(
              padding: const EdgeInsets.all(6.0),
              child: Icon(
                icon, // Plus or minus icon
                color: Colors.white, // White icon
                size: 20,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// SUMMARY OF WHAT THIS WIDGET DOES:
// 1. Shows one item in the shopping cart
// 2. Displays product image, name, and price
// 3. Allows changing quantity with plus/minus buttons
// 4. Shows total price (unit price × quantity)
// 5. Has delete button with confirmation dialog
// 6. Has heart button to add/remove from wishlist
// 7. Tapping the item goes to product details page
// 8. Handles errors if product no longer exists
// 9. Updates cart in real-time using Provider

// KEY CONCEPTS FOR INTERVIEWS:
// - Widget Composition: Building complex UI from smaller widgets
// - State Management: Using Provider to sync data
// - User Input: Text controller for quantity field
// - Error Handling: Try-catch for missing products
// - User Experience: Confirmation dialogs before delete
// - Navigation: Pushing to detail page on tap
// - Responsive Design: Using screen size percentages
// - Input Validation: Only allowing numbers in quantity field