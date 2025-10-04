// Importing required packages
import 'package:card_swiper/card_swiper.dart'; // For the background slideshow images
import 'package:firebase_auth/firebase_auth.dart'; // To use Firebase Authentication features
import 'package:flutter/material.dart'; // Core Flutter UI components
import 'package:flutter_iconly/flutter_iconly.dart'; // Icon package
import 'package:fluttertoast/fluttertoast.dart'; // For showing small messages on the screen
import 'package:grocery_app/consts/firebase_consts.dart'; // Firebase constants
import 'package:grocery_app/screens/loading_manager.dart'; // Widget to show loading spinner
import 'package:grocery_app/services/global_methods.dart'; // Common helper methods like showing dialogs
import 'package:grocery_app/services/utils.dart'; // Utility functions like screen size
import 'package:grocery_app/widgets/back_widget.dart'; // Widget for a back arrow button
import 'package:provider/provider.dart'; // State management (we use this to talk to AuthProvider)

import '../../providers/auth_provider.dart' as app_provider; // Our custom AuthProvider (with reset password function)
import '../../consts/contss.dart'; // Constants like image paths
import '../../widgets/auth_button.dart'; // The custom button used for actions (like "Reset now")
import '../../widgets/text_widget.dart'; // Custom text widget

// This screen is used when the user forgets their password
class ForgetPasswordScreen extends StatefulWidget {
  // Used when navigating to this screen
  static const routeName = '/ForgetPasswordScreen';

  const ForgetPasswordScreen({Key? key}) : super(key: key);

  @override
  _ForgetPasswordScreenState createState() => _ForgetPasswordScreenState();
}

// The state class that holds the logic for the screen
class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  // This controller is used to read what the user types in the email field
  final _emailTextController = TextEditingController();

  // This boolean is used to show a loading spinner when something is loading
  bool _isLoading = false;

  // This function is called when the user presses the "Reset now" button
  void _forgetPassFCT() async {
    // Check if email is empty or doesn't contain @
    if (_emailTextController.text.isEmpty || !_emailTextController.text.contains("@")) {
      // Show an error popup if email is invalid
      GlobalMethods.errorDialog(
        subtitle: 'Please enter a correct email address',
        context: context,
      );
    } else {
      // Start showing the loading spinner
      setState(() {
        _isLoading = true;
      });

      // Get our custom AuthProvider (which talks to Firebase)
      final authProvider = Provider.of<app_provider.AuthProvider>(context, listen: false);

      try {
        // Ask Firebase to send password reset email
        await authProvider.resetPassword(_emailTextController.text.toLowerCase().trim());

        // If this screen is still visible, show a success message
        if (mounted) {
          Fluttertoast.showToast(
            msg: "An email has been sent to your email address",
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.CENTER,
            timeInSecForIosWeb: 1,
            backgroundColor: Colors.grey.shade600,
            textColor: Colors.white,
            fontSize: 16.0,
          );
        }
      } on FirebaseException catch (error) {
        // If Firebase gives an error, show it
        GlobalMethods.errorDialog(
          subtitle: '${error.message}',
          context: context,
        );
      } catch (error) {
        // For other types of errors, show them too
        GlobalMethods.errorDialog(
          subtitle: '$error',
          context: context,
        );
      } finally {
        // Always stop showing loading spinner, whether success or error
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  // When this screen is destroyed, we dispose the text controller to free memory
  @override
  void dispose() {
    _emailTextController.dispose(); // Clean up the controller
    super.dispose();
  }

  // The build method creates the UI of this screen
  @override
  Widget build(BuildContext context) {
    // Get the size of the screen
    Size size = Utils(context).getScreenSize;

    return Scaffold(
      // Main body of the screen with loading manager
      body: LoadingManager(
        isLoading: _isLoading, // Show spinner if loading
        child: Stack(
          children: [
            // Background slideshow images using Swiper
            Swiper(
              itemBuilder: (BuildContext context, int index) {
                return Image.asset(
                  Constss.authImagesPaths[index], // Get image path from constants
                  fit: BoxFit.cover, // Fill the background
                );
              },
              autoplay: true, // Automatically change images
              itemCount: Constss.authImagesPaths.length, // How many images
            ),

            // Black transparent layer over images for dark look
            Container(
              color: Colors.black.withOpacity(0.7),
            ),

            // Foreground UI (text, input, button)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: size.height * 0.1), // Add space at the top

                  const BackWidget(), // Back arrow to go back

                  const SizedBox(height: 20), // Space

                  TextWidget(
                    text: 'Forget password',
                    color: Colors.white,
                    textSize: 30,
                  ),

                  const SizedBox(height: 30), // More space

                  // Email input field
                  TextField(
                    controller: _emailTextController, // Connected to email text controller
                    style: const TextStyle(color: Colors.white), // Text color
                    decoration: const InputDecoration(
                      hintText: 'Email address',
                      hintStyle: TextStyle(color: Colors.white),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.white),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.white),
                      ),
                      errorBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.red),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15), // Space before button

                  // Button to reset password
                  AuthButton(
                    buttonText: 'Reset now', // Text on button
                    fct: () {
                      _forgetPassFCT(); // Call the function to reset password
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
