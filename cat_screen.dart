//  Importing packages needed for UI, icons, providers, and custom widgets
import 'package:flutter/material.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:grocery_app/consts/contss.dart';
import 'package:grocery_app/models/products_model.dart';
import 'package:grocery_app/providers/products_provider.dart';
import 'package:provider/provider.dart';

import '../services/utils.dart';
import '../widgets/back_widget.dart';
import '../widgets/empty_products_widget.dart';
import '../widgets/feed_items.dart';
import '../widgets/text_widget.dart';
import '../widgets/base64_image_widget.dart';
import '../services/global_methods.dart';

//  This is the screen where we show all products that belong to a specific category
class CategoryScreen extends StatefulWidget {
  static const routeName = "/CategoryScreenState"; // Used for navigation to this screen

  const CategoryScreen({Key? key}) : super(key: key);

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

// The real logic of this screen is inside this class
class _CategoryScreenState extends State<CategoryScreen> {
  // This is the controller that lets us control what’s typed in the search bar (if needed later)
  final TextEditingController? _searchTextController = TextEditingController();

  // Controls focus for search input (helps with keyboard behavior)
  final FocusNode _searchTextFocusNode = FocusNode();

  // Stores the list of products shown if we use search
  List<ProductModel> listProdcutSearch = [];

  // These two variables will hold the selected category ID and name
  late String categoryId;
  late String categoryName;

  //  This boolean is used to show loading spinner while fetching data
  bool _isLoading = true;

  //  This runs when the screen is loaded and dependencies change (like arguments)
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_isLoading) {
      // 🧾 Getting the arguments (categoryId and categoryName) sent when opening this screen
      final args = ModalRoute.of(context)!.settings.arguments;

      if (args is Map<String, dynamic>) {
        categoryId = args['categoryId'] as String? ?? '';
        categoryName = args['categoryName'] as String? ?? 'Category';
        print("Received categoryId: $categoryId, categoryName: $categoryName");

        if (categoryId.isNotEmpty) {
          _fetchCategoryProducts(); // Fetch products from Firebase for this category
        } else {
          //  If ID is empty, stop loading and show error
          print("Error: Category ID is empty.");
          setState(() {
            _isLoading = false;
          });
        }
      } else {
        //  Error if wrong data was passed
        print("Error: Invalid arguments passed to CategoryScreen.");
        categoryName = "Error";
        categoryId = "";
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  //  This method gets products for the given category from Firebase using Provider
  Future<void> _fetchCategoryProducts() async {
    setState(() {
      _isLoading = true; // Show loading spinner
    });

    try {
      await Provider.of<ProductsProvider>(context, listen: false)
          .fetchProductsByCategory(categoryId); // 🛒 Ask ProductsProvider to get products
    } catch (error) {
      //  If there’s an error, show a dialog and print the message
      print("Error fetching products for category $categoryId: $error");
      if (mounted) {
        GlobalMethods.errorDialog(
          subtitle: "Could not load products: $error",
          context: context,
        );
      }
    } finally {
      //  Stop spinner after loading or failing
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  //  When screen is closed, we clean memory (important for performance)
  @override
  void dispose() {
    _searchTextController!.dispose();
    _searchTextFocusNode.dispose();
    super.dispose();
  }

  //  The UI part of the screen
  @override
  Widget build(BuildContext context) {
    final Color color = Utils(context).color; //  Change color based on light/dark theme
    Size size = Utils(context).getScreenSize; //  Get the screen size for responsive UI
    final productsProvider = Provider.of<ProductsProvider>(context); // 🔌 Connect to the product provider
    List<ProductModel> productsByCategory = productsProvider.getProducts; // 🧺 Get products from provider

    return Scaffold(
      appBar: AppBar(
        leading: const BackWidget(), //  Custom back button
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        centerTitle: true,
        title: TextWidget(
          text: categoryName, //  Show the name of the selected category
          color: color,
          textSize: 20.0,
          isTitle: true,
        ),
      ),

      // 🔄 Main body: if loading, show spinner. Else, show product list or "no products"
      body: _isLoading
          ? const Center(child: CircularProgressIndicator()) // Show loading spinner
          : LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: productsByCategory.isEmpty
                      ? ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20.0),
                              child: EmptyProdWidget(
                                text: 'No products found for this category', // Show this if list is empty
                              ),
                            ),
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: GridView.builder(
                            shrinkWrap: true, // Let GridView be as tall as needed
                            physics: const NeverScrollableScrollPhysics(), // Don't scroll separately
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: MediaQuery.of(context).size.width > 1200 ? 4 :
                                               (MediaQuery.of(context).size.width > 800 ? 3 : 2), // Responsive columns
                              childAspectRatio: MediaQuery.of(context).size.width > 800 ? 1.2 : 0.8,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                            ),
                            itemCount: productsByCategory.length, // Number of items in the grid
                            itemBuilder: (ctx, index) {
                              return ChangeNotifierProvider.value(
                                value: productsByCategory[index], // Send the product data to the widget
                                child: const FeedsWidget(), //  Custom widget that shows product info
                              );
                            },
                          ),
                        ),
                );
              },
            ),
    );
  }
}
