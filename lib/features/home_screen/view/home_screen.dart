import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:growprofile/app_config/text.dart';
import 'package:growprofile/features/home_screen/home_screen_controller/homescreen_controller.dart';
import 'package:growprofile/features/home_screen/homescreen_models/service_list_model.dart';
import 'package:growprofile/features/home_screen/widgets/my_homescreen_bottom_sheet.dart';
import 'package:growprofile/features/my_bottom_nav_bar/view/my_bottom_nav_bar.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../app_config/colors.dart';
import '../../../widgets/my_scaffold_messenger.dart';
import 'add_coins_screen.dart';
import '../widgets/my_homescreen_container.dart';
import 'package:http/http.dart' as http;

import 'package:dio/dio.dart';

// Define the coinsProvider as a FutureProvider<int>
final coinsProvider = FutureProvider<num>((ref) async {
  final dio = Dio();

  // Replace with your actual wallet API endpoint
  final String apiUrl = 'http://72.61.229.6/bot/index.php/get-wallet';

  try {
    // Retrieve the auth token from SharedPreferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String authToken = prefs.getString('auth_token_v2') ?? '';

    if (authToken.isEmpty) {
      throw Exception('Authentication token not found.');
    }

    // Set up headers with the auth token
    final headers = {
      'auth-token': authToken,
      'Content-Type': 'application/json',
    };

    // Make the GET request to fetch wallet amount
    final response = await dio.get(
      apiUrl,
      options: Options(headers: headers),
    );

    if (response.statusCode == 200) {
      final data = response.data;

      if (data['status'] == '1') {
        // Ensure 'details' is present and is a valid integer
        if (data.containsKey('details')) {
          final details = data['details'];

          // If 'details' is a string, parse it to int
          if (details is String) {
            return num.parse(details);
          }
          // If 'details' is already an int, return it directly
          else if (details is num) {
            return details;
          } else {
            throw Exception('Invalid format for wallet amount.');
          }
        } else {
          throw Exception(
              'Wallet amount ("details") not found in the response.');
        }
      } else {
        throw Exception(data['message'] ?? 'Failed to fetch wallet amount.');
      }
    } else {
      throw Exception(
          'Failed to fetch wallet amount. Status code: ${response.statusCode}');
    }
  } catch (e) {
    throw Exception('Error fetching wallet amount: $e');
  }
});

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  List<TextEditingController> controllers = [];
  List<TextEditingController> quantityControllers = [];

  ServiceListModel? serviceListModel;
  List<ServiceDetails?> serviceDetails = [];

  fetchServiceList() async {
    String url = 'http://72.61.229.6/bot/index.php/get-services';
    SharedPreferences auth_prefs = await SharedPreferences.getInstance();
    String authToken = auth_prefs.getString('auth_token_v2')!;

    print(authToken);
    var headers = {'auth-token': authToken};
    var response = await http.get(Uri.parse(url), headers: headers);

    try {
      if (response.statusCode == 200) {
        setState(() {
          serviceListModel =
              ServiceListModel.fromJson(jsonDecode(response.body));
          serviceDetails = serviceListModel!.details;

          // Initialize controllers for each service detail
          controllers = List.generate(
              serviceDetails.length, (_) => TextEditingController());
          quantityControllers = List.generate(
              serviceDetails.length, (_) => TextEditingController());
        });
      } else {
        CustomSnackbar.show(context, 'Error in status code');
      }
    } catch (e) {
      print(e.toString());
      CustomSnackbar.show(context, 'Error in Fetching data $e');
    }
  }

  @override
  void initState() {
    super.initState();
    fetchServiceList();
  }

  @override
  Widget build(BuildContext context) {
    final coinsAsyncValue = ref.watch(coinsProvider);

    var homeContData = ref.read(homeScreenProvider);
    // int currentCoins = ref.watch(coinsProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: myLightGreyColor,
        systemOverlayStyle:
            const SystemUiOverlayStyle(statusBarColor: Colors.black),
        centerTitle: true,
        title: Text(
          'Grow Profile',
          style: MyTextStyle.mediumLarge.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          // Coin Logo Icon
          InkWell(
            onTap: () {
              // Navigate to the desired page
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
          // Display currentCoins using Riverpod's Consumer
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
          SizedBox(width: 4.5.w),
        ],
      ),
      body: Stack(
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: SingleChildScrollView(
              child: serviceDetails.isNotEmpty
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        serviceDetails.length,
                        (index) {
                          final service = serviceDetails[index]!;
                          final quantityController = quantityControllers[index];
                          final gradient1Color = gradient1Colors[index % 4];
                          final gradient2Color = gradient2Colors[index % 4];
                          final boxColor = boxColors[index % 4];
                          final icon = icons[index % 4];
                          final controller = controllers[index];

                          return Column(
                            children: [
                              MyHomeScreenContainer(
                                gradient1Color: gradient1Color,
                                gradient2Color: gradient2Color,
                                boxColor: boxColor,
                                icon: icon,
                                title: service.name,
                                subTitle: service.value,
                                function: () {
                                  print('this is my service Id');
                                  print(service.id);
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    builder: (context) =>
                                        MyHomescreenBottomSheet(
                                      linkController: controller,
                                      quantityController: quantityController,
                                      serviceID: service.id,
                                      title: service.name,
                                      hintText: 'Enter link..',
                                      warning: service.warning,
                                      function: () {
                                        print('hii');
                                      },
                                      coinPrice: int.parse(service.coins),
                                      description: service.description,
                                      minimumQuantity: int.parse(service.min),
                                    ),
                                  );
                                },
                              ),
                            ],
                          );
                        },
                      ),
                    )
                  : Padding(
                      padding: EdgeInsets.only(top: 3.h),
                      child: SizedBox(
                          height: 3.h,
                          width: 3.h,
                          child:
                              CircularProgressIndicator(color: Colors.black)),
                    ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: InkWell(
              onTap: () {
                context.go(
                    '${MyBottomNavigationBar.routeName}/${AddCoinsScreen.routeName}');
              },
              child: Container(
                margin: EdgeInsets.only(bottom: 2.h),
                height: 5.7.h,
                width: 28.w,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade600, width: 1.7),
                  borderRadius: BorderRadius.circular(100),
                  color: Colors.grey.shade400,
                ),
                child: Center(
                  child: Text(
                    'Add Coins',
                    style: MyTextStyle.smallMedium
                        .copyWith(fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Color> gradient1Colors = [
    Colors.green.shade500,
    brightOrange,
    brightOrange,
    Colors.blue,
  ];

  List<Color> gradient2Colors = [
    darkTeal,
    brightGold,
    brightPink,
    brightTeal,
  ];

  List<Color> boxColors = [
    darkGreen,
    darkOrange,
    darkOrange,
    Colors.cyan,
  ];

  List<IconData> icons = [
    Icons.ondemand_video_rounded,
    Icons.format_list_numbered_rounded,
    Icons.format_list_numbered_rounded,
    Icons.video_camera_back_outlined,
  ];
}
