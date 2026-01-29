import 'package:flutter/material.dart';
import 'package:growprofile/app_config/text.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../app_config/colors.dart';
import 'package:growprofile/features/home_screen/widgets/my_add_coin_containers.dart';
import 'package:growprofile/features/home_screen/widgets/go_pro_screen_container.dart';
import 'package:lottie/lottie.dart';

class GoProScreen extends StatefulWidget {
  static const String routeName = 'GoProScreen';
  const GoProScreen({super.key});

  @override
  State<GoProScreen> createState() => _GoProScreenState();
}

class _GoProScreenState extends State<GoProScreen> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(child:
    Scaffold(
      body: Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w,vertical: 1.h),
        height: double.maxFinite,
        width: double.maxFinite,
        decoration: BoxDecoration(
          gradient: LinearGradient(
              colors:[ darkCyan, Colors.cyan.shade600,Colors.cyan.shade500] ,
              //[brightPurple, darkMagenta, darkPurple],
               end: Alignment.bottomCenter,
               begin: Alignment.topCenter
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    icon: Icon(Icons.cancel,color: Colors.white,size: 4.h ) ,
                    onPressed: (){},
                  ),
                ),
                
                Align(
                  alignment: Alignment.center,
                  child: SizedBox(
                      height: 20.h,
                      width: 20.h,
                      child: Lottie.asset('images/crown.json')),
                ),
                SizedBox(height: 2.h ),
          
                Text('GO Pro',style: MyTextStyle.largeText.copyWith(color: Colors.white),),
                SizedBox(height: 0.6.h ),
                showRow('Get 2X Coins in Watch Ads'),
                showRow('Get 2X in Watch Video'),
                showRow('No Earning Limits'),
                showRow('Content Maker unlimited access'),
          
                SizedBox(height: 3.4.h ),
          
          
                Text('Choose Your Plan',style: MyTextStyle.largeText.copyWith(color: Colors.white),),
                SizedBox(height: 1.2.h ),
                GoProScreenContainer(
                    creditText: '1-Day Prepaid',
                    function: (){},
                    trailingText: 'Rs 30',
                ),
                SizedBox(height: 1.6.h,),
                GoProScreenContainer(
                  creditText: 'Weekly',
                  function: (){},
                  trailingText: 'Rs 250.00/Week',
                ),
                SizedBox(height: 3.5.h),
                Padding(
                  padding: EdgeInsets.only(left: 1.w),
                  child: Text('Subscriptions are changed via Google Play Billing. Manage your subscription in App Settings. You may cancel anytime.',
                  style: MyTextStyle.smallText.copyWith(color: Colors.white, fontWeight: FontWeight.w500)
                  ),
                ),
          
                SizedBox(height: 5.h),
                Row(
                  children: [
                    TextButton(onPressed: (){}, child: Text('Privacy Policy',style: TextStyle(fontWeight: FontWeight.w500,color: Colors.white,fontSize: 18),) ),
                    Spacer(),
                    TextButton(onPressed: (){}, child: Text('Terms & Conditions',style: TextStyle(fontWeight: FontWeight.w500,color: Colors.white,fontSize: 18),) ),
                  ],
                )
          
              ],
          ),
        ),
      ),
    ));
  }
  showRow(String text){
    return Padding(
      padding: EdgeInsets.only(bottom: 0.5.h),
      child: Row(
        children: [
          Icon(Icons.arrow_circle_right ,color: Colors.yellow,size: 2.7.h,),
          SizedBox(width: 3.w),
          Expanded(child: Text(
            text, style: MyTextStyle.smallMedium.copyWith(color: Colors.white, fontSize: 16.sp),
          ))
        ],
      ),
    );
  }
}
