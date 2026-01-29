// login_screen.dart

import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:growprofile/features/authentication/registration_screen/registration_screen.dart';
import 'package:growprofile/features/my_bottom_nav_bar/view/my_bottom_nav_bar.dart';
import 'package:growprofile/widgets/my_scaffold_messenger.dart';
import 'package:http/http.dart' as http;
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../app_config/colors.dart';
import '../../../app_config/text.dart';
import '../registration_screen/set_refferal_code.dart';

class LoginResponse {
  final String status;
  final String message;
  final Map<String, dynamic>? details;

  LoginResponse({
    required this.status,
    required this.message,
    required this.details,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      status: json['status'],
      message: json['message'],
      details: json.containsKey('details') ? json['details'] : null,
    );
  }
}

class LoginScreen extends StatefulWidget {
  static const String routeName = '/LoginScreen';
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controllers for form fields
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  // Visibility and loading states
  bool _passwordVisible = false;
  bool _isLoading = false;
  bool _isGoogleLoading = false;

  // Form key
  GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Firebase and Google Sign-In instances
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Toggle password visibility
  void _togglePasswordVisibility() {
    setState(() {
      _passwordVisible = !_passwordVisible;
    });
  }

  // Login logic
  void _login() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        // String? regId = await FirebaseMessaging.instance.getToken();
        final response = await http.post(
          Uri.parse('http://72.61.229.6/bot/index.php/login'),
          body: {
            'email': emailController.text.trim(),
            'password': passwordController.text.trim(),
            'regId': ''
          },
        );

