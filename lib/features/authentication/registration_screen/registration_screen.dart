// registration_screen.dart

import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:growprofile/features/authentication/login_screen/login_screen.dart';
import 'package:growprofile/features/authentication/registration_screen/set_refferal_code.dart';
import 'package:growprofile/features/my_bottom_nav_bar/view/my_bottom_nav_bar.dart';
import 'package:growprofile/widgets/my_scaffold_messenger.dart';
import 'package:http/http.dart' as http;
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../app_config/colors.dart';
import '../../../app_config/text.dart';

class RegistrationResponse {
  final String status;
  final String message;
  final Map<String, dynamic>? details;

  RegistrationResponse({
    required this.status,
    required this.message,
    required this.details,
  });

  factory RegistrationResponse.fromJson(Map<String, dynamic> json) {
    return RegistrationResponse(
      status: json['status'],
      message: json['message'],
      details: json.containsKey('details') ? json['details'] : null,
    );
  }
}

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

class RegistrationScreen extends StatefulWidget {
  static const String routeName = '/RegistrationScreen';
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  // Controllers for form fields
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController referralCodeController = TextEditingController();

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

  // Registration logic
  void _register() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        // String? regId = await FirebaseMessaging.instance.getToken();

        // API call to register
        final response = await http.post(
          Uri.parse('http://72.61.229.6/bot/index.php/register'),
          body: {
            'name': nameController.text.trim(),
            'email': emailController.text.trim(),
            'password': passwordController.text,
            'referral_code': referralCodeController.text.trim(),
            'regId': '',
          },
        );

