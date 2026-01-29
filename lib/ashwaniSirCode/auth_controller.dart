//
//
//
// import 'package:flutter/material.dart';
//
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
//
// import 'package:shared_preferences/shared_preferences.dart';
//
// import 'auth_repo.dart';
//
// final authControllerProvider = Provider((ref) {
//   final authRepositry = ref.watch(authRepositryProvider);
//   return AuthController(authRepositry: authRepositry, ref: ref);
// });
//
// class AuthController {
//   final AuthRepo authRepositry;
//   final ProviderRef ref;
//   AuthController({required this.authRepositry, required this.ref});
//
//   LoginSuccessModel? userData;
//   // authRepositry.login(phoneNumber, context);
//  // ************ LOGIN CONTROLLER ***********************
//
//   TextEditingController phoneController = TextEditingController();
//   void login(BuildContext context) {
//     if (phoneController.text.isNotEmpty) {
//       EasyLoading.show(status: 'Sending OTP...');
//       authRepositry.login(phoneController.text, context).then((value) {
//         EasyLoading.dismiss();
//         if (value!.status.toString() == "1") {
//           Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => const OtpVerificationScreen(),
//               ));
//           // context.go('/login/otpVerification');
//
//           MyToast.infoToast(value.details.otp.toString(), context);
//         } else {
//           EasyLoading.dismiss();
//           MyToast.failToast(value.message, context);
//         }
//       });
//     } else {
//       EasyLoading.dismiss();
//       MyToast.failToast('Enter Phone Number', context);
//     }
//   }
//
// // ***************** VERIFY OTP ******************
//   String? userOtp;
//   String? oldPin;
//   String? newPin;
//   String? confirmNewPin;
//
//   defaultPinTheme(BuildContext context) {
//     return PinTheme(
//       width: 56,
//       height: 56,
//       textStyle: TextStyle(
//           fontSize: 20,
//           color: Theme.of(context).canvasColor,
//           fontWeight: FontWeight.w600),
//       decoration: BoxDecoration(
//         border: Border.all(color: Theme.of(context).canvasColor, width: 2),
//         borderRadius: BorderRadius.circular(8),
//       ),
//     );
//   }
//
//   focusedPinTheme(BuildContext context) {
//     return PinTheme(
//       width: 56,
//       height: 56,
//       textStyle: TextStyle(
//           fontSize: 20,
//           color: Theme.of(context).canvasColor,
//           fontWeight: FontWeight.w600),
//       decoration: BoxDecoration(
//         border: Border.all(color: Theme.of(context).canvasColor, width: 2),
//         borderRadius: BorderRadius.circular(8),
//       ),
//     ).copyDecorationWith(
//       border: Border.all(color: Theme.of(context).canvasColor),
//       borderRadius: BorderRadius.circular(8),
//     );
//   }
//
//   submittedPinTheme(BuildContext context) {
//     return PinTheme(
//       width: 56,
//       height: 56,
//       textStyle: TextStyle(
//           fontSize: 20,
//           color: Theme.of(context).canvasColor,
//           fontWeight: FontWeight.w600),
//       decoration: BoxDecoration(
//         border: Border.all(color: Theme.of(context).canvasColor, width: 2),
//         borderRadius: BorderRadius.circular(8),
//       ),
//     ).copyWith(
//       decoration: PinTheme(
//         width: 56,
//         height: 56,
//         textStyle: TextStyle(
//             fontSize: 20,
//             color: Theme.of(context).canvasColor,
//             fontWeight: FontWeight.w600),
//         decoration: BoxDecoration(
//           border: Border.all(color: Theme.of(context).canvasColor, width: 2),
//           borderRadius: BorderRadius.circular(8),
//         ),
//       ).decoration!.copyWith(
//             color: Theme.of(context).scaffoldBackgroundColor,
//           ),
//     );
//   }
//
//   void verifyOtp(BuildContext context) async {
//     final app_config = ref.watch(commonControllerProvider);
//     final prefs = await SharedPreferences.getInstance();
//     EasyLoading.show(status: 'Verifiying...');
//     authRepositry
//         .verifyOtp(phoneController.text, userOtp!, context)
//         .then((value) async {
//       EasyLoading.dismiss();
//       print(value!.status);
//       if (value.status == "1") {
//         prefs.setString('phone', phoneController.text);
//         prefs.setBool('isLoggedIn', true);
//         prefs.setString('auth_token_v2', value.details.authToken.toString());
//
//         userData = value;
//
//         await app_config
//             .getRetailerDetail(context, value.details.authToken.toString())
//             .then((value) {
//           print(1);
//         }).whenComplete(() {
//           print(2);
//           context.go('/bottomNav');
//         });
//       } else if (value.status == "2") {
//         EasyLoading.dismiss();
//         Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(
//               builder: (context) => RegisterFormScreen(
//                 phoneNumber: phoneController.text,
//               ),
//             ));
//       } else {
//         EasyLoading.dismiss();
//         MyToast.failToast('Incorrect OTP', context);
//       }
//     });
//   }
//
//
// // ******************** REGISTERATION ********************
//   void logout(String authToken, BuildContext context) {
//     EasyLoading.show(status: 'Logging out...');
//     authRepositry.logout(authToken, context).then((value) async {
//       // Clearing all data from shared preferences
//       final prefs = await SharedPreferences.getInstance();
//       prefs.clear().then((value) {
//         EasyLoading.dismiss();
//         context.go('/');
//       });
//     });
//   }
// }
