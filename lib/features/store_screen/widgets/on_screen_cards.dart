// on_screen_cards.dart
import 'package:flutter/material.dart';
import 'package:growprofile/app_config/text.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class OnScreenCard extends StatefulWidget {
  final String coinCount;
  final String percent;
  final String cashPrice;
  final VoidCallback onBuy; // Callback for handling purchase

  const OnScreenCard({
    super.key,
    required this.coinCount,
    required this.percent,
    required this.cashPrice,
    required this.onBuy,
  });

  @override
  State<OnScreenCard> createState() => _OnScreenCardState();
}

class _OnScreenCardState extends State<OnScreenCard> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onBuy,
      child: Container(
        height: 7.3.h,
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 0.8.h),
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
          color: Colors.white,
        ),
        child: Row(
          children: [
            SizedBox(width: 1.4.w),
            Container(
              height: 4.h,
              width: 4.h,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: AssetImage('images/coin_logo.png'),
                  fit: BoxFit.fill,
                ),
              ),
            ),
            SizedBox(width: 2.w),
            Text(
              widget.coinCount.toString(),
              style: MyTextStyle.smallMedium.copyWith(fontWeight: FontWeight.w500),
            ),
            const Spacer(),
            Container(
              height: 2.5.h,
              margin: EdgeInsets.symmetric(horizontal: 1.w),
              padding: EdgeInsets.symmetric(horizontal: 1.7.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: Colors.red),
                color: Colors.red.shade100,
              ),
              child: Center(
                // If the percent is "Welcome", show "Welcome Offer" instead of a discount percentage.
                child: Text(
                  widget.percent == "Welcome" ? "Welcome Offer" : '${widget.percent}% off',
                  style: MyTextStyle.smallText.copyWith(color: Colors.red, fontSize: 14.sp),
                ),
              ),
            ),
            SizedBox(width: 2.w),
            Container(
              height: 4.5.h,
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blue.shade600, width: 1.8),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Center(
                child: Text(
                  '₹${widget.cashPrice.toString()}',
                  style: MyTextStyle.smallText.copyWith(color: Colors.blue.shade600),
                ),
              ),
            ),
            SizedBox(width: 2.4.w),
          ],
        ),
      ),
    );
  }
}