        if (response.statusCode == 200) {
          LoginResponse loginResponse =
              LoginResponse.fromJson(json.decode(response.body));
          if (loginResponse.status == '1') {
            String authToken = loginResponse.details?['auth_token'] ?? '';

            if (authToken.isEmpty) {
              CustomSnackbar.show(
                  context, 'Login failed: No auth token received.');
            } else {
              // Save user information to SharedPreferences
              SharedPreferences prefs = await SharedPreferences.getInstance();
              prefs.setString('id', loginResponse.details?['id'] ?? '');
              prefs.setString('name', loginResponse.details?['name'] ?? '');
              prefs.setString('email', loginResponse.details?['email'] ?? '');
              prefs.setString('auth_token_v2', authToken);
              prefs.setString(
                  'refferal', loginResponse.details?['referral_code'] ?? '');

              // Show success message
              CustomSnackbar.show(context, 'Login successful');

              // Navigate to main application screen
              context.go(MyBottomNavigationBar.routeName);
            }
          } else {
            // Show error message
            CustomSnackbar.show(context, loginResponse.message);
          }
        } else {
          // Handle error
          CustomSnackbar.show(context, 'Failed to login.');
          print('Failed to login: ${response.statusCode}');
        }
      } catch (e) {
        CustomSnackbar.show(context, e.toString());
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Google Sign-In logic
  Future<void> _signInWithGoogle() async {
    setState(() {
      _isGoogleLoading = true;
    });

    try {
      // Trigger the Google Sign-In flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      // If the user cancels the sign-in, googleUser will be null
      if (googleUser == null) {
        setState(() {
          _isGoogleLoading = false;
        });
        return;
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create a new credential
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google [UserCredential]
      UserCredential userCredential =
          await _auth.signInWithCredential(credential);

      // Extract user information
      String name = userCredential.user?.displayName ?? '';
      String email = userCredential.user?.email ?? '';
      String socialId = userCredential.user?.uid ?? '';
      String? regId = await FirebaseMessaging.instance.getToken();

      // Call the /social-login API
      final response = await http.post(
        Uri.parse('http://72.61.229.6/bot/index.php/social-login'),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'name': name,
          'email': email,
          'social_id': socialId,
          'regId': regId,
          'referral_code': '', // Referral code is left empty initially
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        print(responseData);
        if (responseData['status'] == '1' || responseData['status'] == '2') {
          // Save user information to SharedPreferences
          SharedPreferences prefs = await SharedPreferences.getInstance();
          prefs.setString('id', responseData['details']['id'] ?? '');
          prefs.setString('name', responseData['details']['name'] ?? '');
          prefs.setString('email', responseData['details']['email'] ?? '');
          prefs.setString(
              'refferal', responseData['details']['referral_code'] ?? '');
          prefs.setString(
              'auth_token_v2', responseData['details']['auth_token'] ?? '');

          // Check if referral code is set
          if (responseData['status'] == '1') {
            // Navigate to SetReferralCodeScreen
            context.go(SetReferralCodeScreen.routeName);
          } else {
            // Referral code already set, navigate to main application screen
            context.go(MyBottomNavigationBar.routeName);
          }

          // Show success message
          CustomSnackbar.show(context, responseData['message']);
        } else {
          // Show error message from API
          CustomSnackbar.show(context, responseData['message']);
        }
      } else {
        // Handle non-200 responses
        CustomSnackbar.show(context, 'Social login failed. Please try again.');
      }
    } catch (e) {
      // Handle errors
      CustomSnackbar.show(context, e.toString());
      print(e);
      print('Google Sign-In error: $e');
    } finally {
      setState(() {
        _isGoogleLoading = false;
      });
    }
  }

  // Forgot Password logic
  void _showForgotPasswordDialog() {
    TextEditingController forgotPasswordEmailController =
        TextEditingController();
    final _forgotPasswordFormKey = GlobalKey<FormState>();
    bool _isForgotPasswordLoading = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
            title: Text(
              'Forgot Password',
              style: MyTextStyle.mediumLarge.copyWith(
                color: myGreenColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Form(
              key: _forgotPasswordFormKey,
              child: TextFormField(
                controller: forgotPasswordEmailController,
                decoration: InputDecoration(
                  hintText: 'Enter your email',
                  hintStyle: MyTextStyle.smallMedium.copyWith(
                      fontWeight: FontWeight.w500, color: Colors.grey[600]),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(1.4.h),
                    borderSide:
                        BorderSide(width: 1.8, color: Colors.grey.shade400),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(1.4.h),
                    borderSide: BorderSide(width: 1.8, color: myGreenColor),
                  ),
                ),
                cursorColor: myGreenColor,
                style: MyTextStyle.smallMedium.copyWith(
                    color: Colors.black87, fontWeight: FontWeight.w500),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  // Basic email validation
                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                    return 'Please enter a valid email address';
                  }
                  return null;
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: _isForgotPasswordLoading
                    ? null
                    : () {
                        Navigator.of(context).pop();
                      },
                child: Text(
                  'Cancel',
                  style: MyTextStyle.mediumText.copyWith(color: Colors.grey),
                ),
              ),
              ElevatedButton(
                onPressed: _isForgotPasswordLoading
                    ? null
                    : () async {
                        if (_forgotPasswordFormKey.currentState!.validate()) {
                          setState(() {
                            _isForgotPasswordLoading = true;
                          });

                          try {
                            String email =
                                forgotPasswordEmailController.text.trim();
                            Uri apiUri = Uri.parse(
                                    'http://72.61.229.6/bot/index.php/forgot-password')
                                .replace(queryParameters: {'email': email});

                            final response = await http.get(apiUri);

                            if (response.statusCode == 200) {
                              final Map<String, dynamic> responseData =
                                  json.decode(response.body);
                              if (responseData['status'] == '1') {
                                CustomSnackbar.show(
                                    context, responseData['message']);
                                Navigator.of(context).pop();
                              } else {
                                CustomSnackbar.show(
                                    context, responseData['message']);
                              }
                            } else if (response.statusCode == 400) {
                              final Map<String, dynamic> responseData =
                                  json.decode(response.body);
                              CustomSnackbar.show(
                                  context, responseData['message']);
                            } else {
                              CustomSnackbar.show(
                                  context, 'An unexpected error occurred.');
                            }
                          } catch (e) {
                            CustomSnackbar.show(context, 'Error: $e');
                          } finally {
                            setState(() {
                              _isForgotPasswordLoading = false;
                            });
                          }
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: myGreenColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(1.3.h),
                  ),
                ),
                child: _isForgotPasswordLoading
                    ? SizedBox(
                        height: 2.5.h,
                        width: 2.5.h,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        'Submit',
                        style: MyTextStyle.mediumText
                            .copyWith(color: Colors.white),
                      ),
              ),
            ],
          );
        });
      },
    );
  }

  // This widget builds the "narrow" layout (e.g., mobile-sized screens).
  Widget _buildNarrowLayout() {
    return SingleChildScrollView(
      child: Padding(
        // Global horizontal padding
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 5.h),
        child: Center(
          // Constrain the max width to keep the UI from becoming too stretched
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(2.h),
              ),
              child: Padding(
                // Padding inside the card
                padding: EdgeInsets.symmetric(
                  horizontal: 5.w,
                  vertical: 3.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // AppBar-like title inside the card
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'LOGIN',
                          style: MyTextStyle.mediumLarge.copyWith(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 3.h),
                    // Logo
                    Center(
                      child: Image.asset(
                        'images/logo.png',
                        height: 15.h,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    // The form
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Email Field
                          TextFormField(
                            controller: emailController,
                            decoration: InputDecoration(
                              labelText: 'Email',
                              labelStyle: MyTextStyle.smallMedium.copyWith(
                                color: Colors.grey[700],
                              ),
                              hintText: 'Enter your email',
                              hintStyle: MyTextStyle.smallMedium.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey[600]),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(1.4.h),
                                borderSide: BorderSide(
                                    width: 1.3, color: Colors.grey.shade400),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(1.4.h),
                                borderSide:
                                    BorderSide(width: 1.3, color: myGreenColor),
                              ),
                            ),
                            cursorColor: myGreenColor,
                            style: MyTextStyle.smallMedium.copyWith(
                                color: Colors.black87,
                                fontWeight: FontWeight.w500),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your email';
                              }
                              if (!RegExp(r'^[^@]+@[^@]+\.[^@]+')
                                  .hasMatch(value)) {
                                return 'Please enter a valid email address';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 2.h),
                          // Password Field
                          TextFormField(
                            controller: passwordController,
                            obscureText: !_passwordVisible,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              labelStyle: MyTextStyle.smallMedium.copyWith(
                                color: Colors.grey[700],
                              ),
                              hintText: 'Enter your password',
                              hintStyle: MyTextStyle.smallMedium.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey[600]),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(1.4.h),
                                borderSide: BorderSide(
                                    width: 1.3, color: Colors.grey.shade400),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(1.4.h),
                                borderSide:
                                    BorderSide(width: 1.3, color: myGreenColor),
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _passwordVisible
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  color: Colors.grey[600],
                                ),
                                onPressed: _togglePasswordVisibility,
                              ),
                            ),
                            cursorColor: myGreenColor,
                            style: MyTextStyle.smallMedium.copyWith(
                                color: Colors.black87,
                                fontWeight: FontWeight.w500),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your password';
                              }
                              if (value.length < 6) {
                                return 'Password must be at least 6 characters';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 3.h),
                    // Login Button
                    ElevatedButton(
                      onPressed: _isLoading ? null : _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: myGreenColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(1.3.h),
                        ),
                        padding: EdgeInsets.symmetric(
                          vertical: 2.h,
                        ),
                      ),
                      child: _isLoading
                          ? SizedBox(
                              height: 2.7.h,
                              width: 2.7.h,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              "LOGIN",
                              style: MyTextStyle.mediumText
                                  .copyWith(color: Colors.white),
                            ),
                    ),
                    SizedBox(height: 1.5.h),
                    // Forgot Password
                    Align(
                      alignment: Alignment.center,
                      child: TextButton(
                        onPressed: _showForgotPasswordDialog,
                        child: Text(
                          'Forgot Password?',
                          style: MyTextStyle.smallMedium.copyWith(
                            color: myGreenColor,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    // OR divider
                    Row(
                      children: [
                        Expanded(
                          child: Divider(
                            thickness: 1,
                            color: Colors.grey.shade300,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 2.w),
                          child: Text(
                            'OR',
                            style: MyTextStyle.smallMedium
                                .copyWith(color: Colors.grey.shade600),
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            thickness: 1,
                            color: Colors.grey.shade300,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2.5.h),
                    // Google Button
                    ElevatedButton.icon(
                      onPressed: _isGoogleLoading ? null : _signInWithGoogle,
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(1.3.h),
                        ),
                        side: BorderSide(color: Colors.grey.shade400),
                        padding: EdgeInsets.symmetric(vertical: 1.6.h),
                      ),
                      icon: _isGoogleLoading
                          ? SizedBox(
                              height: 2.5.h,
                              width: 2.5.h,
                              child: CircularProgressIndicator(
                                color: Colors.black,
                                strokeWidth: 2,
                              ),
                            )
                          : Image.asset(
                              'images/google.png', // Ensure this asset exists
                              height: 2.5.h,
                              width: 2.5.h,
                            ),
                      label: Text(
                        "Continue with Google",
                        style: MyTextStyle.mediumText
                            .copyWith(color: Colors.black87),
                      ),
                    ),
                    SizedBox(height: 3.5.h),
                    // "Don't have an account? Register"
                    FittedBox(
                      fit: BoxFit.contain,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Don't have an account? ",
                            style: MyTextStyle.smallMedium.copyWith(
                              color: Colors.black87,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              context.go(RegistrationScreen.routeName);
                            },
                            child: Text(
                              'Register',
                              style: MyTextStyle.smallMedium.copyWith(
                                fontWeight: FontWeight.w500,
                                color: myGreenColor,
                                decoration: TextDecoration.underline,
                                decorationThickness: 1.7,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // This widget builds a "wide" layout (e.g., tablets or larger screens).
  // We'll place the logo on the left and the form on the right in a Row.
  Widget _buildWideLayout() {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 5.h),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(2.h),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 4.w,
                  vertical: 4.h,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left side: logo in a column
                    Expanded(
                      flex: 4,
                      child: Column(
                        children: [
                          Text(
                            'LOGIN',
                            style: MyTextStyle.mediumLarge.copyWith(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 3.h),
                          Image.asset(
                            'images/logo.png',
                            height: 20.h,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 3.w),
                    // Right side: the form
                    Expanded(
                      flex: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                TextFormField(
                                  controller: emailController,
                                  decoration: InputDecoration(
                                    labelText: 'Email',
                                    labelStyle:
                                        MyTextStyle.smallMedium.copyWith(
                                      color: Colors.grey[700],
                                    ),
                                    hintText: 'Enter your email',
                                    hintStyle: MyTextStyle.smallMedium.copyWith(
                                        fontWeight: FontWeight.w500,
                                        color: Colors.grey[600]),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius:
                                          BorderRadius.circular(1.4.h),
                                      borderSide: BorderSide(
                                          width: 1.3,
                                          color: Colors.grey.shade400),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius:
                                          BorderRadius.circular(1.4.h),
                                      borderSide: BorderSide(
                                          width: 1.3, color: myGreenColor),
                                    ),
                                  ),
                                  cursorColor: myGreenColor,
                                  style: MyTextStyle.smallMedium.copyWith(
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w500),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your email';
                                    }
                                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+')
                                        .hasMatch(value)) {
                                      return 'Please enter a valid email address';
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: 2.h),
                                TextFormField(
                                  controller: passwordController,
                                  obscureText: !_passwordVisible,
                                  decoration: InputDecoration(
                                    labelText: 'Password',
                                    labelStyle:
                                        MyTextStyle.smallMedium.copyWith(
                                      color: Colors.grey[700],
                                    ),
                                    hintText: 'Enter your password',
                                    hintStyle: MyTextStyle.smallMedium.copyWith(
                                        fontWeight: FontWeight.w500,
                                        color: Colors.grey[600]),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius:
                                          BorderRadius.circular(1.4.h),
                                      borderSide: BorderSide(
                                          width: 1.3,
                                          color: Colors.grey.shade400),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius:
                                          BorderRadius.circular(1.4.h),
                                      borderSide: BorderSide(
                                          width: 1.3, color: myGreenColor),
                                    ),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _passwordVisible
                                            ? Icons.visibility
                                            : Icons.visibility_off,
                                        color: Colors.grey[600],
                                      ),
                                      onPressed: _togglePasswordVisibility,
                                    ),
                                  ),
                                  cursorColor: myGreenColor,
                                  style: MyTextStyle.smallMedium.copyWith(
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w500),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your password';
                                    }
                                    if (value.length < 6) {
                                      return 'Password must be at least 6 characters';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 3.h),
                          ElevatedButton(
                            onPressed: _isLoading ? null : _login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: myGreenColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(1.3.h),
                              ),
                              padding: EdgeInsets.symmetric(
                                vertical: 2.h,
                              ),
                            ),
                            child: _isLoading
                                ? SizedBox(
                                    height: 2.7.h,
                                    width: 2.7.h,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    "LOGIN",
                                    style: MyTextStyle.mediumText
                                        .copyWith(color: Colors.white),
                                  ),
                          ),
                          SizedBox(height: 1.5.h),
                          Align(
                            alignment: Alignment.center,
                            child: TextButton(
                              onPressed: _showForgotPasswordDialog,
                              child: Text(
                                'Forgot Password?',
                                style: MyTextStyle.smallMedium.copyWith(
                                  color: myGreenColor,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Row(
                            children: [
                              Expanded(
                                child: Divider(
                                  thickness: 1,
                                  color: Colors.grey.shade300,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 2.w),
                                child: Text(
                                  'OR',
                                  style: MyTextStyle.smallMedium
                                      .copyWith(color: Colors.grey.shade600),
                                ),
                              ),
                              Expanded(
                                child: Divider(
                                  thickness: 1,
                                  color: Colors.grey.shade300,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 2.5.h),
                          ElevatedButton.icon(
                            onPressed:
                                _isGoogleLoading ? null : _signInWithGoogle,
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.black,
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(1.3.h),
                              ),
                              side: BorderSide(color: Colors.grey.shade400),
                              padding: EdgeInsets.symmetric(vertical: 1.6.h),
                            ),
                            icon: _isGoogleLoading
                                ? SizedBox(
                                    height: 2.5.h,
                                    width: 2.5.h,
                                    child: CircularProgressIndicator(
                                      color: Colors.black,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Image.asset(
                                    'images/google.png',
                                    height: 2.5.h,
                                    width: 2.5.h,
                                  ),
                            label: Text(
                              "Continue with Google",
                              style: MyTextStyle.mediumText
                                  .copyWith(color: Colors.black87),
                            ),
                          ),
                          SizedBox(height: 3.5.h),
                          FittedBox(
                            fit: BoxFit.contain,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Don't have an account? ",
                                  style: MyTextStyle.smallMedium.copyWith(
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    context.go(RegistrationScreen.routeName);
                                  },
                                  child: Text(
                                    'Register',
                                    style: MyTextStyle.smallMedium.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: myGreenColor,
                                      decoration: TextDecoration.underline,
                                      decorationThickness: 1.7,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // A gradient background for a more modern look
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          // You can adjust the breakpoint (e.g., 600) as per your design needs.
          if (constraints.maxWidth < 600) {
            // Narrow layout (phones)
            return Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white,
                    myLightGreyColor.withOpacity(0.9),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: _buildNarrowLayout(),
            );
          } else {
            // Wide layout (tablets/larger screens)
            return Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white,
                    myLightGreyColor.withOpacity(0.9),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: _buildWideLayout(),
            );
          }
        },
      ),
    );
  }
}
