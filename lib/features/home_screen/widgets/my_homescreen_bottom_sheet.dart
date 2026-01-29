// lib/features/my_bottom_nav_bar/view/my_homescreen_bottom_sheet.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:growprofile/app_config/text.dart';

import 'package:growprofile/features/my_bottom_nav_bar/bottom_nav_controller/bottom_nav_controller.dart';
import 'package:growprofile/widgets/my_scaffold_messenger.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app_config/colors.dart';
import '../../my_bottom_nav_bar/view/my_bottom_nav_bar.dart';
import '../homescreen_models/service_request_model.dart';

import '../view/home_screen.dart';
import 'package:dio/dio.dart';

class MyHomescreenBottomSheet extends ConsumerStatefulWidget {
  final TextEditingController linkController;
  final TextEditingController quantityController;
  final String serviceID;
  final String title;
  final String hintText;
  final String warning;
  final String description;
  final int minimumQuantity;
  final int coinPrice; // Price for 100 quantity (from API "coins")
  final Function() function;

  const MyHomescreenBottomSheet({
    Key? key,
    required this.linkController,
    required this.quantityController,
    required this.serviceID,
    required this.title,
    required this.hintText,
    required this.warning,
    required this.description,
    required this.minimumQuantity,
    required this.coinPrice,
    required this.function,
  }) : super(key: key);

  @override
  ConsumerState<MyHomescreenBottomSheet> createState() =>
      _MyHomescreenBottomSheetState();
}

