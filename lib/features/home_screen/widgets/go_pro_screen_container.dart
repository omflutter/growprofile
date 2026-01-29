import 'package:flutter/material.dart';
import 'package:growprofile/app_config/text.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../app_config/colors.dart';



class GoProScreenContainer extends StatefulWidget {
  String  creditText;
  Function() function;
  String trailingText;



   GoProScreenContainer({
     super.key,
     required this.creditText,
     required this.function,
     this.trailingText = 'Go',
   });

  @override
  State<GoProScreenContainer> createState() => _GoProScreenContainerState();
}

class _GoProScreenContainerState extends State<GoProScreenContainer> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.function,
      child: Container(
        height: 6.8.h,
        padding: EdgeInsets.symmetric(horizontal: 3.w),
        decoration: BoxDecoration(
            color: myBlueGreyColor,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                spreadRadius: 0.5,
                blurRadius: 1,
                offset: const Offset(0, 2),
              ),
            ],

        ),

        child: Row(
          children: [

            Expanded(
              child: Text(widget.creditText ,
                style: const TextStyle(fontSize: 16,fontWeight: FontWeight.w500,color: Colors.white),),
            ),

            Container(
              height: 4.5.h,
              padding: EdgeInsets.symmetric(horizontal: 4.w ),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.cyan ,width: 1.8),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Center(child: Text(
                widget.trailingText,style:  MyTextStyle.smallText.copyWith(fontWeight: FontWeight.w500, color: Colors.white),
              ),),
            ),

          ],
        ),
      ),
    );
  }
}
