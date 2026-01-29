// store_screen.dart
import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:growprofile/features/home_screen/view/earn_credits.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:growprofile/features/store_screen/view/custom_app_bar.dart';
import 'package:growprofile/features/store_screen/view/special_discount_container.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../app_config/colors.dart';
import '../../../app_config/text.dart';
import '../../../widgets/my_scaffold_messenger.dart';
import '../../home_screen/view/home_screen.dart';
import '../../my_bottom_nav_bar/view/my_bottom_nav_bar.dart';
import '../store_screen_models/get_store_credit_list.dart';
import '../widgets/on_screen_cards.dart';
import 'package:http/http.dart' as http;

class StoreScreen extends ConsumerStatefulWidget {
  const StoreScreen({super.key});

  @override
  ConsumerState<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends ConsumerState<StoreScreen> {
  CreditListModel? creditListModel;
  List<CreditListDetails>? creditListDetails = [];

  // For Welcome Offer – stores the welcome offer details if available.
  Map<String, dynamic>? welcomeOfferData;

  late Razorpay _razorpay;

  // Razorpay Keys
  final String _razorpayKey = 'rzp_live_4iJV9mAuob8y4z';

  // Variables to track selected plan
  int? selectedPlanId;
  double? selectedAmount;

  // Variables to store order details from create order API
  String? _razorpayOrderId;
  String? _transactionId; // receipt from order creation

  // Flag to indicate if the current purchase is for the welcome offer.
  bool _isWelcomeOfferPurchase = false;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchCreditList();
    fetchWelcomeOffer();

    // Initialize Razorpay
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  // Fetch the normal credit plans.
  fetchCreditList() async {
    String url = 'http://72.61.229.6/bot/index.php/get-store-credits-list';
    SharedPreferences auth_prefs = await SharedPreferences.getInstance();
    String? authToken = auth_prefs.getString('auth_token_v2');

    if (authToken == null) {
      CustomSnackbar.show(context, 'Authentication token not found.');
      return;
    }

    var headers = {'auth-token': authToken};
    var response = await http.get(Uri.parse(url), headers: headers);

    try {
      if (response.statusCode == 200) {
        log('Response Body: ${response.body}');
        setState(() {
          creditListModel = CreditListModel.fromJson(jsonDecode(response.body));
          creditListDetails = creditListModel?.details ?? [];
        });
      } else {
        CustomSnackbar.show(
            context, 'Error in status code: ${response.statusCode}');
      }
    } catch (e) {
      log(e.toString());
      CustomSnackbar.show(context, 'Error in Fetching data: $e');
    }
  }

  // Fetch the welcome offer plan if it exists.
  fetchWelcomeOffer() async {
    String url = 'http://72.61.229.6/bot/index.php/get-welcome-offer';
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = prefs.getString('auth_token_v2');

    if (authToken == null) {
      CustomSnackbar.show(context, 'Authentication token not found.');
      return;
    }

    var headers = {'auth-token': authToken};
    var response = await http.get(Uri.parse(url), headers: headers);

    try {
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        // Only show the welcome offer if status is "1" and message exactly "welcome offer exists"
        if (jsonResponse['status'] == "1" &&
            jsonResponse['message'] == "welcome offer exists") {
          setState(() {
            welcomeOfferData = jsonResponse['details'];
          });
        }
      } else {
        CustomSnackbar.show(context,
            'Error in fetching welcome offer. Status code: ${response.statusCode}');
      }
    } catch (e) {
      log(e.toString());
      CustomSnackbar.show(context, 'Error in fetching welcome offer: $e');
    }
  }

