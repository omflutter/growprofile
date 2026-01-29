import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:growprofile/features/splash_screen/splash_screen_controller/splash_screen_controller.dart';
import 'package:growprofile/features/splash_screen/view/on_boarding_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../app_config/colors.dart';
import '../../my_bottom_nav_bar/view/my_bottom_nav_bar.dart';

class SplashScreen extends ConsumerStatefulWidget {
  static const String routeName = '/';
  const SplashScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Future<void> checkAuthToken() async {
    try {
      SharedPreferences auth_prefs = await SharedPreferences.getInstance();
      String? authToken = auth_prefs.getString('auth_token_v2');
      print(authToken);
      // Wait for 3 seconds and then navigate
      Timer(const Duration(seconds: 3), () {
        try {
          if (authToken != null && authToken.isNotEmpty) {
            context.go(MyBottomNavigationBar.routeName);
            //context.go(OnboardingScreen.routeName);
          } else {
            context.go(OnboardingScreen.routeName);
          }
        } catch (e, stack) {
          // Catch navigation errors specifically
          showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: const Text('Navigation Error'),
                content: Text('Error: $e\n\nStack: $stack'),
                actions: [
                  TextButton(
                    onPressed: () {
                      // Retry or default to onboarding on failure
                      context.go(OnboardingScreen.routeName);
                    },
                    child: const Text('Retry / Go to Onboarding'),
                  ),
                ],
              );
            },
          );
        }
      });
    } catch (e, stack) {
      // Catch SharedPreference or other init errors
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Initialization Error'),
            content: Text('Error: $e\n\nStack: $stack'),
          );
        },
      );
    }
  }

  @override
  void initState() {
    super.initState();
    checkAuthToken();
  }

  @override
  Widget build(BuildContext context) {
    var splashData = ref.read(splashControllerProvider);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(statusBarColor: myLightGreyColor),
      child: Scaffold(
        backgroundColor: myLightGreyColor,
        body: Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('images/logo.png'),
              CircularProgressIndicator(color: Colors.black),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Reset the status bar color to its original color when the widget is disposed
    SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(statusBarColor: Colors.transparent));
    super.dispose();
  }
}
