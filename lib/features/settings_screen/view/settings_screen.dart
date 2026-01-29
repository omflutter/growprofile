// lib/settings_screen.dart

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // For Clipboard functionality
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:growprofile/features/authentication/login_screen/login_screen.dart';
import 'package:growprofile/features/my_bottom_nav_bar/view/my_bottom_nav_bar.dart';
import 'package:growprofile/features/settings_screen/view/cancellation.dart';
import 'package:growprofile/features/settings_screen/view/contact_us.dart';
import 'package:growprofile/features/settings_screen/view/privacy_policy_screen.dart';
import 'package:growprofile/features/settings_screen/view/terms_and_conditions.dart';
import 'package:growprofile/features/settings_screen/widgets/my_contact_us_widget.dart';
import 'package:growprofile/features/settings_screen/view/raise_issue_screen.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:url_launcher/url_launcher.dart';

import '../../../../app_config/colors.dart';
import '../../../app_config/text.dart';
import '../widgets/settings_page_cards.dart';
import 'faq_screen.dart';

// For Riverpod – ensure coinsProvider is defined and imported

// import 'package:your_app/providers/coins_provider.dart'; // Uncomment and adjust this line

class SettingsScreen extends StatefulWidget {
  static const String routeName = '/settings';
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  String userId = 'Loading...';
  String userName = 'User';
  String userEmail = 'email@example.com';
  String refferalCode = 'sdf';

