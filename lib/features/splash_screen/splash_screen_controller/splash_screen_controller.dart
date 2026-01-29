

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../../app_config/colors.dart';


final splashControllerProvider = Provider((ref) {
  return SplashScreenController(ref:  ref);
} );

class SplashScreenController{
  final ProviderRef ref;
  SplashScreenController({required this.ref});


  ///// build page turn dots ////
  int currentPage = 0;
  AnimatedContainer buildDots({int? index}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        color: currentPage == index ? myGreenColor  : Colors.grey.shade300,
      ),
      margin:  EdgeInsets.only(right: 0.7.h),
      height: 1.h,
      curve: Curves.easeIn,
      width: currentPage == index ? 4.w : 2.3.w,
    );
  }

  int selectedIndex = 0;


}
