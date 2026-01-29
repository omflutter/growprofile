import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growprofile/app_config/text.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class MyContactUsWidget extends ConsumerStatefulWidget {
  const MyContactUsWidget({super.key});

  @override
  ConsumerState<MyContactUsWidget> createState() => _MyContactUsWidgetState();
}

class _MyContactUsWidgetState extends ConsumerState<MyContactUsWidget> {
  /// Opens WhatsApp using the specified URL scheme.
  Future<void> _contactOnWhatsApp() async {
    // WhatsApp number without '+' and any spaces or dashes.
    final String phoneNumber = "918999808509";
    // URL scheme to open WhatsApp with a pre-filled message.
    final String whatsappUrl = "https://wa.me/$phoneNumber?text=Hello%20I%20need%20assistance";
    final Uri uri = Uri.parse(whatsappUrl);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not launch WhatsApp.")),
      );
    }
  }

  Widget _buildContactInfo(String title, String info) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: MyTextStyle.mediumLarge.copyWith(fontWeight: FontWeight.w500),
        ),
        SizedBox(height: 1),
        Text(info, style: MyTextStyle.smallMedium),
        SizedBox(height: 2.h),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(2.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Contact Us', style: MyTextStyle.largeText),
          Divider(color: Colors.black38, thickness: 2),
          SizedBox(height: 1.h),
          _buildContactInfo('Email', 'info@mritservices.com'),
          _buildContactInfo('Twitter', '@example'),
          _buildContactInfo('Instagram', '@example'),
          SizedBox(height: 1.h),
          // WhatsApp Contact Button
          Center(
            child: ElevatedButton.icon(
              onPressed: _contactOnWhatsApp,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green, // WhatsApp's brand color
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              icon: FaIcon(
                FontAwesomeIcons.whatsapp,
                color: Colors.white,
              ),
              label: Text(
                'Contact Us on WhatsApp',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
