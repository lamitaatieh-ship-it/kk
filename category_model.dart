// 📦 Import Firebase Firestore to handle Firestore data like Timestamp and DocumentSnapshot
import 'package:cloud_firestore/cloud_firestore.dart';

// 🖼️ Flutter widgets (mainly for ChangeNotifier, used for state management)
import 'package:flutter/material.dart';

// ✅ This model represents a product category in your app (like Fruits, Vegetables, etc.)
class CategoryModel with ChangeNotifier {
  // 🆔 The unique ID of this category (from Firestore document ID)
  final String id;

  // 📛 The name of the category (like "Fruits", "Meat", etc.)
  final String name;

  // 🖼️ A string containing the category image (base64 or URL)
  final String imageUrl;

  // 🕒 Timestamp of when the category was created (from Firebase)
  final Timestamp createdAt;

  // 🛠️ Constructor to create a CategoryModel object
  CategoryModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.createdAt,
  });

  // 🏭 Factory constructor to create a CategoryModel from Firestore document
  factory CategoryModel.fromJson(DocumentSnapshot doc) {
    // 🔄 Convert Firestore document to a Map
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    // 🧱 Build and return a CategoryModel using data from Firestore
    return CategoryModel(
      id: doc.id, // Use Firestore document ID as category ID
      name: data['name'] ?? 'Unknown Category', // Default if name is missing
      imageUrl: data['imageUrl'] ?? '',         // Default empty image if missing
      createdAt: data['createdAt'] ?? Timestamp.now(), // Default current time if missing
    );
  }
}
