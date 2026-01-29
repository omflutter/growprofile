import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:growprofile/features/store_screen/view/spin_wheel_screen.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../app_config/text.dart';

class SpecialDiscountContainer extends StatefulWidget {
  const SpecialDiscountContainer({Key? key}) : super(key: key);

  @override
  State<SpecialDiscountContainer> createState() =>
      _SpecialDiscountContainerState();
}

class _SpecialDiscountContainerState extends State<SpecialDiscountContainer> {
  bool isLoading = true;
  String? spinWheelId;
  int? minReward;
  int? maxReward;
  int? spinCost; // Price (in coins) to spin

  @override
  void initState() {
    super.initState();
    fetchSpinWheelData();
  }

  Future<void> fetchSpinWheelData() async {
    try {
      final Dio dio = Dio();
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? authToken = prefs.getString('auth_token_v2');
      final response =
          await dio.get('http://72.61.229.6/bot/index.php/get-spin-wheel',
              options: Options(headers: {
                'auth-token': authToken,
              }));
      print(response.statusCode);
      print(response.data);
      if (response.statusCode == 200 && response.data['status'] == "1") {
        var details = response.data['details'];
        setState(() {
          spinWheelId = details['id'];
          minReward = int.tryParse(details['min']) ?? 0;
          maxReward = int.tryParse(details['max']) ?? 0;
          spinCost = int.tryParse(details['coins']) ?? 0;
          isLoading = false;
        });
        print('hii this is response');
        print(response);
      } else {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      log(e.toString());
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? Container(
            height: 11.h,
            margin: EdgeInsets.symmetric(horizontal: 4.w),
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Colors.grey.shade300,
            ),
            child: Center(child: CircularProgressIndicator()),
          )
        : GestureDetector(
            onTap: () {
              // Navigate to SpinWheelScreen and pass the fetched details.
              if (spinWheelId != null &&
                  minReward != null &&
                  maxReward != null &&
                  spinCost != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SpinWheelScreen(
                      spinWheelId: spinWheelId!,
                      minReward: minReward!,
                      maxReward: maxReward!,
                      spinCost: spinCost!,
                    ),
                  ),
                );
              }
            },
            child: Container(),
            // Container(
            //   height: 11.h,
            //   margin: EdgeInsets.symmetric(horizontal: 4.w),
            //   width: double.infinity,
            //   decoration: BoxDecoration(
            //     borderRadius: BorderRadius.circular(10),
            //     gradient: LinearGradient(
            //       colors: [Colors.purple.shade800, Colors.blue.shade700],
            //     ),
            //     boxShadow: [
            //       BoxShadow(
            //         color: Colors.black.withOpacity(0.5),
            //         spreadRadius: 1,
            //         blurRadius: 3,
            //         offset: const Offset(0, 2),
            //       ),
            //     ],
            //   ),
            //   child: Center(
            //     child: Row(
            //       mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            //       children: [
            //         SizedBox(width: 2.6.w),
            //         SizedBox(
            //           height: 6.1.h,
            //           width: 6.1.h,
            //           child: Image.asset('images/winlogo.png'),
            //         ),
            //         Expanded(
            //           child: SingleChildScrollView(
            //             child: Column(
            //               crossAxisAlignment: CrossAxisAlignment.start,
            //               mainAxisAlignment: MainAxisAlignment.center,
            //               children: [
            //                 Text(
            //                   'Wins Upto 1,00,000 Credits',
            //                   style: MyTextStyle.smallMedium.copyWith(
            //                       color: Colors.white,
            //                       fontWeight: FontWeight.w500),
            //                 ),
            //                 Text(
            //                   'Min $minReward coins guaranteed',
            //                   style: MyTextStyle.smallText.copyWith(
            //                       color: Colors.white, fontSize: 15.sp),
            //                 )
            //               ],
            //             ),
            //           ),
            //         ),
            //         Container(
            //           height: 4.3.h,
            //           margin: EdgeInsets.only(left: 3.w),
            //           padding: EdgeInsets.symmetric(horizontal: 5.7.w),
            //           decoration: BoxDecoration(
            //             color: Colors.red.shade400,
            //             boxShadow: const [
            //               BoxShadow(
            //                   offset: Offset(-1, 2),
            //                   color: Colors.black54,
            //                   blurRadius: 1)
            //             ],
            //             borderRadius: BorderRadius.circular(7),
            //           ),
            //           child: Center(
            //             child: Text(
            //               '$spinCost coins',
            //               style: MyTextStyle.smallText.copyWith(
            //                   color: Colors.white,
            //                   fontWeight: FontWeight.w500,
            //                   fontSize: 15.sp),
            //             ),
            //           ),
            //         ),
            //         SizedBox(width: 3.w),
            //       ],
            //     ),
            //   ),
            // ),
          );
  }
}
