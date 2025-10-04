// Import for state management and notifying UI about changes
import 'package:flutter/cupertino.dart';

// ✅ This is a model (blueprint) for items in the cart.
// ✅ It uses ChangeNotifier so it can notify the UI when something changes (optional in this case).
class CartModel with ChangeNotifier {
  // 🆔 id: A unique ID for this cart item (not the product ID!)
  final String id;

  // 🛒 productId: The actual ID of the product from the database
  final String productId;

  // 🔢 quantity: How many of this product the user added to the cart
  final int quantity;

  // 📦 Constructor to create a CartModel object
  CartModel({
    required this.id,          // e.g. "cartItem123"
    required this.productId,   // e.g. "product456"
    required this.quantity,    // e.g. 2 items of this product
  });
}
