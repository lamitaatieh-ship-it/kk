// 🧠 Firestore (for Timestamp and document snapshot)
import 'package:cloud_firestore/cloud_firestore.dart';

// 🌱 For ChangeNotifier if used later with Providers
import 'package:flutter/material.dart';

// ✅ This model represents ONE review made by a user for a product
class ReviewModel with ChangeNotifier {
  final String id;             // Review ID (Firestore document ID)
  final String productId;      // The product being reviewed
  final String userId;         // The user who wrote the review
  final String userName;       // Name of the user
  final String userEmail;      // Email of the user
  final int rating;            // 1 to 5 stars
  final String reviewText;     // Review comment
  final Timestamp createdAt;   // Date & time of the review

  // 🏗️ Constructor to create a ReviewModel manually
  ReviewModel({
    required this.id,
    required this.productId,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.rating,
    required this.reviewText,
    required this.createdAt,
  });

  // 🔁 Create ReviewModel from Firebase Firestore document
  factory ReviewModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return ReviewModel(
      id: doc.id, // Automatically use document ID from Firestore
      productId: data['productId'] ?? '',       // Fallback to empty if missing
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? 'Anonymous',
      userEmail: data['userEmail'] ?? '',
      rating: data['rating'] ?? 5,              // Default rating is 5
      reviewText: data['reviewText'] ?? '',
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }

  // 🔁 Create ReviewModel from JSON (used in local storage or APIs)
  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] ?? '',
      productId: json['productId'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? 'Anonymous',
      userEmail: json['userEmail'] ?? '',
      rating: json['rating'] ?? 5,
      reviewText: json['reviewText'] ?? '',
      createdAt: json['createdAt'] != null
          ? Timestamp.fromMillisecondsSinceEpoch(json['createdAt'])
          : Timestamp.now(),
    );
  }

  // 🔁 Convert this review into JSON (for saving locally like SharedPreferences)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'rating': rating,
      'reviewText': reviewText,
      'createdAt': createdAt.millisecondsSinceEpoch, // Save as number
    };
  }

  // 🔁 Convert this review into Map for saving into Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'productId': productId,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'rating': rating,
      'reviewText': reviewText,
      'createdAt': createdAt, // Firestore supports Timestamp directly
    };
  }
}
