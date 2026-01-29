// settings_page_card.dart

import 'package:flutter/material.dart';
import 'package:growprofile/app_config/text.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class SettingsPageCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Function() onTap;

  const SettingsPageCard({
    Key? key,
    required this.title,
    required this.icon,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12), // Smooth border radius
      child: Container(
        height: 7.h, // Slightly increased height for better touch area
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
        padding: EdgeInsets.symmetric(horizontal: 3.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12), // Consistent border radius
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05), // Softer shadow
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            // Icon Section
            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100, // Light background for icon
                borderRadius: BorderRadius.circular(8),
              ),
              padding: EdgeInsets.all(1.5.w),
              child: Icon(
                icon,
                size: 3.5.h,
                color: Colors.blueAccent, // Consistent icon color
              ),
            ),
            SizedBox(width: 4.w),
            // Title Text
            Expanded(
              child: Text(
                title,
                style: MyTextStyle.mediumText.copyWith(
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ),
            // Arrow Icon
            Icon(
              Icons.arrow_forward_ios,
              size: 2.5.h,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}
