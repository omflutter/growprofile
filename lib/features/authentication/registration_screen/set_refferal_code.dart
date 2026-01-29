// set_referral_code_screen.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:growprofile/features/my_bottom_nav_bar/view/my_bottom_nav_bar.dart';
import 'package:growprofile/widgets/my_scaffold_messenger.dart';
import 'package:http/http.dart' as http;
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app_config/colors.dart';
import '../../../app_config/text.dart';

class SetReferralCodeScreen extends StatefulWidget {
  static const String routeName = '/setReferralCode';
  const SetReferralCodeScreen({Key? key}) : super(key: key);

  @override
  State<SetReferralCodeScreen> createState() => _SetReferralCodeScreenState();
}

class _SetReferralCodeScreenState extends State<SetReferralCodeScreen> {
  TextEditingController referralCodeController = TextEditingController();

  bool _isLoading = false;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Function to add referral code
  Future<void> _addReferralCode() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        String? authToken = prefs.getString('auth_token_v2');

        if (authToken == null || authToken.isEmpty) {
          CustomSnackbar.show(context, 'Authentication token not found.');
          return;
        }

        final response = await http.post(
          Uri.parse('http://72.61.229.6/bot/index.php/add-referral-code'),
          headers: {
            'auth-token': authToken,
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: {
            'referral_code': referralCodeController.text.trim(),
          },
        );

        if (response.statusCode == 200) {
          final Map<String, dynamic> responseData = json.decode(response.body);
          if (responseData['status'] == '1') {
            // Update referral code in SharedPreferences
            prefs.setString('refferal', referralCodeController.text.trim());

            // Show success message
            CustomSnackbar.show(context, responseData['message']);

            // Navigate to main application screen
            context.go(MyBottomNavigationBar.routeName);
          } else {
            // Show error message from API
            CustomSnackbar.show(context, responseData['message']);
          }
        } else {
          // Handle non-200 responses
          CustomSnackbar.show(context, 'Failed to add referral code.');
        }
      } catch (e) {
        CustomSnackbar.show(context, 'An error occurred: $e');
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Function to skip setting referral code
  void _skipSettingReferralCode() {
    context.go(MyBottomNavigationBar.routeName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Set Referral Code',
          style: MyTextStyle.mediumLarge.copyWith(
            color: Colors.black,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: myLightGreyColor,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: _skipSettingReferralCode,
        ),
      ),
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus(); // Dismiss keyboard on tap outside
        },
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Optional: Add a logo or image
                Image.asset(
                  'images/logo.png',
                  height: 20.h,
                ),
                SizedBox(height: 3.h),
                // Instruction Text
                Text(
                  'Enter Your Refferal Code',
                  style: MyTextStyle.largeText.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 3.h),
                // Referral Code Form
                Form(
                  key: _formKey,
                  child: TextFormField(
                    controller: referralCodeController,
                    decoration: InputDecoration(
                      labelText: 'Referral Code',
                      hintText: 'Enter your referral code',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(1.4.h),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(1.4.h),
                        borderSide: BorderSide(color: myGreenColor),
                      ),
                      prefixIcon:
                          Icon(Icons.card_giftcard, color: myGreenColor),
                    ),
                    cursorColor: myGreenColor,
                    style: MyTextStyle.smallMedium.copyWith(
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a referral code or skip.';
                      }
                      // Add any additional validation if necessary
                      return null;
                    },
                  ),
                ),
                SizedBox(height: 3.h),
                // Submit Button
                ElevatedButton(
                  onPressed: _isLoading ? null : _addReferralCode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: myGreenColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(1.3.h),
                    ),
                    padding:
                        EdgeInsets.symmetric(horizontal: 30.w, vertical: 1.5.h),
                  ),
                  child: _isLoading
                      ? SizedBox(
                          height: 3.h,
                          width: 3.h,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          "Set Referral Code",
                          style: MyTextStyle.mediumText
                              .copyWith(color: Colors.white),
                        ),
                ),
                SizedBox(height: 2.h),
                // Skip Button
                TextButton(
                  onPressed: _skipSettingReferralCode,
                  child: Text(
                    "Skip",
                    style: MyTextStyle.smallMedium.copyWith(
                      color: myGreenColor,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
