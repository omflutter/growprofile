import 'package:flutter/material.dart';
import 'package:growprofile/app_config/text.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../../../app_config/colors.dart';
import '../widgets/my_faq_container.dart';




class FAQScreen extends StatelessWidget {
  static const String routeName = 'FAQScreen';
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: true,
            iconTheme: IconThemeData(color: Colors.white),
            backgroundColor: myLightGreyColor,

            title:  Text(
              'FAQ',
              style: MyTextStyle.mediumLarge.copyWith(color: Colors.white, fontWeight: FontWeight.w500),
            ),
          ),
        body: ListView(
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          children: [
            SizedBox(height: 3.h,),
            My_Faq_Container(
              question: 'How do I reset my password?',
              answer: 'To reset your password, go to the login page and click on the "Forgot Password" link. Follow the instructions to reset your password.',
            ),
            My_Faq_Container(
              question: 'Can I change my username?',
              answer: 'No, usernames cannot be changed once they are set. However, you can create a new account with a different username.',
            ),
            // Add more FAQItems as needed
          ],
        ),
      ),
    );
  }
}

