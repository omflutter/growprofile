

import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../../app_config/text.dart';


class MyHomeScreenContainer extends StatefulWidget {
  Color gradient1Color;
  Color gradient2Color;
  Color boxColor;
  IconData icon;
  String title;
  String subTitle;
  Function() function;

  MyHomeScreenContainer({
    super.key,
    required this.gradient1Color,
    required this.gradient2Color,
    required this.boxColor,
    required this.icon,
    required this.title,
    required this.subTitle,
    required this.function,
  });

  @override
  State<MyHomeScreenContainer> createState() => _MyHomeScreenContainerState();
}

class _MyHomeScreenContainerState extends State<MyHomeScreenContainer> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.function,
      child: Container(
        margin:  EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h ),
        padding:  EdgeInsets.all(1.8.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [widget.gradient1Color, widget.gradient2Color],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              height: 9.4.h,
              width: 9.4.h,
              decoration: BoxDecoration(
                color: widget.boxColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child:  Icon(widget.icon, color: Colors.white, size: 4.7.h ),
            ),
             SizedBox(width: 3.w ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: MyTextStyle.mediumText.copyWith(fontWeight: FontWeight.w500,color: Colors.white,fontSize: 16.8.sp),
                  ),
                  SizedBox(height: 5),
                  Text(
                    widget.subTitle,
                    style: MyTextStyle.smallText.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ),

             SizedBox(width: 3.w),
            Container(
              height: 4.3.h,
              width: 4.3.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.boxColor,
              ),
              child:  Center(child: Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 2.2.h )),
            )
          ],
        ),
      ),
    );
  }
}
