// 📦 Import Firebase Firestore (used for Timestamp and document data)
import 'package:cloud_firestore/cloud_firestore.dart';

// 🧠 For ChangeNotifier (if needed later)
import 'package:flutter/material.dart';

// ✅ This model represents a single product (e.g., Apple, Milk, Bread)
class ProductModel with ChangeNotifier {
  // 🆔 Firestore document ID
  final String id;

  // 📛 Product title/name
  final String title;

  // 🖼️ Product image (Base64 or URL)
  final String imageUrl;

  // 🔗 Category info: ID & name
  final String categoryId;
  final String categoryName;

  // 📝 Short product description
  final String description;

  // 💵 Original price and sale price
  final double price;
  final double salePrice;

  // 🔖 Sale and unit status
  final bool isOnSale; // true if the product is discounted
  final bool isPiece;  // true if sold by piece (not weight)

  // 🔥 Optional nutrition info
  final String? calories;
  final String? nutrients;

  // 🕒 When the product was added to Firestore
  final Timestamp createdAt;

  // 🌟 Product rating
  final double averageRating; // 0.0 to 5.0
  final int totalReviews;     // number of people who rated

  // 🧱 Constructor to create a product manually or from Firebase
  ProductModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.categoryId,
    required this.categoryName,
    required this.description,
    required this.price,
    required this.salePrice,
    required this.isOnSale,
    required this.isPiece,
    this.calories,
    this.nutrients,
    required this.createdAt,
    this.averageRating = 0.0,
    this.totalReviews = 0,
  });

  // 🏭 Factory constructor to create product from Firebase Firestore
  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    // 🔧 Helper to convert value to String if it's not null
    String? _parseString(dynamic value) {
      if (value == null) return null;
      return value.toString();
    }

    return ProductModel(
      id: doc.id,
      title: data['title'] ?? 'Untitled Product',
      imageUrl: data['imageUrl'] ?? '',
      categoryId: data['categoryId'] ?? '',
      categoryName: data['categoryName'] ?? 'Uncategorized',
      description: data['description'] ?? 'No description available.',
      price: _parseDouble(data['price'], defaultValue: 0.0),
      salePrice: _parseDouble(data['salePrice'], defaultValue: 0.0),
      isOnSale: data['isOnSale'] ?? false,
      isPiece: data['isPiece'] ?? false,
      calories: _parseString(data['calories']),
      nutrients: _parseString(data['nutrients']),
      createdAt: data['createdAt'] ?? Timestamp.now(),
      averageRating: _parseDouble(data['averageRating'], defaultValue: 0.0),
      totalReviews: data['totalReviews'] ?? 0,
    );
  }

  // 🏭 Factory constructor for creating from local JSON (like shared preferences)
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] ?? '',
      title: json['title'] ?? 'Untitled Product',
      imageUrl: json['imageUrl'] ?? '',
      categoryId: json['categoryId'] ?? '',
      categoryName: json['categoryName'] ?? 'Uncategorized',
      description: json['description'] ?? 'No description available.',
      price: _parseDouble(json['price'], defaultValue: 0.0),
      salePrice: _parseDouble(json['salePrice'], defaultValue: 0.0),
      isOnSale: json['isOnSale'] ?? false,
      isPiece: json['isPiece'] ?? false,
      calories: json['calories'],
      nutrients: json['nutrients'],
      createdAt: json['createdAt'] != null 
          ? Timestamp.fromMillisecondsSinceEpoch(json['createdAt'])
          : Timestamp.now(),
      averageRating: _parseDouble(json['averageRating'], defaultValue: 0.0),
      totalReviews: json['totalReviews'] ?? 0,
    );
  }

  // 🔁 Convert product to JSON (used when saving to local storage)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'imageUrl': imageUrl,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'description': description,
      'price': price,
      'salePrice': salePrice,
      'isOnSale': isOnSale,
      'isPiece': isPiece,
      'calories': calories,
      'nutrients': nutrients,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'averageRating': averageRating,
      'totalReviews': totalReviews,
    };
  }

  // 🧮 Safe way to convert any value into double
  static double _parseDouble(dynamic value, {double defaultValue = 0.0}) {
    if (value == null) return defaultValue;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? defaultValue;
    return defaultValue;
  }
}
