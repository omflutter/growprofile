
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:growprofile/app_config/text.dart';
import 'package:growprofile/features/authentication/registration_screen/registration_screen.dart';
import 'package:growprofile/features/my_bottom_nav_bar/bottom_nav_controller/bottom_nav_controller.dart';
import 'package:growprofile/features/splash_screen/splash_screen_controller/splash_screen_controller.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../app_config/colors.dart';
import '../../my_bottom_nav_bar/view/my_bottom_nav_bar.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  static const routeName = '/OnboardingScreen';
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late PageController _controller;

  @override
  void initState() {
    _controller = PageController();
    super.initState();
  }

  @override
  void dispose() {
    // Reset the status bar color to its original color when the widget is disposed
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.transparent));
    super.dispose();
  }



  @override
  Widget build(BuildContext context) {
    var splashData = ref.read(splashControllerProvider);
    var navData = ref.read(navigationBarProvider);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(statusBarColor: myLightGreyColor),
      child: Scaffold(
       backgroundColor: myLightGreyColor,
       // backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: PageView.builder(
                  physics: const BouncingScrollPhysics(),
                  controller: _controller,
                  onPageChanged: (value) => setState(() => splashData.currentPage = value),
                  itemCount: contents.length,
                  itemBuilder: (context, i) {
                    return Padding(
                      padding:  EdgeInsets.symmetric(horizontal: 4.w),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            height: 27.h,
                            width: 76.w,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              color: myBlueGreyColor
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Image.asset(
                                contents[i].image,
                                fit: BoxFit.fill,
                              ),
                            ),
                          ),

                          SizedBox(height: 2.h,),


                          Text(
                            contents[i].title,
                            textAlign: TextAlign.center,
                            style: MyTextStyle.mediumLarge.copyWith(color: Colors.white, fontWeight: FontWeight.w500),
                          ),
                           SizedBox(height: 1.h),
                          Text(
                            contents[i].desc,
                            style: MyTextStyle.mediumText.copyWith(color: Colors.white),
                            textAlign: TextAlign.center,
                          )
                        ],
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  contents.length,
                      (int index) => splashData.buildDots(
                    index: index,
                  ),
                ),
              ),
              splashData.currentPage + 1 == contents.length
                  ? Padding(
                    padding:  EdgeInsets.symmetric(vertical: 3.35.h),
                    child: ElevatedButton(
                      onPressed: () async {

                        splashData.selectedIndex = 3;
                        navData.selectedIndex = 0;
                        context.go(RegistrationScreen.routeName);
                        //context.go(MyBottomNavigationBar.routeName);

                      },
                      style: ElevatedButton.styleFrom(
                        //primary: Colors.black,
                        backgroundColor: myGreenColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(1.3.h),
                        ),
                        padding:  EdgeInsets.symmetric(horizontal: 25.w, vertical: 1.3 .h),
                      ),
                      child:  Text(
                        "START",
                        style: MyTextStyle.mediumText.copyWith(color: Colors.white),
                      ),
                    ),
                )
                  : Padding(
                     padding: EdgeInsets.symmetric(vertical: 3.h),
                     child: Row(
                       mainAxisAlignment: MainAxisAlignment.center,
                       children: [
                         TextButton(
                           onPressed: () {
                             _controller.jumpToPage(2);
                           },
                           child:  Text("SKIP",style:  MyTextStyle.mediumText.copyWith(fontWeight: FontWeight.w500),),
                         ),
                          SizedBox(width: 10.w),
                          InkWell(
                           onTap: () {
                             _controller.nextPage(
                               duration: const Duration(milliseconds: 200),
                               curve: Curves.easeIn,
                             );
                           },
                           child: Container(
                             height: 6.6.h,
                             width: 6.6.h,

                             decoration: BoxDecoration(
                               color: myGreenColor,
                               shape: BoxShape.circle,
                             ),
                             child: const Icon(Icons.arrow_forward, color: Colors.white),
                           ),
                         ),
                       ],
                     ) ,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingContents {
  final String title;
  final String image;
  final String desc;

  OnboardingContents({
    required this.title,
    required this.image,
    required this.desc,
  });
}

List<OnboardingContents> contents = [
  OnboardingContents(
    title: "Start Growing!",
    image: 'images/boarding_logo/welcome_logo.jpg',
    desc: "Begin your journey with us. Get real engagement, grow your channel.",
  ),
  OnboardingContents(
    title: "Real Views!",
    image: 'images/boarding_logo/views_logo.jpg',
    desc: "Reach genuine viewers, boost your channel's success.",
  ),
  OnboardingContents(
    title: "More Subs & Likes",
    image: 'images/boarding_logo/likes_logo.jpg',
    desc: "Organically increase subscribers and likes. Monetize faster.",
  ),
];