        if (response.statusCode == 200) {
          RegistrationResponse registrationResponse =
              RegistrationResponse.fromJson(json.decode(response.body));
          if (registrationResponse.status == '1') {
            // Save user information to SharedPreferences
            SharedPreferences prefs = await SharedPreferences.getInstance();
            prefs.setString('id', registrationResponse.details?['id'] ?? '');
            prefs.setString(
                'name', registrationResponse.details?['name'] ?? '');
            prefs.setString(
                'email', registrationResponse.details?['email'] ?? '');
            prefs.setString('auth_token_v2',
                registrationResponse.details?['auth_token'] ?? '');
            prefs.setString('refferal',
                registrationResponse.details?['referral_code'] ?? '');

            // Navigate to login screen
            context.push(LoginScreen.routeName);
            print('Registration successful');
          } else {
            // Show error message (e.g., invalid referral code)
            CustomSnackbar.show(context, registrationResponse.message);
          }
        } else {
          // Handle error
          CustomSnackbar.show(context, 'Failed to register.');
          print('Failed to register: ${response.statusCode}');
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
          'referral_code': '', // Referral code is left empty initially
          'regId': regId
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
      CustomSnackbar.show(context, 'An error occurred during Google sign-in.');
      print('Google Sign-In error: $e');
    } finally {
      setState(() {
        _isGoogleLoading = false;
      });
    }
  }

  // -------------------------------
  // BELOW ARE TWO LAYOUT VERSIONS
  // -------------------------------

  // The "narrow" layout (mobile-size screens)
  Widget _buildNarrowLayout() {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 5.h),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(2.h),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 5.w,
                vertical: 3.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Title
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'REGISTRATION',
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
                  // Form
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Name Field
                        TextFormField(
                          controller: nameController,
                          decoration: InputDecoration(
                            labelText: 'Name',
                            labelStyle: MyTextStyle.smallMedium.copyWith(
                              color: Colors.grey[700],
                            ),
                            hintText: 'Enter your name',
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
                              return 'Please enter your name';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 2.h),

                        // Email Field
                        TextFormField(
                          controller: emailController,
                          cursorColor: myGreenColor,
                          style: MyTextStyle.smallMedium.copyWith(
                              color: Colors.black87,
                              fontWeight: FontWeight.w500),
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

                        // Referral Code Field
                        TextFormField(
                          controller: referralCodeController,
                          decoration: InputDecoration(
                            labelText: 'Referral Code',
                            labelStyle: MyTextStyle.smallMedium.copyWith(
                              color: Colors.grey[700],
                            ),
                            hintText: 'Optional',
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
                        ),
                        SizedBox(height: 2.h),

                        // Password Field
                        TextFormField(
                          controller: passwordController,
                          obscureText: !_passwordVisible,
                          cursorColor: myGreenColor,
                          style: MyTextStyle.smallMedium.copyWith(
                              color: Colors.black87,
                              fontWeight: FontWeight.w500),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            labelStyle: MyTextStyle.smallMedium.copyWith(
                              color: Colors.grey[700],
                            ),
                            hintText: 'Enter your password',
                            hintStyle: MyTextStyle.smallMedium.copyWith(
                                fontWeight: FontWeight.w500,
                                color: Colors.grey[600]),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _passwordVisible
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Colors.grey[600],
                              ),
                              onPressed: _togglePasswordVisibility,
                            ),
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

                  // Register Button
                  ElevatedButton(
                    onPressed: _isLoading ? null : _register,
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
                            "REGISTER",
                            style: MyTextStyle.mediumText
                                .copyWith(color: Colors.white),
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

                  // Continue with Google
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

                  // Already have an account? Sign in
                  FittedBox(
                    fit: BoxFit.contain,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account?  ',
                          style: MyTextStyle.smallMedium.copyWith(
                              fontWeight: FontWeight.w500,
                              color: Colors.black87),
                        ),
                        GestureDetector(
                          onTap: () {
                            context.push(LoginScreen.routeName);
                          },
                          child: FittedBox(
                            fit: BoxFit.contain,
                            child: Text(
                              'Sign in',
                              style: MyTextStyle.smallMedium.copyWith(
                                fontWeight: FontWeight.w500,
                                color: myGreenColor,
                                decoration: TextDecoration.underline,
                                decorationThickness: 1.7,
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
          ),
        ),
      ),
    );
  }

  // The "wide" layout (tablet/desktop-size screens)
  Widget _buildWideLayout() {
    return SingleChildScrollView(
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
                  // Left side (logo/title)
                  Expanded(
                    flex: 4,
                    child: Column(
                      children: [
                        Text(
                          'REGISTRATION',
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
                  // Right side (form)
                  Expanded(
                    flex: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              // Name Field
                              TextFormField(
                                controller: nameController,
                                decoration: InputDecoration(
                                  labelText: 'Name',
                                  labelStyle: MyTextStyle.smallMedium.copyWith(
                                    color: Colors.grey[700],
                                  ),
                                  hintText: 'Enter your name',
                                  hintStyle: MyTextStyle.smallMedium.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey[600]),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(1.4.h),
                                    borderSide: BorderSide(
                                        width: 1.3,
                                        color: Colors.grey.shade400),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(1.4.h),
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
                                    return 'Please enter your name';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: 2.h),
                              // Email Field
                              TextFormField(
                                controller: emailController,
                                cursorColor: myGreenColor,
                                style: MyTextStyle.smallMedium.copyWith(
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w500),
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
                                        width: 1.3,
                                        color: Colors.grey.shade400),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(1.4.h),
                                    borderSide: BorderSide(
                                        width: 1.3, color: myGreenColor),
                                  ),
                                ),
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

                              // Referral Code Field
                              TextFormField(
                                controller: referralCodeController,
                                decoration: InputDecoration(
                                  labelText: 'Referral Code',
                                  labelStyle: MyTextStyle.smallMedium.copyWith(
                                    color: Colors.grey[700],
                                  ),
                                  hintText: 'Optional',
                                  hintStyle: MyTextStyle.smallMedium.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey[600]),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(1.4.h),
                                    borderSide: BorderSide(
                                        width: 1.3,
                                        color: Colors.grey.shade400),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(1.4.h),
                                    borderSide: BorderSide(
                                        width: 1.3, color: myGreenColor),
                                  ),
                                ),
                                cursorColor: myGreenColor,
                                style: MyTextStyle.smallMedium.copyWith(
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w500),
                              ),
                              SizedBox(height: 2.h),

                              // Password Field
                              TextFormField(
                                controller: passwordController,
                                obscureText: !_passwordVisible,
                                cursorColor: myGreenColor,
                                style: MyTextStyle.smallMedium.copyWith(
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w500),
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  labelStyle: MyTextStyle.smallMedium.copyWith(
                                    color: Colors.grey[700],
                                  ),
                                  hintText: 'Enter your password',
                                  hintStyle: MyTextStyle.smallMedium.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey[600]),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _passwordVisible
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                      color: Colors.grey[600],
                                    ),
                                    onPressed: _togglePasswordVisibility,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(1.4.h),
                                    borderSide: BorderSide(
                                        width: 1.3,
                                        color: Colors.grey.shade400),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(1.4.h),
                                    borderSide: BorderSide(
                                        width: 1.3, color: myGreenColor),
                                  ),
                                ),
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
                        // Register Button
                        ElevatedButton(
                          onPressed: _isLoading ? null : _register,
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
                                  "REGISTER",
                                  style: MyTextStyle.mediumText
                                      .copyWith(color: Colors.white),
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
                        FittedBox(
                          fit: BoxFit.contain,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Already have an account?  ',
                                style: MyTextStyle.smallMedium.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black87),
                              ),
                              GestureDetector(
                                onTap: () {
                                  context.push(LoginScreen.routeName);
                                },
                                child: FittedBox(
                                  fit: BoxFit.contain,
                                  child: Text(
                                    'Sign in',
                                    style: MyTextStyle.smallMedium.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: myGreenColor,
                                      decoration: TextDecoration.underline,
                                      decorationThickness: 1.7,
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------
  // MAIN BUILD METHOD WITH LAYOUT BUILDER FOR RESPONSIVENESS
  // ------------------------------------------------
  @override
  Widget build(BuildContext context) {
    // Same modern design approach used for the login screen
    return Scaffold(
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          if (constraints.maxWidth < 600) {
            // Narrow layout (phone)
            return Container(
              width: double.infinity,
              height: double.infinity,
              // Gradient background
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
            // Wide layout (tablets/desktop)
            return Container(
              width: double.infinity,
              height: double.infinity,
              // Gradient background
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
