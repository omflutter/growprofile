import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:growprofile/app_config/text.dart';
import 'package:responsive_sizer/responsive_sizer.dart';



class MyAddCoinContainer extends StatefulWidget {
  String  creditText;
  Function() function;
  String trailingText;
  Color trailingTextColor;


   MyAddCoinContainer({
    super.key,
    required this.creditText,
    required this.function,
    this.trailingText = 'Go',
    this.trailingTextColor = Colors.blue,

  });

  @override
  State<MyAddCoinContainer> createState() => _MyAddCoinContainerState();
}

class _MyAddCoinContainerState extends State<MyAddCoinContainer> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),

      onTap: widget.function,
      child: Container(
        height: 7.h,
        margin:  EdgeInsets.symmetric(horizontal: 3.4.w,vertical: 1.h),
        padding: EdgeInsets.symmetric(horizontal: 3.w,vertical: 1.h),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                spreadRadius: 0.5,
                blurRadius: 1,
                offset: const Offset(0, 2),
              ),
            ],
            color: Colors.white
        ),

        child: Row(
          children: [

            Container(
              height: 3.6.h,
              width: 3.6.h,
              decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                      image: AssetImage('images/coin_logo.png'),
                      fit: BoxFit.fill)
              ),
            ),
            const SizedBox(width: 3 ),
            Expanded(
              child: Text(widget.creditText ,
                style:  MyTextStyle.smallMedium.copyWith(fontWeight: FontWeight.w500, fontSize: 16.6.sp),),
            ),


            Container(
              height: 8.w,
              padding: EdgeInsets.symmetric(horizontal: 6.w ),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blue.shade600 ,width: 1.8),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Center(child: Text(
                widget.trailingText,style:  MyTextStyle.smallMedium.copyWith(fontWeight: FontWeight.w500, color: widget.trailingTextColor ),
              ),),
            ),

          ],
        ),
      ),
    );
  }
}
