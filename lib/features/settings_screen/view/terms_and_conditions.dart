import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../../app_config/colors.dart';
import '../../../app_config/text.dart';

class TermsAndConditionsScreen extends StatelessWidget {
  static const String routeName = 'TermsAndConditionsScreen';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          iconTheme: const IconThemeData(color: Colors.white),
          title: Text(
            'Terms and Conditions',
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

                // Terms & Conditions content
                Text(
                  '''For the purpose of these Terms and Conditions, The term "we", "us", "our" used anywhere on this page shall mean M R IT SERVICES, whose registered/operational office is Flat No 402, Gold Building A 356 4/1/2, Rakshak Nagar Pune MAHARASHTRA 411014 . "you", “your”, "user", “visitor” shall mean any natural or legal person who is visiting our website and/or agreed to purchase from us.

Your use of the website and/or purchase from us are governed by following Terms and Conditions:

The content of the pages of this website is subject to change without notice.

Neither we nor any third parties provide any warranty or guarantee as to the accuracy, timeliness, performance, completeness or suitability of the information and materials found or offered on this website for any particular purpose. You acknowledge that such information and materials may contain inaccuracies or errors and we expressly exclude liability for any such inaccuracies or errors to the fullest extent permitted by law.

Your use of any information or materials on our website and/or product pages is entirely at your own risk, for which we shall not be liable. It shall be your own responsibility to ensure that any products, services or information available through our website and/or product pages meet your specific requirements.

Our website contains material which is owned by or licensed to us. This material includes, but are not limited to, the design, layout, look, appearance and graphics. Reproduction is prohibited other than in accordance with the copyright notice, which forms part of these terms and conditions.

All trademarks reproduced in our website which are not the property of, or licensed to, the operator are acknowledged on the website.

Unauthorized use of information provided by us shall give rise to a claim for damages and/or be a criminal offense.

From time to time our website may also include links to other websites. These links are provided for your convenience to provide further information.

You may not create a link to our website from another website or document without M R IT SERVICES’s prior written consent.

Any dispute arising out of use of our website and/or purchase with us and/or any engagement with us is subject to the laws of India.

We shall be under no liability whatsoever in respect of any loss or damage arising directly or indirectly out of the decline of authorization for any transaction, on account of the cardholder having exceeded the preset limit mutually agreed by us with our acquiring bank from time to time.
                  ''',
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
