import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:growprofile/features/authentication/login_screen/login_screen.dart';
import 'package:growprofile/features/authentication/registration_screen/set_refferal_code.dart';
import 'package:growprofile/features/home_screen/view/add_coins_screen.dart';
import 'package:growprofile/features/home_screen/view/content_maker_screen.dart';
import 'package:growprofile/features/home_screen/view/go_pro_screen.dart';
import 'package:growprofile/features/my_bottom_nav_bar/view/my_bottom_nav_bar.dart';
import 'package:growprofile/features/settings_screen/view/cancellation.dart';
import 'package:growprofile/features/settings_screen/view/contact_us.dart';
import 'package:growprofile/features/settings_screen/view/faq_screen.dart';
import 'package:growprofile/features/settings_screen/view/privacy_policy_screen.dart';
import 'package:growprofile/features/settings_screen/view/raise_issue_screen.dart';
import 'package:growprofile/features/settings_screen/view/terms_and_conditions.dart';
import 'package:growprofile/features/splash_screen/view/on_boarding_screen.dart';

import '../features/authentication/registration_screen/registration_screen.dart';
import '../features/splash_screen/view/splash_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

GoRouter routes = GoRouter(
    navigatorKey: navigatorKey,
    debugLogDiagnostics: true,
    initialLocation: SplashScreen.routeName,
    routes: [
      GoRoute(
        path: SplashScreen.routeName,
        builder: (context, state) {
          return SplashScreen();
        },
      ),

      // GoRoute(
      //   path: Page1.routeName,
      //   builder: (context, state) {
      //     return Page1();
      //   },
      // ),

      GoRoute(
        path: OnboardingScreen.routeName,
        builder: (context, state) {
          return OnboardingScreen();
        },
      ),

      GoRoute(
        path: LoginScreen.routeName,
        builder: (context, state) {
          return LoginScreen();
        },
      ),

      GoRoute(
        path: RegistrationScreen.routeName,
        builder: (context, state) {
          return RegistrationScreen();
        },
      ),

      GoRoute(
          path: MyBottomNavigationBar.routeName,
          builder: (context, state) {
            return MyBottomNavigationBar();
          },
          routes: [
            GoRoute(
              path: ContentMakerScreen.routeName,
              builder: (context, state) {
                return ContentMakerScreen();
              },
            ),
            GoRoute(
              path: RaiseIssueScreen.routeName,
              builder: (context, state) {
                return RaiseIssueScreen();
              },
            ),
            GoRoute(
              path: FAQScreen.routeName,
              builder: (context, state) {
                return FAQScreen();
              },
            ),
            GoRoute(
              path: PrivacyPolicyScreen.routeName,
              builder: (context, state) {
                return PrivacyPolicyScreen();
              },
            ),
            GoRoute(
              path: TermsAndConditionsScreen.routeName,
              builder: (context, state) {
                return TermsAndConditionsScreen();
              },
            ),
            GoRoute(
              path: RefundReturnPolicyScreen.routeName,
              builder: (context, state) {
                return RefundReturnPolicyScreen();
              },
            ),
            GoRoute(
              path: ContactUsScreen.routeName,
              builder: (context, state) {
                return ContactUsScreen();
              },
            ),
            GoRoute(
                path: AddCoinsScreen.routeName,
                builder: (context, state) {
                  return AddCoinsScreen();
                },
                routes: [
                  GoRoute(
                    path: GoProScreen.routeName,
                    builder: (context, state) {
                      return GoProScreen();
                    },
                  ),
                ]),
          ]),
      GoRoute(
        path: SetReferralCodeScreen.routeName,
        builder: (context, state) {
          return SetReferralCodeScreen();
        },
      ),
    ]);
