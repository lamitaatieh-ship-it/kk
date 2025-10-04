// Required packages for functionality and UI
import 'package:card_swiper/card_swiper.dart'; // Background image slider
import 'package:firebase_auth/firebase_auth.dart'; // Firebase Auth to login
import 'package:flutter/gestures.dart'; // For clickable text like "Sign up"
import 'package:flutter/material.dart'; // Flutter UI framework
import 'package:grocery_app/screens/auth/forget_pass.dart'; // Forget password screen
import 'package:grocery_app/screens/auth/register.dart'; // Register screen
import 'package:grocery_app/screens/btm_bar.dart'; // Bottom navigation bar screen
import 'package:grocery_app/screens/loading_manager.dart'; // Widget that shows loading spinner
import 'package:grocery_app/services/global_methods.dart'; // Contains navigation and error dialog methods
import 'package:provider/provider.dart'; // State management (we use it for AuthProvider)

// Custom imports
import '../../providers/auth_provider.dart' as app_provider; // Our own AuthProvider class (handles Firebase login)
import '../../consts/contss.dart'; // Constants like images
import '../../consts/firebase_consts.dart'; // Firebase constants
import '../../fetch_screen.dart'; // After login screen
import '../../widgets/auth_button.dart'; // Reusable login/register button
import '../../widgets/google_button.dart'; // Google login button
import '../../widgets/text_widget.dart'; // Custom styled text

// This is the main Login screen
class LoginScreen extends StatefulWidget {
  static const routeName = '/LoginScreen';
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

// This part holds the state (email, password, login logic)
class _LoginScreenState extends State<LoginScreen> {
  // Controllers to read email and password inputs
  final _emailTextController = TextEditingController();
  final _passTextController = TextEditingController();

  // This is used to move focus from email to password
  final _passFocusNode = FocusNode();

  // Key to validate the login form
  final _formKey = GlobalKey<FormState>();

  // This hides or shows the password (default: hidden)
  var _obscureText = true;

  // This function runs when the screen is closed to clean memory
  @override
  void dispose() {
    _emailTextController.dispose(); // Clean email input
    _passTextController.dispose(); // Clean password input
    _passFocusNode.dispose(); // Clean focus
    super.dispose();
  }

  // Used to show loading spinner
  bool _isLoading = false;

