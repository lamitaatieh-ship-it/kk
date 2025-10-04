import 'package:flutter/material.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:grocery_app/providers/viewed_prod_provider.dart';
import 'package:grocery_app/widgets/back_widget.dart';
import 'package:grocery_app/widgets/empty_screen.dart';
import 'package:provider/provider.dart';

import '../../services/global_methods.dart';
import '../../services/utils.dart';
import '../../widgets/text_widget.dart';
import 'viewed_widget.dart';
// This screen displays the user's recently viewed products
// It allows users to view, remove, or clear their recently viewed products
// It uses a simple list view to display items in reverse order (most recent first)

class ViewedRecentlyScreen extends StatefulWidget {
  static const routeName = '/ViewedRecentlyScreen';

  const ViewedRecentlyScreen({Key? key}) : super(key: key);

  @override
  _ViewedRecentlyScreenState createState() => _ViewedRecentlyScreenState();
}

class _ViewedRecentlyScreenState extends State<ViewedRecentlyScreen> {
  bool _isLoading = false;
  // This boolean is used to show a loading spinner when something is loading

  
  @override
  Widget build(BuildContext context) {// Build method is called to create the UI of the screen
    // Get the current theme color
    // This is used to style the UI and make it responsive
    Color color = Utils(context).color;
    final viewedProdProvider = Provider.of<ViewedProdProvider>(context);// Get the ViewedProdProvider to access recently viewed products
    // Get the list of viewed products and reverse it to show most recent first
    // This is done to display the most recently viewed products at the top of the list
    final viewedProdItemsList = viewedProdProvider.getViewedProdlistItems.values // Get the list of viewed products from the provider
        .where((item) => item != null) // Filter out any null items
        .map((item) => item!) // Ensure all items are non-null
        .toList()
        .reversed
        .toList();
    
    return Scaffold(
      appBar: AppBar(// AppBar at the top of the screen
        title: TextWidget(// Title of the AppBar
          // This widget is used to display the title of the screen
          text: 'Recently Viewed',
          color: color,
          textSize: 22.0,
          isTitle: true,
        ),
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: const BackWidget(),
        actions: [
          if (viewedProdItemsList.isNotEmpty) // Only show clear button if there are items
            IconButton(
              onPressed: () {
                GlobalMethods.warningDialog(
                  title: 'Clear History',
                  subtitle: 'Are you sure you want to clear your viewing history?',
                  fct: () {
                    setState(() {
                      _isLoading = true;
                    });
                    viewedProdProvider.clearHistory();
                    setState(() {
                      _isLoading = false;
                    });
                    Navigator.of(context).pop(); // Close the dialog
                  },
                  context: context,
                );
              },
              icon: Icon(
                IconlyBroken.delete,
                color: color,
              ),
            )
        ],
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : viewedProdItemsList.isEmpty 
              ? const EmptyScreen(// If there are no viewed products, show an empty screen
                  title: 'Your history is empty',
                  subtitle: 'No products have been viewed yet!',
                  buttonText: 'Shop now',
                  imagePath: 'assets/images/history.png',
                )
              : ListView.builder(
                  itemCount: viewedProdItemsList.length,
                  itemBuilder: (ctx, index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: ChangeNotifierProvider.value(
                        value: viewedProdItemsList[index],
                        child: const ViewedRecentlyWidget(),
                      ),
                    );
                  },
                ),
    );
  }
}
