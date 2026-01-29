import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app_config/colors.dart';
import '../../../app_config/text.dart';

class ContactUsScreen extends StatelessWidget {
  static const String routeName = 'ContactUsScreen';

  const ContactUsScreen({super.key});

  // Function to open email app
  void _sendEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'info@mritservices.com',
    );
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      debugPrint('Could not open email app');
    }
  }

  // Function to open WhatsApp chat
  void _openWhatsApp() async {
    final Uri whatsappUri = Uri.parse('https://wa.me/918999808509');
    if (await canLaunchUrl(whatsappUri)) {
      await launchUrl(whatsappUri);
    } else {
      debugPrint('Could not open WhatsApp');
    }
  }

  // Function to make a phone call
  void _makePhoneCall() async {
    final Uri phoneUri = Uri(scheme: 'tel', path: '+918999808509');
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      debugPrint('Could not make the phone call');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          iconTheme: const IconThemeData(color: Colors.white),
          title: Text(
            'Contact Us',
            style: MyTextStyle.mediumLarge.copyWith(
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          backgroundColor: myLightGreyColor,
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 3.5.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 2.h),

              // Contact Information Title
              Text(
                'Get in Touch',
                style: MyTextStyle.mediumLarge.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 3.h),

              // Phone Number Section
              GestureDetector(
                onTap: _makePhoneCall,
                child: Row(
                  children: [
                    Icon(Icons.phone, color: myGreenColor, size: 3.h),
                    SizedBox(width: 3.w),
                    Text(
                      '+91 8999808509',
                      style: MyTextStyle.smallMedium.copyWith(
                        fontWeight: FontWeight.w500,
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 2.h),

              // WhatsApp Section
              GestureDetector(
                onTap: _openWhatsApp,
                child: Row(
                  children: [
                    Icon(Icons.call, color: Colors.green, size: 3.h),
                    SizedBox(width: 3.w),
                    Text(
                      '+91 8999808509 (WhatsApp)',
                      style: MyTextStyle.smallMedium.copyWith(
                        fontWeight: FontWeight.w500,
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 2.h),

              // Email Section
              GestureDetector(
                onTap: _sendEmail,
                child: Row(
                  children: [
                    Icon(Icons.email, color: Colors.red, size: 3.h),
                    SizedBox(width: 3.w),
                    Text(
                      'info@mritservices.com',
                      style: MyTextStyle.smallMedium.copyWith(
                        fontWeight: FontWeight.w500,
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 3.h),

              // Additional Information
              Text(
                'Feel free to reach out to us via phone, WhatsApp, or email. We are happy to assist you!',
                style: MyTextStyle.smallMedium.copyWith(
                  color: Colors.black87,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