class _MyHomescreenBottomSheetState
    extends ConsumerState<MyHomescreenBottomSheet> {
  bool isLoad = false;
  String? errorMessage;
  final Dio dio = Dio();

  @override
  void initState() {
    super.initState();
    // Pre-populate the quantity field with the minimumQuantity if it's empty.
    if (widget.quantityController.text.isEmpty) {
      widget.quantityController.text = widget.minimumQuantity.toString();
    }
  }

  @override
  void dispose() {
    // Clear controllers so that when reopened, fields are fresh.
    widget.linkController.clear();
    widget.quantityController.clear();
    super.dispose();
  }

  // Calculate required coins based on the entered quantity and the coinPrice for 100 units.
  int calculateRequiredCoins(int quantity) {
    // Ensure minimum quantity is 100.
    if (quantity < 100) return widget.coinPrice;

    // Use ceiling division to calculate required coins.
    // (quantity * coinPrice) divided by 100, rounded up.
    return ((quantity * widget.coinPrice) + 100 - 1) ~/ 100;
  }

  void showCustomAlertDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(2.4.h),
          ),
          child: Container(
            padding: EdgeInsets.all(1.2.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(2.4.h),
              boxShadow: [
                BoxShadow(
                  color: Colors.black54,
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: Colors.green,
                  size: 6.7.h,
                ),
                SizedBox(height: 20),
                Text(
                  'Request Submitted!',
                  style: MyTextStyle.mediumLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 1.h),
                Text(
                  'Your request will be completed within 24-48 Hours.',
                  style: MyTextStyle.smallMedium.copyWith(
                    color: Colors.grey.shade800,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 2.h),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(2.h),
                    ),
                    backgroundColor: Colors.green,
                    padding:
                        EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    'OK',
                    style: MyTextStyle.smallMedium.copyWith(
                        color: Colors.white, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  ServiceRequestModel? serviceRequestModel;
  ServiceRequestDetails? serviceRequestDetails;

  Future<void> postServiceRequest({
    required String serviceId,
    required String link,
    required int quantity,
  }) async {
    String url = 'http://72.61.229.6/bot/index.php/service-request';
    SharedPreferences authPrefs = await SharedPreferences.getInstance();
    String authToken = authPrefs.getString('auth_token_v2')!;

    var headers = {
      'auth-token': authToken,
      'Content-Type': 'multipart/form-data', // Important for form data
    };

    FormData formData = FormData.fromMap({
      'service_id': serviceId,
      'link': link,
      'quantity': quantity, // Ensure your API expects an integer here
    });

    try {
      var response = await dio.post(
        url,
        data: formData,
        options: Options(headers: headers),
      );
      print("Response body: ${response.data}");
      print("Response body: ${response.statusCode}");
      print("Response body: ${response.statusMessage}");
      if (response.statusCode == 200) {
        setState(() {
          serviceRequestModel = ServiceRequestModel.fromJson(response.data);
        });

        if (serviceRequestModel?.status == 1) {
          CustomSnackbar.show(context, 'Request Added');
          // Refresh the coinsProvider on success.
          ref.refresh(coinsProvider);
          Future.delayed(Duration.zero, () => showCustomAlertDialog(context));
        } else {
          print(serviceRequestModel);
          print(serviceRequestModel?.message);
          CustomSnackbar.show(context, '${serviceRequestModel?.message}');
        }
      } else {
        print(response.statusCode);
        CustomSnackbar.show(context, 'Error in status code');
      }
    } catch (e) {
      CustomSnackbar.show(context, 'Error posting data: $e');
    } finally {
      // Clear controllers and close the bottom sheet.
      widget.linkController.clear();
      widget.quantityController.clear();
      Navigator.pop(context);
      setState(() {
        isLoad = false;
      });
    }
  }

  String getSuffixText(int quantity) {
    int requiredCoins = calculateRequiredCoins(quantity);
    return '- ${requiredCoins}🪙';
  }

  Color getSuffixTextColor(int quantity) {
    num requiredCoins = calculateRequiredCoins(quantity);
    // Access coins from coinsProvider.
    final coinsAsyncValue = ref.watch(coinsProvider);
    num currentCoins = coinsAsyncValue.when(
      data: (value) => value,
      loading: () => 0, // Default value during loading
      error: (error, stack) => 0, // Default value in case of error
    );
    return (currentCoins - requiredCoins) < 0 ? Colors.red : Colors.black;
  }

  void goToBuyCoin() {
    Navigator.pop(context);
    var navData = ref.read(navigationBarProvider);
    navData.selectedIndex = 2;
    context.pushReplacement('${MyBottomNavigationBar.routeName}');
  }

  @override
  Widget build(BuildContext context) {
    // Access the coinsProvider as AsyncValue<int>
    final coinsAsyncValue = ref.watch(coinsProvider);
    num currentCoins = coinsAsyncValue.when(
      data: (value) => value,
      loading: () => 0, // Default value during loading
      error: (error, stack) => 0, // Default value in case of error
    );

    var navData = ref.read(navigationBarProvider);

    // Determine if submit button should be enabled.
    final bool isSubmitEnabled = widget.linkController.text.isNotEmpty &&
        widget.quantityController.text.isNotEmpty &&
        (int.tryParse(widget.quantityController.text) ?? 0) >=
            widget.minimumQuantity &&
        errorMessage == null;

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        // Prevent overflow when keyboard appears.
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 2.6.h, bottom: 1.9.h),
              child: Text(
                widget.title,
                style: MyTextStyle.mediumLarge
                    .copyWith(fontWeight: FontWeight.w500),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 2.7.w),
              child: TextField(
                controller: widget.linkController,
                style: MyTextStyle.smallMedium,
                cursorColor: Colors.black,
                onChanged: (value) {
                  setState(() {});
                },
                decoration: InputDecoration(
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.8.h),
                  hintText: widget.hintText,
                  hintStyle: MyTextStyle.smallMedium.copyWith(
                      color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(26),
                      borderSide:
                          const BorderSide(color: Colors.black, width: 1.6)),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(26),
                      borderSide:
                          const BorderSide(color: Colors.black, width: 1.6)),
                  suffixIcon: IconButton(
                    onPressed: () {
                      widget.linkController.clear();
                      setState(() {});
                    },
                    icon: Icon(Icons.cancel, color: Colors.black, size: 3.6.h),
                  ),
                ),
              ),
            ),
            SizedBox(height: 1.6.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 2.7.w),
              child: TextField(
                controller: widget.quantityController,
                style: MyTextStyle.smallMedium,
                cursorColor: Colors.black,
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  int enteredQuantity = int.tryParse(value) ?? 0;
                  if (enteredQuantity < widget.minimumQuantity) {
                    setState(() {
                      errorMessage =
                          'Minimum quantity is ${widget.minimumQuantity}.';
                    });
                  } else {
                    setState(() {
                      errorMessage = null;
                    });
                  }
                  setState(() {});
                },
                decoration: InputDecoration(
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.8.h),
                  hintText: 'Enter the quantity you want..',
                  hintStyle: MyTextStyle.smallMedium.copyWith(
                      color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(26),
                      borderSide:
                          const BorderSide(color: Colors.black, width: 1.6)),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(26),
                      borderSide:
                          const BorderSide(color: Colors.black, width: 1.6)),
                  suffix: Text(
                    getSuffixText(
                        int.tryParse(widget.quantityController.text) ?? 0),
                    style: MyTextStyle.smallMedium.copyWith(
                        color: getSuffixTextColor(
                            int.tryParse(widget.quantityController.text) ?? 0),
                        fontWeight: FontWeight.w500),
                  ),
                  suffixIcon: IconButton(
                    onPressed: () {
                      widget.quantityController.clear();
                      setState(() {});
                    },
                    icon: Icon(Icons.cancel, color: Colors.black, size: 3.6.h),
                  ),
                ),
              ),
            ),
            if (errorMessage != null)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.4.h),
                child: Text(
                  errorMessage!,
                  style: MyTextStyle.smallText.copyWith(
                      color: Colors.red.shade600,
                      fontWeight: FontWeight.w500,
                      fontSize: 15.sp),
                ),
              ),
            if (currentCoins -
                    calculateRequiredCoins(
                        int.tryParse(widget.quantityController.text) ?? 0) <
                0)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.3.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Not enough coins  '),
                    GestureDetector(
                      onTap: () {
                        goToBuyCoin();
                      },
                      child: Text(
                        'BUY MORE',
                        style: MyTextStyle.smallText.copyWith(
                            color: Colors.red.shade600,
                            fontWeight: FontWeight.w500),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            if (currentCoins == 0)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.4.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Not enough coins  '),
                    GestureDetector(
                      onTap: () {
                        goToBuyCoin();
                      },
                      child: Text(
                        'BUY MORE',
                        style: MyTextStyle.smallText.copyWith(
                            color: Colors.red.shade600,
                            fontWeight: FontWeight.w500),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.h),
              child: Text(
                widget.warning,
                style: MyTextStyle.smallText
                    .copyWith(color: Colors.red.shade600, fontSize: 14.8.sp),
                textAlign: TextAlign.center,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.h),
              child: Text(
                widget.description,
                style: MyTextStyle.smallText
                    .copyWith(color: Colors.black, fontSize: 14.8.sp),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 2.8.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: isSubmitEnabled
                      ? () {
                          setState(() {
                            isLoad = true;
                            errorMessage = null; // Reset error message
                          });

                          // Check if any of the text fields is empty.
                          if (widget.quantityController.text.isEmpty ||
                              widget.linkController.text.isEmpty) {
                            widget.linkController.clear();
                            widget.quantityController.clear();
                            Navigator.pop(context);
                            CustomSnackbar.show(
                                context, 'Please enter both fields');
                            setState(() {
                              isLoad = false;
                            });
                            return;
                          }

                          int quantityInt =
                              int.tryParse(widget.quantityController.text) ?? 0;

                          // Check if quantity is less than the minimumQuantity.
                          if (quantityInt < widget.minimumQuantity) {
                            setState(() {
                              isLoad = false;
                              errorMessage =
                                  'Minimum quantity is ${widget.minimumQuantity}.';
                            });
                            return;
                          }

                          int requiredCoins =
                              calculateRequiredCoins(quantityInt);

                          if (currentCoins < requiredCoins) {
                            widget.linkController.clear();
                            widget.quantityController.clear();
                            Navigator.pop(context);
                            CustomSnackbar.show(context,
                                'Not enough coins to make the request');
                            setState(() {
                              isLoad = false;
                            });
                            return;
                          }

                          // If validation passes, call postServiceRequest.
                          print('Service ID: ${widget.serviceID}');
                          print('Link: ${widget.linkController.text}');
                          print('Quantity: ${widget.quantityController.text}');
                          postServiceRequest(
                            serviceId: widget.serviceID,
                            link: widget.linkController.text.trim(),
                            quantity: quantityInt,
                          );
                        }
                      : null,
                  child: Container(
                    height: 5.h,
                    padding: EdgeInsets.symmetric(horizontal: 5.5.w),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: isSubmitEnabled ? myGreenColor : Colors.grey),
                    child: Center(
                      child: isLoad
                          ? SizedBox(
                              height: 2.4.h,
                              width: 2.4.h,
                              child: CircularProgressIndicator(
                                  color: Colors.white))
                          : Text('Submit',
                              style: MyTextStyle.smallMedium
                                  .copyWith(color: Colors.white)),
                    ),
                  ),
                ),
                SizedBox(width: 4.w),
                TextButton(
                  onPressed: () {
                    widget.linkController.clear();
                    widget.quantityController.clear();
                    Navigator.of(context).pop();
                  },
                  child: Text('Cancel', style: MyTextStyle.smallMedium),
                ),
              ],
            ),
            SizedBox(height: 2.4.h),
          ],
        ),
      ),
    );
  }
}
