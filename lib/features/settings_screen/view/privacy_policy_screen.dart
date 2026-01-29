import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../../app_config/colors.dart';
import '../../../app_config/text.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  static const String routeName = 'PrivacyPolicyScreen';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          iconTheme: IconThemeData(color: Colors.white),
          title: Text('Privacy Policy',style: MyTextStyle.mediumLarge.copyWith(fontWeight: FontWeight.w500,color: Colors.white),),
          backgroundColor: myLightGreyColor,
        ),
        body: Padding(
          padding: EdgeInsets.symmetric( horizontal: 3.5.w ),
          child: SingleChildScrollView  (
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                SizedBox(height: 2.h),
                Text( 'At M R Grow Profile, we take your privacy seriously. We are committed to protecting any personal information you provide to us. This Privacy Policy outlines how we collect, use, and safeguard your data when you use our services. We may collect certain personal information, such as your name, email address, and contact details, to provide you with better service and improve your user experience. Rest assured, we will never share or sell your personal information to third parties without your consent. Your privacy and trust are of utmost importance to us.',
                  style: MyTextStyle.smallMedium ),

                SizedBox(height: 2.h),
                Text( 'At M R Grow Profile, we take your privacy seriously. We are committed to protecting any personal information you provide to us. This Privacy Policy outlines how we collect, use, and safeguard your data when you use our services. We may collect certain personal information, such as your name, email address, and contact details, to provide you with better service and improve your user experience. Rest assured, we will never share or sell your personal information to third parties without your consent. Your privacy and trust are of utmost importance to us.',
                    style: MyTextStyle.smallMedium ),


              ],
            ),
          ),
        ),
      ),
    );
  }
}
