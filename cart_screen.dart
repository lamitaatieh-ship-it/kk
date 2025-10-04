// IMPORTS SECTION - These are like tools we need to use in our app
// Think of imports like borrowing tools from a toolbox
import 'package:cloud_firestore/cloud_firestore.dart'; // This lets us save data online (like Google Sheets)
import 'package:firebase_auth/firebase_auth.dart'; // This helps users login and logout
import 'package:flutter/material.dart'; // This gives us buttons, text, and other UI parts
import 'package:flutter_iconly/flutter_iconly.dart'; // This gives us pretty icons
import 'package:fluttertoast/fluttertoast.dart'; // This shows small popup messages
import 'package:grocery_app/consts/firebase_consts.dart'; // Our app's Firebase settings
import 'package:grocery_app/screens/cart/cart_widget.dart'; // Widget that shows one cart item
import 'package:grocery_app/widgets/text_widget.dart'; // Custom text style widget
import 'package:provider/provider.dart'; // This helps share data between screens
import 'package:uuid/uuid.dart'; // This creates unique IDs (like a unique serial number)
import 'package:shared_preferences/shared_preferences.dart'; // This saves data on your phone
import 'dart:convert'; // This converts data to/from JSON (a data format)

// More imports for other parts of our app
import '../../providers/cart_provider.dart'; // Manages all cart data
import '../../providers/orders_provider.dart'; // Manages order history
import '../../providers/products_provider.dart'; // Manages product list
import '../../services/global_methods.dart'; // Helper functions we use everywhere
import '../../services/utils.dart'; // Utility functions (helpers)
import '../../widgets/empty_screen.dart'; // Shows when cart is empty
import '../../providers/meal_suggestions_provider.dart'; // AI meal suggestions
import '../../models/products_model.dart'; // Product data structure

// MAIN CART SCREEN CLASS
// This is like the blueprint for our shopping cart page
class CartScreen extends StatefulWidget {
  // Constructor - this runs when screen is created
  const CartScreen({Key? key}) : super(key: key);

  @override
  State<CartScreen> createState() => _CartScreenState();
}

// STATE CLASS - This is where all the magic happens
// State = the current condition of our screen (what user sees)
class _CartScreenState extends State<CartScreen> with TickerProviderStateMixin {
  // VARIABLES - These store information about our screen
  
  // Is the AI currently thinking of meal suggestions?
  bool _isMealSuggestionsLoading = false;
  
  // Should we show the meal suggestions section?
  bool _showMealSuggestions = false;
  
  // Is the suggestions section minimized (made small)?
  bool _isSuggestionsMinimized = false;
  
  // Which recipe descriptions are expanded (showing full text)?
  // Map is like a dictionary: recipe name -> is it expanded?
  Map<String, bool> _expandedDescriptions = {};
  
  // Animation controller - makes things move smoothly
  late AnimationController _animationController;
  
  // Animation for height - makes sections expand/collapse smoothly
  late Animation<double> _heightAnimation;
  
  // INIT STATE - This runs ONCE when screen first opens
  // Like turning on the lights when you enter a room
  @override
  void initState() {
    super.initState();
    
    // SET UP ANIMATIONS
    // Create animation that takes 300 milliseconds (0.3 seconds)
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this, // This syncs animation with screen refresh rate
    );
    
