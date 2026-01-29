import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../../app_config/colors.dart';
import '../../../app_config/text.dart';

class RefundReturnPolicyScreen extends StatelessWidget {
  static const String routeName = 'RefundReturnPolicyScreen';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          iconTheme: const IconThemeData(color: Colors.white),
          title: Text(
            'Refund & Return Policy',
            style: MyTextStyle.mediumLarge.copyWith(
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          backgroundColor: myLightGreyColor,
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 3.5.w),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 2.h),

                // Last updated section
                Text(
                  'Last updated on Sep 24 2024',
                  style: MyTextStyle.smallMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[700],
                  ),
                ),

                SizedBox(height: 2.h),

                // Refund & Return Policy content
                Text(
                  '''No cancellations & refunds are entertained.''',
                  style: MyTextStyle.smallMedium.copyWith(
                    color: Colors.black87,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.justify,
                ),

                SizedBox(height: 3.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
