import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growprofile/features/home_screen/view/home_screen.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../../app_config/colors.dart';
import '../../../app_config/text.dart';


class CustomAppBar extends ConsumerStatefulWidget implements PreferredSizeWidget {
  const CustomAppBar({super.key});

  @override
  ConsumerState<CustomAppBar> createState() => _CustomAppBarState();

  @override
  // TODO: implement preferredSize
  Size get preferredSize =>  Size.fromHeight(kToolbarHeight);
}

class _CustomAppBarState extends ConsumerState<CustomAppBar> {
  @override
  Widget build(BuildContext context) {
    var  currentCoins =  ref.read(coinsProvider);
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: myLightGreyColor,
      systemOverlayStyle: const SystemUiOverlayStyle(statusBarColor: Colors.black),
      centerTitle: true,

      title:   Text(
        'Store',
        style: MyTextStyle.mediumLarge.copyWith( color: Colors.white, fontWeight: FontWeight.w500 ),
      ),
      actions: [
        InkWell(
          onTap: () {
            //Navigator.of(context).push(MaterialPageRoute(builder: (context) => ThisPage(),));
          },
          child: Container(
            height: 4.h,
            width: 4.h,
            decoration: const BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                    image: AssetImage('images/coin_logo.png'),
                    fit: BoxFit.fill)),
          ),
        ),
        Text('${currentCoins}', style: MyTextStyle.smallMedium.copyWith(color: Colors.white,fontWeight: FontWeight.w500)),
        SizedBox(width: 4.5.w),
      ],
    );
  }
}
