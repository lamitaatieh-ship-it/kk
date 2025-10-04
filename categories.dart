// Importing necessary Flutter and app packages
import 'package:flutter/material.dart';
import 'package:grocery_app/models/category_model.dart'; // Model for category data
import 'package:grocery_app/providers/categories_provider.dart'; // Provider that gives us list of categories
import 'package:grocery_app/widgets/text_widget.dart'; // Custom text widget
import 'package:provider/provider.dart'; // Used to listen to providers
import '../inner_screens/cat_screen.dart'; // The screen that shows products of a selected category
import '../services/utils.dart'; // Utility functions like getting current theme color
import '../widgets/base64_image_widget.dart'; // Custom widget to show image from Base64 string

// This is the Categories screen
class CategoriesScreen extends StatelessWidget {
  static const routeName = "/CategoriesScreen"; // Route name to use for navigation

  const CategoriesScreen({Key? key}) : super(key: key); // Constructor

  @override
  Widget build(BuildContext context) {
    final utils = Utils(context); // Get utility functions like color
    Color color = utils.color; // Get main theme color
    final categoriesProvider = Provider.of<CategoriesProvider>(context); // Get the provider
    List<CategoryModel> categories = categoriesProvider.categories; // Get the list of categories

    return Scaffold(
      appBar: AppBar(
        elevation: 0, // No shadow
        backgroundColor: Theme.of(context).scaffoldBackgroundColor, // Match background color
        title: TextWidget( // Title for the screen
          text: 'Categories',
          color: color,
          textSize: 24,
          isTitle: true,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: categories.isEmpty // If there are no categories
            ? Center( // Show a message
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon( // Category icon
                      Icons.category_outlined,
                      size: 80,
                      color: Colors.grey.shade500,
                    ),
                    const SizedBox(height: 20),
                    TextWidget( // Show "No categories available"
                      text: 'No categories available',
                      color: color,
                      textSize: 20,
                    ),
                  ],
                ),
              )
            : GridView.builder( // If categories exist, show them in grid
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3, // 3 columns
                  childAspectRatio: 0.75, // Height/width ratio
                  crossAxisSpacing: 8, // Space between columns
                  mainAxisSpacing: 8, // Space between rows
                ),
                itemCount: categories.length, // How many items
                itemBuilder: (ctx, index) {
                  final category = categories[index]; // Get current category

                  return GestureDetector( // Make item clickable
                    onTap: () {
                      // When user taps, go to CategoryScreen with selected category data
                      Navigator.pushNamed(
                        context, 
                        CategoryScreen.routeName,
                        arguments: {
                          'categoryId': category.id,
                          'categoryName': category.name,
                        }
                      );
                    },
                    child: Container( // The card-like box around each category
                      margin: const EdgeInsets.symmetric(
                        horizontal: 5, vertical: 10),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: color.withOpacity(0.3), // Light border
                          width: 2,
                        ),
                      ),
                      child: Column( // Show image and name
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 7, // Image takes 70% height
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(8),
                                  topRight: Radius.circular(8),
                                ),
                              ),
                              child: ClipRRect( // Clip corners of image
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(8),
                                  topRight: Radius.circular(8),
                                ),
                                child: Base64ImageWidget( // Show image from base64 string
                                  base64String: category.imageUrl, // Image data
                                  fit: BoxFit.cover, // Fill the space
                                  placeholder: Container( // While loading
                                    color: Colors.grey.shade300,
                                    child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                  ),
                                  errorWidget: Container( // If image fails
                                    color: Colors.grey.shade200,
                                    child: Icon(Icons.image_not_supported, 
                                      color: Colors.grey.shade500,
                                      size: 30,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3, // Text takes 30% height
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              alignment: Alignment.center,
                              child: TextWidget( // Show category name
                                text: category.name,
                                color: color,
                                textSize: 14,
                                isTitle: true,
                                maxLines: 2,
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis, // If name too long
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