  // Flag to detect if user is in rating process
  bool _isRatingInProgress = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadUserData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Listen for app lifecycle changes
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // When returning from the Play Store after rating
    if (state == AppLifecycleState.resumed && _isRatingInProgress) {
      // Refresh coinsProvider using Riverpod (if using Riverpod, adjust accordingly)
      // For example: ref.refresh(coinsProvider);
      // Since this screen is a StatefulWidget, you may want to use a global provider reference or use a Consumer widget.
      // For this example, we'll just show the dialog.
      _showDialog("Congratulations!\nYou have earned 20 coins.");
      _isRatingInProgress = false;
    }
  }

  // Load user data from SharedPreferences
  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      userId = prefs.getString('id') ?? 'Not Available';
      userName = prefs.getString('name') ?? 'User';
      userEmail = prefs.getString('email') ?? 'email@example.com';
      refferalCode = prefs.getString('refferal') ?? '';
    });
  }

  void _showReferralDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          child: Padding(
            padding: EdgeInsets.all(2.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Referral Code",
                  style: MyTextStyle.mediumText.copyWith(
                    fontWeight: FontWeight.bold,
                    color: myGreenColor,
                  ),
                ),
                SizedBox(height: 2.h),
                Container(
                  padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 2.w),
                  decoration: BoxDecoration(
                    border: Border.all(color: myGreenColor),
                    borderRadius: BorderRadius.circular(1.h),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        refferalCode.isNotEmpty ? refferalCode : 'No Code',
                        style: MyTextStyle.mediumText.copyWith(
                          color: Colors.blue.shade400,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      IconButton(
                        icon: Icon(
                          Icons.copy,
                          color: Colors.grey.shade600,
                          size: 2.5.h,
                        ),
                        onPressed: _copyReferralCode,
                        tooltip: 'Copy Referral Code',
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Earn 15 coins for each referral! Simply share your referral code with your friends or family and earn 15 coins.",
                  textAlign: TextAlign.center,
                  style: MyTextStyle.smallMedium,
                ),
                SizedBox(height: 2.h),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text("Close"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: myGreenColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(2.h),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // New function: Rate Us API handling
  Future<void> _rateApp() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = prefs.getString('auth_token_v2');
    Dio dio = Dio();
    try {
      final response = await dio.get(
        'http://72.61.229.6/bot/index.php/has-rated',
        options: Options(
          headers: {
            'auth-token': authToken ?? '',
          },
        ),
      );
      if (response.statusCode == 200) {
        final data = response.data;
        // Check if the user has already rated the app
        if (data["status"] == "0") {
          if (data["message"].toString().toLowerCase() ==
              "user has rated the app") {
            _showDialog("You have already rated the app.");
          } else {
            _showDialog(data["message"]);
          }
        } else if (data["status"] == "1") {
          // Rating action should redirect user to the Play Store link
          _isRatingInProgress = true;
          final ratingUrl =
              "https://play.google.com/store/apps/details?id=com.ksinfosoft.mrgrowprofilepro&pcampaignid=web_share";
          if (await canLaunch(ratingUrl)) {
            await launch(ratingUrl);
          } else {
            _showDialog("Could not launch the rating page.");
          }
        } else {
          _showDialog(data["message"]);
        }
      } else {
        _showDialog("Error: ${response.statusCode}");
      }
    } catch (e) {
      _showDialog("Error: $e");
    }
  }

  // Logout function
  Future<void> _logout() async {
    try {
      // Sign out from Firebase
      await FirebaseAuth.instance.signOut();
      await GoogleSignIn().signOut();

      // Clear SharedPreferences
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      // Navigate to Login Screen
      context.go(LoginScreen.routeName);
    } catch (e) {
      // Handle logout errors if any
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error during logout: $e')),
      );
    }
  }

  // Function to copy referral code to clipboard
  Future<void> _copyReferralCode() async {
    if (refferalCode.isNotEmpty) {
      await Clipboard.setData(ClipboardData(text: refferalCode));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Referral code copied to clipboard!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No referral code to copy.')),
      );
    }
  }

  // Helper function to show a dialog with a message
  void _showDialog(String message) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Alert", style: TextStyle(fontWeight: FontWeight.bold)),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("OK"),
            )
          ],
        );
      },
    );
  }

  // ... (other functions like _checkForUpdate, _contactOnWhatsApp remain unchanged)

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.grey[200],
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: myLightGreyColor,
          centerTitle: true,
          title: Text(
            'Settings',
            style: MyTextStyle.mediumLarge.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 2.h),
              // User Profile Section
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 5.w),
                decoration: BoxDecoration(
                  color: myGreenColor,
                  borderRadius: BorderRadius.circular(2.h),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 4.h,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.person,
                        size: 4.h,
                        color: myGreenColor,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      userName,
                      style: MyTextStyle.largeText.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      userEmail,
                      style: MyTextStyle.smallMedium.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 3.h),
              // Settings Options
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Column(
                  children: [
                    SettingsPageCard(
                      title: 'Raise Issue',
                      icon: Icons.report_problem,
                      onTap: () {
                        context.go(
                          '${MyBottomNavigationBar.routeName}/${RaiseIssueScreen.routeName}',
                        );
                      },
                    ),
                    SettingsPageCard(
                      title: 'Contact Us',
                      icon: Icons.contact_mail,
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          builder: (context) {
                            return MyContactUsWidget();
                          },
                        );
                      },
                    ),
                    SettingsPageCard(
                      title: 'FAQ',
                      icon: Icons.question_answer,
                      onTap: () {
                        context.go(
                          '${MyBottomNavigationBar.routeName}/${FAQScreen.routeName}',
                        );
                      },
                    ),
                    SettingsPageCard(
                      title: 'Privacy Policy',
                      icon: Icons.privacy_tip,
                      onTap: () {
                        context.go(
                          '${MyBottomNavigationBar.routeName}/${PrivacyPolicyScreen.routeName}',
                        );
                      },
                    ),
                    SettingsPageCard(
                      title: 'Terms And Condtions',
                      icon: Icons.privacy_tip,
                      onTap: () {
                        context.go(
                          '${MyBottomNavigationBar.routeName}/${TermsAndConditionsScreen.routeName}',
                        );
                      },
                    ),
                    SettingsPageCard(
                      title: 'Refund and Return',
                      icon: Icons.privacy_tip,
                      onTap: () {
                        context.go(
                          '${MyBottomNavigationBar.routeName}/${RefundReturnPolicyScreen.routeName}',
                        );
                      },
                    ),
                    SettingsPageCard(
                      title: 'Contact Us',
                      icon: Icons.person_2,
                      onTap: () {
                        context.go(
                          '${MyBottomNavigationBar.routeName}/${ContactUsScreen.routeName}',
                        );
                      },
                    ),
                    SettingsPageCard(
                      title: 'Cancellation, Refund and Return',
                      icon: Icons.privacy_tip,
                      onTap: () {
                        context.go(
                          '${MyBottomNavigationBar.routeName}/${RefundReturnPolicyScreen.routeName}',
                        );
                      },
                    ),
                    // Referral Code Card
                    GestureDetector(
                      onTap: _showReferralDialog,
                      child: Container(
                        width: double.infinity,
                        margin: EdgeInsets.symmetric(vertical: 1.h),
                        padding: EdgeInsets.symmetric(
                            vertical: 1.5.h, horizontal: 2.6.w),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2.h),
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              spreadRadius: 1,
                              blurRadius: 5,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.perm_identity,
                              color: myGreenColor,
                              size: 3.h,
                            ),
                            SizedBox(width: 3.w),
                            Expanded(
                              child: Text(
                                'My Referral Code',
                                style: MyTextStyle.mediumText.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: myGreenColor,
                              size: 2.h,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // New Rate Us Card
                    GestureDetector(
                      onTap: _rateApp,
                      child: Container(
                        width: double.infinity,
                        margin: EdgeInsets.symmetric(vertical: 1.h),
                        padding: EdgeInsets.symmetric(
                            vertical: 1.5.h, horizontal: 2.6.w),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2.h),
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              spreadRadius: 1,
                              blurRadius: 5,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 3.h,
                            ),
                            SizedBox(width: 3.w),
                            Expanded(
                              child: Text(
                                'Rate us 5 stars & Earn 20 coins',
                                style: MyTextStyle.mediumText.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.amber,
                              size: 2.h,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // App Version Display
                    Container(
                      width: double.infinity,
                      margin: EdgeInsets.symmetric(vertical: 1.h),
                      padding: EdgeInsets.symmetric(
                          vertical: 1.5.h, horizontal: 2.6.w),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2.h),
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            spreadRadius: 1,
                            blurRadius: 5,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info,
                            color: myGreenColor,
                            size: 3.h,
                          ),
                          SizedBox(width: 3.w),
                          Expanded(
                            child: Text(
                              'Version',
                              style: MyTextStyle.mediumText.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Text(
                            '1.0.0',
                            style: MyTextStyle.smallMedium.copyWith(
                              fontWeight: FontWeight.w500,
                              color: Colors.blue.shade400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 4.h),
                    // Logout Button
                    ElevatedButton.icon(
                      onPressed: _logout,
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.redAccent,
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.w, vertical: 1.5.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(2.h),
                        ),
                      ),
                      icon: Icon(Icons.logout, size: 3.h),
                      label: Text(
                        'Logout',
                        style: MyTextStyle.mediumText.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 18.sp,
                        ),
                      ),
                    ),
                    SizedBox(height: 3.h),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