  // This is the login function that runs when the user presses "Login"
  void _submitFormOnLogin() async {
    final isValid = _formKey.currentState!.validate(); // Validate email & password
    FocusScope.of(context).unfocus(); // Close the keyboard

    if (isValid) {
      _formKey.currentState!.save(); // Save form data
      setState(() {
        _isLoading = true; // Start showing loading spinner
      });

      // Get our AuthProvider
      final authProvider = Provider.of<app_provider.AuthProvider>(context, listen: false);

      try {
        // Login with email and password
        await authProvider.signIn(
          email: _emailTextController.text.toLowerCase().trim(),
          password: _passTextController.text.trim(),
        );

        // If screen is still visible, navigate to FetchScreen
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const FetchScreen(), // Next screen after login
            ),
          );
        }
      } on FirebaseException catch (error) {
        // Show Firebase-specific error
        GlobalMethods.errorDialog(
            subtitle: '${error.message}', context: context);
      } catch (error) {
        // Show any other kind of error
        GlobalMethods.errorDialog(subtitle: '$error', context: context);
      } finally {
        // Always stop spinner at the end
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  // This builds the entire UI of the login screen
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LoadingManager(
        isLoading: _isLoading, // Show spinner while logging in
        child: Stack(children: [
          // Background slideshow
          Swiper(
            duration: 800,
            autoplayDelay: 8000,
            itemBuilder: (BuildContext context, int index) {
              return Image.asset(
                Constss.authImagesPaths[index], // Get each background image
                fit: BoxFit.cover,
              );
            },
            autoplay: true,
            itemCount: Constss.authImagesPaths.length,
          ),

          // Dark overlay to make white text visible
          Container(
            color: Colors.black.withOpacity(0.7),
          ),

          // Foreground UI
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.max,
                children: [
                  const SizedBox(height: 120.0),
                  // Welcome title
                  TextWidget(
                    text: 'Welcome Back',
                    color: Colors.white,
                    textSize: 30,
                    isTitle: true,
                  ),
                  const SizedBox(height: 8),
                  TextWidget(
                    text: "Sign in to continue",
                    color: Colors.white,
                    textSize: 18,
                    isTitle: false,
                  ),
                  const SizedBox(height: 30.0),

                  // Login form
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Email input
                        TextFormField(
                          textInputAction: TextInputAction.next,
                          onEditingComplete: () => FocusScope.of(context).requestFocus(_passFocusNode),
                          controller: _emailTextController,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value!.isEmpty || !value.contains('@')) {
                              return 'Please enter a valid email address';
                            } else {
                              return null;
                            }
                          },
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            hintText: 'Email',
                            hintStyle: TextStyle(color: Colors.white),
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.white),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.white),
                            ),
                          ),
                        ),

                        SizedBox(height: 12),

                        // Password input
                        TextFormField(
                          textInputAction: TextInputAction.done,
                          onEditingComplete: () {
                            _submitFormOnLogin(); // Try login when user presses done
                          },
                          controller: _passTextController,
                          focusNode: _passFocusNode,
                          obscureText: _obscureText,
                          keyboardType: TextInputType.visiblePassword,
                          validator: (value) {
                            if (value!.isEmpty || value.length < 7) {
                              return 'Please enter a valid password';
                            } else {
                              return null;
                            }
                          },
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            suffixIcon: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _obscureText = !_obscureText; // Show/hide password
                                });
                              },
                              child: Icon(
                                _obscureText ? Icons.visibility : Icons.visibility_off,
                                color: Colors.white,
                              ),
                            ),
                            hintText: 'Password',
                            hintStyle: const TextStyle(color: Colors.white),
                            enabledBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.white),
                            ),
                            focusedBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Forget password button
                  Align(
                    alignment: Alignment.topRight,
                    child: TextButton(
                      onPressed: () {
                        GlobalMethods.navigateTo(
                          ctx: context,
                          routeName: ForgetPasswordScreen.routeName,
                        );
                      },
                      child: const Text(
                        'Forget password?',
                        maxLines: 1,
                        style: TextStyle(
                          color: Colors.lightBlue,
                          fontSize: 18,
                          decoration: TextDecoration.underline,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Login button
                  AuthButton(
                    fct: _submitFormOnLogin,
                    buttonText: 'Login',
                  ),

                  const SizedBox(height: 10),

                  // Google login button
                  GoogleButton(),

                  const SizedBox(height: 10),

                  // OR Divider
                  Row(
                    children: [
                      const Expanded(
                        child: Divider(color: Colors.white, thickness: 2),
                      ),
                      const SizedBox(width: 5),
                      TextWidget(
                        text: 'OR',
                        color: Colors.white,
                        textSize: 18,
                      ),
                      const SizedBox(width: 5),
                      const Expanded(
                        child: Divider(color: Colors.white, thickness: 2),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Continue as guest button
                  AuthButton(
                    fct: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const FetchScreen(),
                        ),
                      );
                    },
                    buttonText: 'Continue as a guest',
                    primary: Colors.black,
                  ),

                  const SizedBox(height: 10),

                  // Register redirection
                  RichText(
                    text: TextSpan(
                      text: 'Don\'t have an account?',
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                      children: [
                        TextSpan(
                          text: '  Sign up',
                          style: const TextStyle(
                            color: Colors.lightBlue,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              GlobalMethods.navigateTo(
                                ctx: context,
                                routeName: RegisterScreen.routeName,
                              );
                            },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )
        ]),
      ),
    );
  }
}
