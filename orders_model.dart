// 📦 Import Firestore to use Timestamp
import 'package:cloud_firestore/cloud_firestore.dart';

// 🌱 Not required here, but included in case ChangeNotifier is needed later
import 'package:flutter/cupertino.dart';

// ✅ This model represents a single order placed by a user
class OrderModel {
  // 🔢 Unique ID for the order (from Firestore)
  final String orderId;

  // 👤 The ID of the user who placed the order
  final String userId;

  // 🛒 The ID of the product ordered
  final String productId;

  // 📛 User's name (stored in the order)
  final String userName;

  // 💰 Price of the product (can be double, int, or string)
  final dynamic price;

  // 🖼️ Image of the product
  final String imageUrl;

  // 🔢 Quantity ordered (can be int or string)
  final dynamic quantity;

  // 🕒 Date and time the order was placed
  final Timestamp orderDate;

  // 📦 Order status (like "Processing", "Delivered", etc.)
  final String status;

  // 🏗️ Constructor to create an order object
  OrderModel({
    required this.orderId,
    required this.userId,
    required this.productId,
    required this.userName,
    required this.price,
    required this.imageUrl,
    required this.quantity,
    required this.orderDate,
    required this.status,
  });

  // 🔁 Convert dynamic price to double safely
  double get priceAsDouble {
    if (price is double) return price;
    if (price is int) return price.toDouble();
    if (price is String) return double.tryParse(price) ?? 0.0;
    return 0.0;
  }

  // 🔁 Convert dynamic quantity to int safely
  int get quantityAsInt {
    if (quantity is int) return quantity;
    if (quantity is String) return int.tryParse(quantity) ?? 1;
    return 1;
  }
}
