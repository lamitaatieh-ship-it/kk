// 🧠 Firebase Firestore (used to fetch category data)
import 'package:cloud_firestore/cloud_firestore.dart';

// 🧠 Flutter state management (used with Provider)
import 'package:flutter/material.dart';

// 📦 Your model that defines what each category looks like
import 'package:grocery_app/models/category_model.dart';

// ✅ This provider manages the list of categories (like Fruits, Meat, etc.)
class CategoriesProvider with ChangeNotifier {
  // 🗃️ Private list to store all category data
  List<CategoryModel> _categories = [];

  // 🔓 Public getter to access the categories list
  List<CategoryModel> get categories => _categories;

  // 🔁 Fetch all categories from Firestore
  Future<void> fetchCategories() async {
    try {
      await FirebaseFirestore.instance
          .collection('categories')        // 🔍 Connect to 'categories' collection in Firebase
          .orderBy('name')                 // (Optional) Sort categories alphabetically
          .get()
          .then((QuerySnapshot categoriesSnapshot) {
        _categories = []; // 🧹 Clear the old list before adding new

        // 🧱 Loop through each document (category) from Firebase
        for (var element in categoriesSnapshot.docs) {
          try {
            // Convert Firebase document to a CategoryModel using fromJson()
            _categories.add(CategoryModel.fromJson(element));
          } catch (e) {
            print("❌ Error parsing category ${element.id}: $e");
            // If any category is broken or missing data, skip it
          }
        }

        print("✅ Fetched ${_categories.length} categories.");
        notifyListeners(); // 👂 Notify the UI to rebuild with new data
      });
    } catch (error) {
      print("❌ Error fetching categories: $error");

      // 🧹 If something goes wrong, reset the list
      _categories = [];
      notifyListeners();
    }
  }
}
