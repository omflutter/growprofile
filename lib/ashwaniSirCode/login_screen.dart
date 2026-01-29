// import 'package:bhagya_ud_retailer/app_config/app_config.dart';
// import 'package:bhagya_ud_retailer/commons/theme/my_images.dart';
// import 'package:bhagya_ud_retailer/commons/theme/styles.dart';
// import 'package:bhagya_ud_retailer/features/auth/controller/auth_controller.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter/widgets.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:gap/gap.dart';
// import 'package:responsive_sizer/responsive_sizer.dart';
//
// import 'auth_controller.dart';
//
// class LoginScreen extends ConsumerStatefulWidget {
//   const LoginScreen({super.key});
//
//   @override
//   ConsumerState<ConsumerStatefulWidget> createState() => _LoginScreenState();
// }
//
// class _LoginScreenState extends ConsumerState<LoginScreen> {
//   @override
//   Widget build(BuildContext context) {
//     var authData = ref.read(authControllerProvider);
//
//     return Scaffold(
//       body: Center(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Image.asset(
//               MyImages.logo,
//               height: 80,
//             ),
//             const Gap(30),
//             Text(
//               'Enter your mobile\nnumber',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 color: Theme.of(context).canvasColor,
//                 fontSize: 28,
//                 fontFamily: AppConfig.appFont,
//                 fontWeight: FontWeight.w700,
//                 height: 1,
//               ),
//             ),
//             const Gap(20),
//             Text(
//               'We will send you a verification code',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 color: const Color(0xFF969899),
//                 fontSize: 16,
//                 fontFamily: AppConfig.appFont,
//                 fontWeight: FontWeight.w500,
//                 height: 0,
//               ),
//             ),
//             const Gap(20),
//             SizedBox(
//               // width: 80.w,
//               child: Align(
//                 alignment: Alignment.center,
//                 child: Row(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   mainAxisSize: MainAxisSize.min,
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Spacer(),
//                     Text(
//                       '+91',
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         color: Theme.of(context).canvasColor,
//                         fontSize: 24,
//                         fontFamily: AppConfig.appFont,
//                         fontWeight: FontWeight.w700,
//                         height: 0,
//                       ),
//                     ),
//                     Container(
//                       margin: const EdgeInsets.all(10),
//                       height: 40,
//                       width: 2,
//                       color: Theme.of(context).canvasColor,
//                     ),
//                     SizedBox(
//                       width: 210,
//                       child: TextFormField(
//                         controller: authData.phoneController,
//                         onTapOutside: (event) {
//                           FocusScope.of(context).unfocus();
//                         },
//                         inputFormatters: [
//                           FilteringTextInputFormatter.digitsOnly,
//                         ],
//                         keyboardType: TextInputType.phone,
//                         style: TextStyle(
//                           color: Theme.of(context).canvasColor,
//                           fontSize: 22,
//                           fontFamily: AppConfig.appFont,
//                           fontWeight: FontWeight.w700,
//                         ),
//                         decoration: InputDecoration.collapsed(
//                           hintText: '(000) 000-00-00',
//                           hintStyle: TextStyle(
//                             color: const Color(0xFFE0E0E0),
//                             fontSize: 22,
//                             fontFamily: AppConfig.appFont,
//                             fontWeight: FontWeight.w700,
//                           ),
//                         ),
//                       ),
//                     ),
//                     const Spacer(),
//                   ],
//                 ),
//               ),
//             ),
//             const Gap(20),
//             SizedBox(
//               width: 80.w,
//               child: ElevatedButton(
//                 onPressed: () {
//                   authData.login(context);
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Styles.secondary,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(100),
//                   ),
//                   minimumSize: Size(80.w, 50),
//                 ),
//                 child: Text(
//                   'Continue',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 16,
//                     fontFamily: AppConfig.appFont,
//                     fontWeight: FontWeight.w700,
//                     height: 0,
//                   ),
//                 ),
//               ),
//             ),
//             const Gap(20),
//             SizedBox(
//               width: 80.w,
//               child: Text.rich(
//                 TextSpan(
//                   children: [
//                     TextSpan(
//                       text:
//                           'By clicking on “Continue” you are agreeing to our ',
//                       style: TextStyle(
//                         color: const Color(0xFFA8A8AA),
//                         fontSize: 16,
//                         fontFamily: AppConfig.appFont,
//                         fontWeight: FontWeight.w500,
//                         height: 0,
//                       ),
//                     ),
//                     TextSpan(
//                       text: 'terms of use ',
//                       style: TextStyle(
//                         color: const Color(0xFF5D5FEF),
//                         fontSize: 16,
//                         fontFamily: AppConfig.appFont,
//                         fontWeight: FontWeight.w500,
//                         decoration: TextDecoration.underline,
//                         height: 0,
//                       ),
//                     ),
//                   ],
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }
