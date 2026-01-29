// lib/add_coins_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:growprofile/features/home_screen/view/video_screen.dart';
import 'package:growprofile/features/store_screen/view/store_screen.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../../app_config/text.dart';
import 'earn_credits.dart';
import 'home_screen.dart';

class AddCoinsScreen extends ConsumerStatefulWidget {
  static const String routeName = 'AddCoinsScreen';
  const AddCoinsScreen({super.key});

  @override
  ConsumerState<AddCoinsScreen> createState() => _AddCoinsScreenState();
}

class _AddCoinsScreenState extends ConsumerState<AddCoinsScreen> {

  @override
  Widget build(BuildContext context) {
    final coinsAsyncValue = ref.watch(coinsProvider);

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: true,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade700, Colors.purple.shade800],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          iconTheme: const IconThemeData(color: Colors.white),
          centerTitle: true,
          title: Text(
            'Earn Credits',
            style: TextStyle(
              fontSize: 18.sp,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          actions: [
            InkWell(
              onTap: () {
                // You may add an action here if needed.
              },
              child: Container(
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
            ),
            const SizedBox(width: 8),
            coinsAsyncValue.when(
              data: (coins) => Padding(
                padding: EdgeInsets.symmetric(horizontal: 2.w),
                child: Text(
                  '$coins',
                  style: MyTextStyle.smallMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              loading: () => Padding(
                padding: EdgeInsets.symmetric(horizontal: 2.w),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                ),
              ),
              error: (error, stack) => Padding(
                padding: EdgeInsets.symmetric(horizontal: 2.w),
                child: Icon(
                  Icons.error,
                  color: Colors.redAccent,
                  size: 20,
                ),
              ),
            ),
            SizedBox(width: 4.w),
          ],
        ),
        body: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // +2 Free Credits Container
              MyAddCoinContainer(
                creditText: '+2 Free credits',
                function: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AdsScreen()),
                  );
                },
                gradientColors: [Colors.orange.shade400, Colors.deepOrangeAccent],
              ),

              // Earn +10000 Credits Container
              MyAddCoinContainer(
                creditText: 'Earn +10000 CREDITS',
                function: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => EarnCreditsScreen()),
                  );
                },
                gradientColors: [Colors.green.shade400, Colors.teal],
              ),

              // OR Divider
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 2.2,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    SizedBox(width: 2.5.w),
                    Text(
                      'OR',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    SizedBox(width: 2.5.w),
                    Expanded(
                      child: Container(
                        height: 2.2,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
              ),

              // Purchase Credits Container
              MyAddCoinContainer(
                creditText: 'Purchase credits',
                function: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => StoreScreen()),
                  );
                },
                gradientColors: [Colors.indigo.shade400, Colors.indigoAccent],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MyAddCoinContainer extends StatelessWidget {
  final String creditText;
  final Function function;
  final List<Color> gradientColors;

  const MyAddCoinContainer({
    Key? key,
    required this.creditText,
    required this.function,
    required this.gradientColors,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => function(),
      child: Card(
        elevation: 4,
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        child: Container(
          height: 11.h,
          padding: EdgeInsets.symmetric(horizontal: 3.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              // Coin Logo
              Container(
                height: 7.h,
                width: 7.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: const DecorationImage(
                    image: AssetImage('images/coin_logo.png'),
                    fit: BoxFit.cover,
                  ),
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
              SizedBox(width: 4.w),
              // Credit Text
              Expanded(
                child: Text(
                  creditText,
                  style: TextStyle(
                    fontSize: 18.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              // Trailing Arrow Icon
              const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
