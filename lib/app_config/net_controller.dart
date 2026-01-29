//
//
//
// import 'package:connectivity/connectivity.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:growprofile/widgets/my_scaffold_messenger.dart';
// import 'package:responsive_sizer/responsive_sizer.dart';
//
//
//
//
// class NetController extends ChangeNotifier{
//   final Connectivity  connectivity = Connectivity();
//   late BuildContext context;
//
//   void onIt(){
//       connectivity.onConnectivityChanged.listen((event) {
//         if(event == ConnectivityResult.none){
//           Stack(
//             children: [
//               Positioned(
//                 bottom: 3.h,
//                 left: 0,
//                 right: 0,
//                 child: Container(
//                   height: 6.h,
//                   margin: EdgeInsets.symmetric(horizontal: 5.w),
//                   decoration: BoxDecoration(
//                     color: Colors.black87,
//                     borderRadius: BorderRadius.circular(100),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(Icons.wifi_off_rounded, color: Colors.red.shade700),
//                       Text(
//                         '     Please check your internet connection',
//                         style: TextStyle(color: Colors.white),
//                       )
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           );
//         }
//         else{
//           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('aman'))).close;
//         }
//        }
//       );
//   }
// }