    // Create smooth animation from 0 (hidden) to 1 (fully shown)
    _heightAnimation = Tween<double>(
      begin: 0.0, // Start height (completely hidden)
      end: 1.0,   // End height (fully visible)
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut, // Smooth acceleration and deceleration
    ));
    
    // LOAD ANY SAVED MEAL SUGGESTIONS
    // Check if user had suggestions from last time they used the app
    _loadSavedSuggestions();
  }
  
  // DISPOSE - Cleanup when leaving screen
  // Like turning off lights when leaving a room
  @override
  void dispose() {
    _animationController.dispose(); // Stop and cleanup animation
    super.dispose();
  }
  
  // LOAD SAVED SUGGESTIONS - Get suggestions saved from last time
  // This is like checking your fridge for leftovers
  Future<void> _loadSavedSuggestions() async {
    try {
      // GET PHONE'S LOCAL STORAGE
      // SharedPreferences is like a small notebook on your phone
      final prefs = await SharedPreferences.getInstance();
      
      // TRY TO GET SAVED SUGGESTIONS
      // Look for 'meal_suggestions' in the notebook
      final savedSuggestions = prefs.getString('meal_suggestions');
      
      // CHECK IF SUGGESTIONS WERE MINIMIZED LAST TIME
      final isMinimized = prefs.getBool('suggestions_minimized') ?? false;
      
      // IF WE FOUND SAVED SUGGESTIONS
      if (savedSuggestions != null) {
        // GET THE MEAL SUGGESTIONS MANAGER
        final mealSuggestionsProvider = Provider.of<MealSuggestionsProvider>(context, listen: false);
        
        // CONVERT JSON TEXT BACK TO DATA
        // JSON is like a special format for saving data as text
        final suggestionsData = jsonDecode(savedSuggestions) as List;
        
        // RESTORE SUGGESTIONS TO THE APP
        mealSuggestionsProvider.restoreSuggestions(suggestionsData);
        
        // UPDATE SCREEN TO SHOW SUGGESTIONS
        setState(() {
          _showMealSuggestions = true;
          _isSuggestionsMinimized = isMinimized;
        });
        
        // IF NOT MINIMIZED, ANIMATE IT OPEN
        if (!isMinimized) {
          _animationController.forward(); // Play animation forward
        }
      }
    } catch (e) {
      // IF SOMETHING GOES WRONG, PRINT ERROR
      print('Error loading saved suggestions: $e');
    }
  }
  
  // SAVE SUGGESTIONS - Save current suggestions to phone
  // This is like putting leftovers in the fridge
  Future<void> _saveSuggestions() async {
    try {
      // GET PHONE'S LOCAL STORAGE
      final prefs = await SharedPreferences.getInstance();
      
      // GET CURRENT SUGGESTIONS
      final mealSuggestionsProvider = Provider.of<MealSuggestionsProvider>(context, listen: false);
      
      // IF WE HAVE SUGGESTIONS TO SAVE
      if (mealSuggestionsProvider.suggestions.isNotEmpty) {
        // CONVERT SUGGESTIONS TO JSON TEXT
        // This turns our data into text that can be saved
        final suggestionsJson = jsonEncode(
          mealSuggestionsProvider.suggestions.map((s) => s.toJson()).toList()
        );
        
        // SAVE TO PHONE
        await prefs.setString('meal_suggestions', suggestionsJson);
        
        // ALSO SAVE WHETHER IT'S MINIMIZED
        await prefs.setBool('suggestions_minimized', _isSuggestionsMinimized);
      }
    } catch (e) {
      print('Error saving suggestions: $e');
    }
  }
  
  // CLEAR SAVED SUGGESTIONS - Delete saved suggestions
  // This is like throwing away the leftovers
  Future<void> _clearSavedSuggestions() async {
    try {
      // GET PHONE'S LOCAL STORAGE
      final prefs = await SharedPreferences.getInstance();
      
      // DELETE SAVED DATA
      await prefs.remove('meal_suggestions');
      await prefs.remove('suggestions_minimized');
    } catch (e) {
      print('Error clearing saved suggestions: $e');
    }
  }
  
  // TOGGLE MINIMIZE - Make suggestions section small or big
  // Like folding/unfolding a piece of paper
  void _toggleMinimize() {
    // FLIP THE STATE (if minimized, expand; if expanded, minimize)
    setState(() {
      _isSuggestionsMinimized = !_isSuggestionsMinimized;
    });
    
    // ANIMATE THE CHANGE
    if (_isSuggestionsMinimized) {
      _animationController.reverse(); // Collapse animation
    } else {
      _animationController.forward(); // Expand animation
    }
    
    // SAVE THE NEW STATE
    _saveSuggestions();
  }
  
  // GENERATE MEAL SUGGESTIONS - Ask AI for recipe ideas
  // This is like asking a chef what you can cook with your ingredients
  Future<void> _generateMealSuggestions() async {
    // GET ALL THE PROVIDERS (data managers)
    final productsProvider = Provider.of<ProductsProvider>(context, listen: false);
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final mealSuggestionsProvider = Provider.of<MealSuggestionsProvider>(context, listen: false);
    
    // CHECK IF CART IS EMPTY
    if (cartProvider.getCartItems.isEmpty) {
      // SHOW MESSAGE TO USER
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add items to your cart to get recipe suggestions'),
          duration: Duration(seconds: 2),
        ),
      );
      return; // Stop here, don't generate suggestions
    }
    
    // START LOADING (show spinner)
    setState(() {
      _isMealSuggestionsLoading = true; // Show loading spinner
      _showMealSuggestions = true; // Show suggestions section
      _isSuggestionsMinimized = false; // Make sure it's expanded
    });
    
    // ANIMATE SECTION OPENING
    _animationController.forward();
    
    // GET ALL PRODUCTS FROM THE STORE
    List<ProductModel> allProducts = [];
    for (var product in productsProvider.getProducts) {
      if (product is ProductModel) {
        allProducts.add(product);
      }
    }
    
    // ASK AI TO GENERATE SUGGESTIONS
    // This sends cart items to AI and gets recipe ideas back
    await mealSuggestionsProvider.generateSuggestions(
      allProducts: allProducts,
      cartItems: cartProvider.getCartItems,
      productsProvider: productsProvider,
    );
    
    // STOP LOADING
    setState(() {
      _isMealSuggestionsLoading = false;
    });
    
    // SAVE THE NEW SUGGESTIONS
    _saveSuggestions();
  }
  
  // CLOSE SUGGESTIONS - Remove suggestions completely
  // Like closing a recipe book
  void _closeSuggestions() {
    // HIDE SUGGESTIONS
    setState(() {
      _showMealSuggestions = false;
      _isSuggestionsMinimized = false;
    });
    
    // RESET ANIMATION
    _animationController.reset();
    
    // CLEAR FROM MEMORY AND STORAGE
    final mealSuggestionsProvider = Provider.of<MealSuggestionsProvider>(context, listen: false);
    mealSuggestionsProvider.clearSuggestions();
    _clearSavedSuggestions();
  }

  // BUILD METHOD - This creates what you see on screen
  // Like painting a picture of the cart
  @override
  Widget build(BuildContext context) {
    // GET THEME COLORS AND SCREEN SIZE
    final Color color = Utils(context).color;
    Size size = Utils(context).getScreenSize;
    
    // GET DATA PROVIDERS
    final cartProvider = Provider.of<CartProvider>(context);
    final cartItemsList = cartProvider.getCartItems.values.toList();
    final productsProvider = Provider.of<ProductsProvider>(context);
    final mealSuggestionsProvider = Provider.of<MealSuggestionsProvider>(context);
    
    // CHECK IF CART IS EMPTY
    return cartItemsList.isEmpty
        // IF EMPTY, SHOW EMPTY CART SCREEN
        ? const EmptyScreen(
            title: 'Your cart is empty',
            subtitle: 'Add something and make me happy :)',
            buttonText: 'Shop now',
            imagePath: 'assets/images/cart.png',
          )
        // IF NOT EMPTY, SHOW CART WITH ITEMS
        : Scaffold(
            // APP BAR (top section with title)
            appBar: AppBar(
                elevation: 0, // No shadow
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                // TITLE - Shows "Cart" and number of items
                title: TextWidget(
                  text: 'Cart (${cartItemsList.length})',
                  color: color,
                  isTitle: true,
                  textSize: 22,
                ),
                // ACTION BUTTONS (right side of app bar)
                actions: [
                  // DELETE ALL BUTTON
                  IconButton(
                    onPressed: () {
                      // SHOW WARNING DIALOG
                      GlobalMethods.warningDialog(
                          title: 'Empty your cart?',
                          subtitle: 'Are you sure?',
                          fct: () async {
                            // DELETE FROM ONLINE DATABASE
                            await cartProvider.clearOnlineCart();
                            // DELETE FROM PHONE MEMORY
                            cartProvider.clearLocalCart();
                          },
                          context: context);
                    },
                    icon: Icon(
                      IconlyBroken.delete,
                      color: color,
                    ),
                  ),
                  // AI RECIPE SUGGESTIONS BUTTON
                  IconButton(
                    onPressed: () {
                      // IF SUGGESTIONS ARE SHOWING AND NOT LOADING
                      if (_showMealSuggestions && !_isMealSuggestionsLoading) {
                        // HIDE SUGGESTIONS
                        setState(() {
                          _showMealSuggestions = false;
                        });
                      } else {
                        // SHOW SUGGESTIONS
                        setState(() {
                          _showMealSuggestions = true;
                        });
                        // GENERATE NEW SUGGESTIONS
                        _generateMealSuggestions();
                      }
                    },
                    tooltip: 'Get Recipe Ideas', // Shows when long-pressed
                    icon: Icon(
                      // CHANGE ICON BASED ON STATE
                      _isMealSuggestionsLoading 
                          ? Icons.hourglass_empty // Loading icon
                          : (_showMealSuggestions ? Icons.fastfood : Icons.fastfood_outlined),
                      // CHANGE COLOR IF ACTIVE
                      color: _showMealSuggestions ? Theme.of(context).primaryColor : color,
                    ),
                  ),
                ]),
            // BODY (main content area)
            body: Column(
              children: [
                // MEAL SUGGESTIONS SECTION (if enabled)
                if (_showMealSuggestions) _buildMealSuggestionsSection(context),
                
                // CHECKOUT SECTION (total price and order button)
                _checkout(ctx: context),
                
                // CART ITEMS LIST
                Expanded(
                  child: ListView.builder(
                    itemCount: cartItemsList.length,
                    itemBuilder: (ctx, index) {
                      return ChangeNotifierProvider.value(
                          value: cartItemsList[index],
                          child: CartWidget(
                            q: cartItemsList[index].quantity,
                          ));
                    },
                  ),
                ),
              ],
            ),
          );
  }
  
  // BUILD MEAL SUGGESTIONS SECTION - Creates the AI suggestions area
  Widget _buildMealSuggestionsSection(BuildContext context) {
    // GET DATA PROVIDERS
    final mealSuggestionsProvider = Provider.of<MealSuggestionsProvider>(context);
    final cartProvider = Provider.of<CartProvider>(context);
    
    // IF CURRENTLY LOADING
    if (_isMealSuggestionsLoading) {
      return Container(
        padding: const EdgeInsets.all(16),
        child: const Center(
          child: Column(
            children: [
              CircularProgressIndicator(), // Spinning circle
              SizedBox(height: 10),
              Text("Our AI chef is finding recipe ideas based on your cart...")
            ],
          ),
        ),
      );
    }
    
    // IF THERE WAS AN ERROR
    if (mealSuggestionsProvider.error.isNotEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Sorry, we couldn't generate recipe suggestions at the moment.",
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
            TextButton(
              onPressed: _generateMealSuggestions,
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    // IF NO SUGGESTIONS AVAILABLE
    if (mealSuggestionsProvider.suggestions.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Column(
            children: [
              const Text(
                "No recipe suggestions available.",
                style: TextStyle(fontStyle: FontStyle.italic),
              ),
              TextButton(
                onPressed: _generateMealSuggestions,
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }
    
    // SHOW SUGGESTIONS WITH MINIMIZE/EXPAND
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER WITH CONTROL BUTTONS
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                // ICON
                Icon(Icons.fastfood, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                // TITLE
                const Text(
                  "AI Recipe Suggestions",
                  style: TextStyle(
                    fontSize: 18, 
                    fontWeight: FontWeight.bold
                  ),
                ),
                const Spacer(), // Push buttons to the right
                
                // MINIMIZE/EXPAND BUTTON
                IconButton(
                  icon: AnimatedRotation(
                    turns: _isSuggestionsMinimized ? 0.5 : 0.0, // Rotate arrow
                    duration: const Duration(milliseconds: 300),
                    child: const Icon(Icons.keyboard_arrow_up),
                  ),
                  onPressed: _toggleMinimize,
                  tooltip: _isSuggestionsMinimized ? 'Expand suggestions' : 'Minimize suggestions',
                ),
                
                // REFRESH BUTTON
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _generateMealSuggestions,
                  tooltip: 'Refresh suggestions',
                ),
                
                // CLOSE BUTTON
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: _closeSuggestions,
                  tooltip: 'Close suggestions',
                ),
              ],
            ),
          ),
          
          // ANIMATED CONTENT (recipes)
          AnimatedBuilder(
            animation: _heightAnimation,
            builder: (context, child) {
              return Container(
                // HEIGHT CHANGES BASED ON ANIMATION
                height: _isSuggestionsMinimized ? 0 : 400 * _heightAnimation.value,
                child: _isSuggestionsMinimized 
                    ? null // Show nothing when minimized
                    : Column(
                        children: [
                          const Divider(), // Line separator
                          // HORIZONTAL LIST OF RECIPE CARDS
                          Expanded(
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal, // Scroll sideways
                              itemCount: mealSuggestionsProvider.suggestions.length,
                              itemBuilder: (context, index) {
                                final suggestion = mealSuggestionsProvider.suggestions[index];
                                return _buildRecipeCard(suggestion, cartProvider);
                              },
                            ),
                          ),
                        ],
                      ),
              );
            },
          ),
        ],
      ),
    );
  }
  
  // BUILD RECIPE CARD - Creates one recipe suggestion card
  Widget _buildRecipeCard(MealSuggestion suggestion, CartProvider cartProvider) {
    // CHECK IF DESCRIPTION IS EXPANDED
    final suggestionKey = suggestion.title;
    final isExpanded = _expandedDescriptions[suggestionKey] ?? false;
    
    return Container(
      width: 340, // Fixed width
      height: 400, // Fixed height
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      // MAKE CARD SCROLLABLE
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // RECIPE TITLE AND DESCRIPTION
            Container(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // TITLE
                  Text(
                    suggestion.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  
                  // EXPANDABLE DESCRIPTION
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: isExpanded ? 100 : 40,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Flexible(
                          // ANIMATED TEXT CHANGE
                          child: AnimatedCrossFade(
                            duration: const Duration(milliseconds: 300),
                            crossFadeState: isExpanded 
                                ? CrossFadeState.showSecond 
                                : CrossFadeState.showFirst,
                            // SHORT VERSION
                            firstChild: Text(
                              suggestion.description,
                              style: TextStyle(
                                fontSize: 13,
                                color: Theme.of(context).textTheme.bodySmall?.color,
                                height: 1.3,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            // FULL VERSION
                            secondChild: Text(
                              suggestion.description,
                              style: TextStyle(
                                fontSize: 13,
                                color: Theme.of(context).textTheme.bodySmall?.color,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ),
                        
                        // READ MORE/LESS BUTTON
                        if (suggestion.description.length > 80)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: GestureDetector(
                              onTap: () {
                                // TOGGLE EXPANDED STATE
                                setState(() {
                                  _expandedDescriptions[suggestionKey] = !isExpanded;
                                });
                              },
                              child: Text(
                                isExpanded ? 'Read less' : 'Read more',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Theme.of(context).primaryColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // NUTRITIONAL INFORMATION SECTION
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.05),
                border: Border.symmetric(
                  horizontal: BorderSide(
                    color: Colors.green.withOpacity(0.2),
                    width: 0.5,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // CALORIES
                      Icon(Icons.local_fire_department, 
                           size: 16, color: Colors.orange),
                      const SizedBox(width: 4),
                      Text(
                        '${suggestion.nutritionalInfo.totalCalories.toInt()} cal',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                      const Spacer(),
                      // HEALTH INDICATOR
                      Icon(Icons.health_and_safety, 
                           size: 16, color: Colors.green),
                      const SizedBox(width: 4),
                      Text(
                        'Nutritious',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.green,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  
                  // NUTRIENT CHIPS (protein, carbs, fiber)
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      _buildNutrientChip('Protein', suggestion.nutritionalInfo.protein, Colors.red),
                      _buildNutrientChip('Carbs', suggestion.nutritionalInfo.carbs, Colors.blue),
                      _buildNutrientChip('Fiber', suggestion.nutritionalInfo.fiber, Colors.green),
                    ],
                  ),
                  
                  // HEALTH FACTORS (vegetarian, gluten-free, etc.)
                  if (suggestion.nutritionalInfo.healthFactors.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 4,
                      runSpacing: 2,
                      children: suggestion.nutritionalInfo.healthFactors.map((factor) =>
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.green.withOpacity(0.3)),
                          ),
                          child: Text(
                            factor,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.green,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ).toList(),
                    ),
                  ],
                ],
              ),
            ),
            
            // PREPARATION STEPS (Expandable)
            if (suggestion.preparationSteps.isNotEmpty)
              Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  childrenPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  leading: Icon(Icons.restaurant_menu, 
                              size: 20, color: Theme.of(context).primaryColor),
                  title: const Text(
                    'Preparation Steps',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  // STEPS LIST
                  children: [
                    ListView.separated(
                      shrinkWrap: true, // Only take needed space
                      physics: const NeverScrollableScrollPhysics(), // Don't scroll inside
                      padding: EdgeInsets.zero,
                      itemCount: suggestion.preparationSteps.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 4),
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // STEP NUMBER CIRCLE
                              Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: Theme.of(context).primaryColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              // STEP TEXT
                              Expanded(
                                child: Text(
                                  suggestion.preparationSteps[index],
                                  style: const TextStyle(
                                    fontSize: 12,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            
            const Divider(height: 1),
            
            // MISSING INGREDIENTS SECTION
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // HEADER
                  if (suggestion.missingIngredients.isNotEmpty) ...[
                    Text(
                      'Missing ingredients:',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  
                  // INGREDIENTS LIST OR SUCCESS MESSAGE
                  suggestion.missingIngredients.isEmpty
                      // ALL INGREDIENTS IN CART
                      ? Container(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'All ingredients are in your cart! 🎉',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.green,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        )
                      // LIST OF MISSING INGREDIENTS
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          itemCount: suggestion.missingIngredients.length,
                          itemBuilder: (context, index) {
                            final ingredient = suggestion.missingIngredients[index];
                            // CHECK IF THIS INGREDIENT IS ALREADY IN CART
                            final isInCart = cartProvider.getCartItems.containsKey(ingredient.id);
                            
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                              decoration: BoxDecoration(
                                // GREEN BACKGROUND IF IN CART, NORMAL OTHERWISE
                                color: isInCart 
                                    ? Colors.green.withOpacity(0.1)
                                    : Theme.of(context).cardColor.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isInCart 
                                      ? Colors.green.withOpacity(0.3)
                                      : Colors.transparent,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  // ICON - CHECK IF IN CART, PLUS IF NOT
                                  Icon(
                                    isInCart ? Icons.check_circle : Icons.add_circle_outline,
                                    size: 18,
                                    color: isInCart ? Colors.green : Theme.of(context).primaryColor,
                                  ),
                                  const SizedBox(width: 10),
                                  // INGREDIENT DETAILS
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // INGREDIENT NAME
                                        Text(
                                          ingredient.title,
                                          style: TextStyle(
                                            fontSize: 14,
                                            // GREY AND STRIKETHROUGH IF ALREADY IN CART
                                            color: isInCart ? Colors.grey : null,
                                            decoration: isInCart ? TextDecoration.lineThrough : null,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        // SHOW CALORIES IF AVAILABLE
                                        if (ingredient.calories != null && ingredient.calories!.isNotEmpty)
                                          Text(
                                            '${ingredient.calories} cal',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.orange,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  // ADD BUTTON (only if not in cart)
                                  if (!isInCart) ...[
                                    const SizedBox(width: 8),
                                    ElevatedButton(
                                      onPressed: () async {
                                        try {
                                          // ADD INGREDIENT TO CART
                                          await cartProvider.addProductToCart(
                                            productId: ingredient.id,
                                            quantity: 1,
                                          );
                                          // SHOW SUCCESS MESSAGE
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text('${ingredient.title} added to cart'),
                                              duration: const Duration(seconds: 2),
                                              behavior: SnackBarBehavior.floating,
                                            ),
                                          );
                                        } catch (error) {
                                          // SHOW ERROR IF SOMETHING GOES WRONG
                                          GlobalMethods.errorDialog(
                                            subtitle: error.toString(),
                                            context: context,
                                          );
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        minimumSize: const Size(55, 32),
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: const Text(
                                        'Add',
                                        style: TextStyle(fontSize: 12),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
            
            // BOTTOM PADDING FOR BETTER SCROLLING
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
  
  // BUILD NUTRIENT CHIP - Small colored badge showing nutrient info
  Widget _buildNutrientChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1), // Light background color
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        '$label: $value', // Example: "Protein: 15g"
        style: TextStyle(
          fontSize: 10,
          color: color.withOpacity(0.8),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // CHECKOUT WIDGET - Shows total price and order button
  Widget _checkout({required BuildContext ctx}) {
    // GET THEME COLOR AND SCREEN SIZE
    final Color color = Utils(ctx).color;
    Size size = Utils(ctx).getScreenSize;
    
    // GET DATA PROVIDERS
    final cartProvider = Provider.of<CartProvider>(ctx);
    final productProvider = Provider.of<ProductsProvider>(ctx);
    final ordersProvider = Provider.of<OrdersProvider>(ctx, listen: false);
    
    // CALCULATE TOTAL PRICE
    double total = 0.0;
    
    // LOOP THROUGH EACH CART ITEM
    cartProvider.getCartItems.forEach((key, value) {
      // FIND THE PRODUCT DETAILS
      final getCurrProduct = productProvider.findProdById(value.productId);
      if (getCurrProduct != null) {
        // ADD TO TOTAL (use sale price if on sale)
        total += (getCurrProduct.isOnSale
                ? getCurrProduct.salePrice  // Sale price
                : getCurrProduct.price) *    // Regular price
            value.quantity;                  // Times quantity
      }
    });
    
    // BUILD THE CHECKOUT BAR
    return SizedBox(
      width: double.infinity,
      height: size.height * 0.1, // 10% of screen height
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(children: [
          // ORDER NOW BUTTON
          Material(
            color: Colors.green,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              // WHAT HAPPENS WHEN ORDER BUTTON IS PRESSED
              onTap: () async {
                // GET CURRENT USER
                User? user = authInstance.currentUser;
                
                // CHECK IF USER IS LOGGED IN
                if (user == null) {
                  GlobalMethods.errorDialog(
                    subtitle: 'No user found, please login first',
                    context: ctx,
                  );
                  return; // Stop here
                }
                
                // CHECK IF CART HAS ITEMS
                if (cartProvider.getCartItems.isEmpty) {
                  GlobalMethods.errorDialog(
                    subtitle: 'Your cart is empty',
                    context: ctx,
                  );
                  return; // Stop here
                }
                
                try {
                  // SHOW LOADING SCREEN
                  GlobalMethods.showLoading(ctx, 'Processing your order...');
                  
                  // CREATE UNIQUE ORDER ID
                  final orderId = const Uuid().v4();
                  
                  // GET CURRENT TIME
                  final orderTimestamp = Timestamp.now();
                  
                  // SAVE ORDER TO FIREBASE (main order document)
                  await FirebaseFirestore.instance
                      .collection('orders')
                      .doc(orderId)
                      .set({
                    'orderId': orderId,
                    'userId': user.uid,
                    'userName': user.displayName ?? user.email ?? 'Guest',
                    'orderDate': orderTimestamp,
                    'status': 'pending', // Order is being processed
                    'totalPrice': total,
                    'productCount': cartProvider.getCartItems.length,
                  });
                  
                  // SAVE EACH PRODUCT IN THE ORDER
                  for (var entry in cartProvider.getCartItems.entries) {
                    final cartItem = entry.value;
                    final product = productProvider.findProdById(cartItem.productId);
                    
                    if (product != null) {
                      // CREATE UNIQUE ITEM ID
                      final itemId = const Uuid().v4();
                      
                      // GET PRODUCT PRICE (sale or regular)
                      final productPrice = product.isOnSale 
                          ? product.salePrice 
                          : product.price;
                      
                      // SAVE ORDER ITEM TO FIREBASE
                      await FirebaseFirestore.instance
                          .collection('orders')
                          .doc(orderId)
                          .collection('items') // Sub-collection for items
                          .doc(itemId)
                          .set({
                        'itemId': itemId,
                        'productId': product.id,
                        'title': product.title,
                        'price': productPrice * cartItem.quantity, // Total price for this item
                        'singlePrice': productPrice, // Price per unit
                        'quantity': cartItem.quantity,
                        'imageUrl': product.imageUrl,
                      });
                    }
                  }
                  
                  // CLOSE LOADING DIALOG
                  Navigator.of(ctx, rootNavigator: true).pop();
                  
                  // CLEAR CART AFTER SUCCESSFUL ORDER
                  await cartProvider.clearOnlineCart(); // Clear from Firebase
                  cartProvider.clearLocalCart(); // Clear from phone
                  
                  // REFRESH ORDERS LIST
                  await ordersProvider.fetchOrders();
                  
                  // SHOW SUCCESS MESSAGE
                  await Fluttertoast.showToast(
                    msg: "Your order has been placed",
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.CENTER,
                  );
                } catch (error) {
                  // IF SOMETHING GOES WRONG
                  
                  // CLOSE LOADING DIALOG
                  Navigator.of(ctx, rootNavigator: true).pop();
                  
                  // SHOW ERROR MESSAGE
                  GlobalMethods.errorDialog(
                    subtitle: error.toString(),
                    context: ctx,
                  );
                }
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextWidget(
                  text: 'Order Now',
                  textSize: 20,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const Spacer(), // Push total to the right
          // TOTAL PRICE DISPLAY
          FittedBox(
            child: TextWidget(
              text: 'Total: \$${total.toStringAsFixed(2)}', // Show 2 decimal places
              color: color,
              textSize: 18,
              isTitle: true,
            ),
          ),
        ]),
      ),
    );
  }
}

// SUMMARY OF WHAT THIS CODE DOES:
// 1. Shows user's shopping cart with all items
// 2. Calculates and displays total price
// 3. Allows user to delete items or clear entire cart
// 4. Has AI feature that suggests recipes based on cart items
// 5. Shows which ingredients are missing for each recipe
// 6. Lets user add missing ingredients with one tap
// 7. Saves suggestions locally so they persist
// 8. Processes orders and saves them to Firebase
// 9. Shows nutritional information for each recipe
// 10. Has smooth animations for better user experience

// KEY CONCEPTS FOR INTERVIEWS:
// - State Management: Using Provider to share data
// - Firebase Integration: Saving orders to cloud database
// - Local Storage: SharedPreferences for offline data
// - Animations: Making UI smooth and professional
// - Error Handling: Try-catch blocks for safety
// - User Experience: Loading indicators, success messages
// - AI Integration: Smart recipe suggestions
// - Clean Architecture: Separated concerns, reusable widgets