  // Payment Success Handler
  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    log("Payment Successful: ${response.paymentId}");
    ref.refresh(coinsProvider);
    CustomSnackbar.show(context, "Payment Successful!");
    if (_isWelcomeOfferPurchase) {
      await _completeWelcomeOfferPurchase(
        razorpayOrderId: response.orderId ?? _razorpayOrderId ?? '',
        razorpayPaymentId: response.paymentId ?? '',
        razorpaySignature: response.signature ?? '',
        transactionId: _transactionId ?? '',
      );
      // Once purchased, remove the welcome offer card
      setState(() {
        welcomeOfferData = null;
      });
      _isWelcomeOfferPurchase = false;
    } else {
      await _completePurchase(
        razorpayOrderId: response.orderId ?? _razorpayOrderId ?? '',
        razorpayPaymentId: response.paymentId ?? '',
        razorpaySignature: response.signature ?? '',
        transactionId: _transactionId ?? '',
      );
      await fetchCreditList();
    }
  }

  // Payment Error Handler
  void _handlePaymentError(PaymentFailureResponse response) {
    log("Payment Error: ${response.code} - ${response.message}");
    CustomSnackbar.show(context, "Payment Failed: ${response.message}");
  }

  // External Wallet Handler
  void _handleExternalWallet(ExternalWalletResponse response) {
    log("External Wallet: ${response.walletName}");
    CustomSnackbar.show(
        context, "External Wallet Selected: ${response.walletName}");
  }

  // Function to create order using the API
  Future<bool> _createOrder(double amount) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? authToken = prefs.getString('auth_token_v2');
      if (authToken == null || authToken.isEmpty) {
        CustomSnackbar.show(context, 'Authentication token not found.');
        return false;
      }

      final url =
          Uri.parse('http://72.61.229.6/bot/index.php/create-order-razorpay');
      final headers = {
        'auth-token': authToken,
        'Content-Type': 'application/x-www-form-urlencoded',
      };
      final body = {
        'amount': amount.toStringAsFixed(0),
      };

      final response = await http.post(url, headers: headers, body: body);
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['status'] == '1') {
          final details = responseData['details'];
          _razorpayOrderId = details['order_id'];
          _transactionId = details['receipt'];
          return true;
        } else {
          CustomSnackbar.show(
              context, responseData['message'] ?? 'Order creation failed.');
          return false;
        }
      } else {
        CustomSnackbar.show(context,
            'Failed to create order. Status code: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      log(e.toString());
      CustomSnackbar.show(
          context, 'An error occurred while creating order: $e');
      return false;
    }
  }

  // Function to initiate Razorpay payment with the created order id
  void _openCheckout(
      double amount, String currency, String description, String orderId) {
    var options = {
      'key': _razorpayKey,
      'amount': (amount * 100).toInt(),
      'currency': currency,
      'name': 'M R Grow Profile',
      'description': description,
      'order_id': orderId,
      'prefill': {'contact': '8888888888', 'email': 'test@razorpay.com'},
      'external': {
        'wallets': ['paytm']
      }
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      log(e.toString());
      CustomSnackbar.show(context, "Error in opening Razorpay: $e");
    }
  }

  // Function to handle buy action for normal credit plans.
  void _buyCredits(CreditListDetails credit) async {
    selectedPlanId = int.parse(credit.id);
    selectedAmount = double.parse(credit.price);
    bool orderCreated = await _createOrder(selectedAmount!);
    if (orderCreated && _razorpayOrderId != null) {
      _openCheckout(
        selectedAmount!,
        'INR',
        'Purchase ${credit.credits} Credits',
        _razorpayOrderId!,
      );
    }
  }

  // Function to handle buy action for the welcome offer.
  void _buyWelcomeOffer(Map<String, dynamic> offer) async {
    _isWelcomeOfferPurchase = true;
    selectedAmount = double.parse(offer['price']);
    bool orderCreated = await _createOrder(selectedAmount!);
    if (orderCreated && _razorpayOrderId != null) {
      _openCheckout(
        selectedAmount!,
        'INR',
        'Purchase Welcome Offer',
        _razorpayOrderId!,
      );
    }
  }

  // Function to complete purchase for normal credit plans.
  Future<void> _completePurchase({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
    required String transactionId,
  }) async {
    setState(() {
      _isLoading = true;
    });

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? authToken = prefs.getString('auth_token_v2');
      if (authToken == null || authToken.isEmpty) {
        CustomSnackbar.show(context, 'Authentication token not found.');
        return;
      }

      final url = Uri.parse(
          'http://72.61.229.6/bot/index.php/complete-credit-purchase');
      final headers = {
        'auth-token': authToken,
        'Content-Type': 'application/x-www-form-urlencoded',
      };
      final body = {
        'razorpay_order_id': razorpayOrderId,
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_signature': razorpaySignature,
        'transactionId': transactionId,
        'amount': selectedAmount!.toString(),
        'plan_id': selectedPlanId.toString(),
        'payment_status': 'success',
      };

      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['status'] == '1') {
          CustomSnackbar.show(context,
              responseData['message'] ?? 'Purchase completed successfully.');
          ref.refresh(coinsProvider);
        } else {
          CustomSnackbar.show(context,
              responseData['message'] ?? 'Failed to complete purchase.');
        }
      } else {
        CustomSnackbar.show(context,
            'Failed to complete purchase. Status code: ${response.statusCode}');
      }
    } catch (e) {
      log(e.toString());
      CustomSnackbar.show(
          context, 'An error occurred while completing the purchase.');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Function to complete purchase for the welcome offer.
  Future<void> _completeWelcomeOfferPurchase({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
    required String transactionId,
  }) async {
    setState(() {
      _isLoading = true;
    });

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? authToken = prefs.getString('auth_token_v2');
      if (authToken == null || authToken.isEmpty) {
        CustomSnackbar.show(context, 'Authentication token not found.');
        return;
      }

      final url =
          Uri.parse('http://72.61.229.6/bot/index.php/buy-welcome-offer');
      final headers = {
        'auth-token': authToken,
        'Content-Type': 'application/x-www-form-urlencoded',
      };
      final body = {
        'razorpay_order_id': razorpayOrderId,
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_signature': razorpaySignature,
        'transactionId': transactionId,
        'amount': selectedAmount!.toString(),
      };

      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['status'] == '1') {
          CustomSnackbar.show(
              context,
              responseData['message'] ??
                  'Welcome Offer purchase completed successfully.');
          ref.refresh(coinsProvider);
        } else {
          CustomSnackbar.show(
              context,
              responseData['message'] ??
                  'Failed to complete welcome offer purchase.');
        }
      } else {
        CustomSnackbar.show(context,
            'Failed to complete welcome offer purchase. Status code: ${response.statusCode}');
      }
    } catch (e) {
      log(e.toString());
      CustomSnackbar.show(context,
          'An error occurred while completing the welcome offer purchase.');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final coinsAsyncValue = ref.watch(coinsProvider);

    return SafeArea(
      child: Scaffold(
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
            InkWell(
              onTap: () {},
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
        body: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 3.h),
              GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) {
                    return EarnCreditsScreen();
                  }));
                },
                child: Container(
                  height: 7.h,
                  margin:
                      EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.3.h),
                  padding: EdgeInsets.symmetric(horizontal: 2.w),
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
                      Expanded(
                        child: Text(
                          'Get Up to +10000 free credits',
                          style: MyTextStyle.smallMedium
                              .copyWith(fontWeight: FontWeight.w500),
                        ),
                      ),
                      SizedBox(width: 1.w),
                      InkWell(
                        onTap: () {
                          Navigator.push(context,
                              MaterialPageRoute(builder: (context) {
                            return EarnCreditsScreen();
                          }));
                        },
                        child: Container(
                          height: 4.h,
                          padding: EdgeInsets.symmetric(horizontal: 5.w),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: Colors.red.shade600, width: 1.6),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Center(
                            child: Text(
                              'Go',
                              style: MyTextStyle.smallText.copyWith(
                                  color: Colors.red,
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 2.5.h),
              // Special discount container remains as before.
              const SpecialDiscountContainer(),
              SizedBox(height: 2.h),
              // Show welcome offer card if welcome offer data exists.
              if (welcomeOfferData != null)
                OnScreenCard(
                  coinCount: welcomeOfferData!['coins'],
                  // Passing "Welcome" in the percent field so that OnScreenCard displays it as a welcome offer.
                  percent: "Welcome",
                  cashPrice: welcomeOfferData!['price'],
                  onBuy: () {
                    _buyWelcomeOffer(welcomeOfferData!);
                  },
                ),
              // Then show the normal credit plans.
              creditListDetails!.isNotEmpty
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var item in creditListDetails ?? [])
                          OnScreenCard(
                            coinCount: item.credits,
                            percent: item.discount,
                            cashPrice: item.price,
                            onBuy: () {
                              _buyCredits(item);
                            },
                          ),
                      ],
                    )
                  : Column(
                      children: [
                        SizedBox(height: 3.h),
                        SizedBox(
                          height: 3.h,
                          width: 3.h,
                          child: CircularProgressIndicator(),
                        )
                      ],
                    )
            ],
          ),
        ),
      ),
    );
  }
}
