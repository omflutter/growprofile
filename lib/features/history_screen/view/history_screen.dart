import 'dart:convert';
import 'package:easy_url_launcher/easy_url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:growprofile/features/history_screen/history_model/history_model.dart'; // For service history model
import 'package:growprofile/widgets/my_scaffold_messenger.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../../../../app_config/colors.dart';
import '../../../app_config/text.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  History? historyData; // For service history
  TransactionHistory? transactionData; // For transaction history
  bool isServiceLoading = true;
  bool isTransactionLoading = true;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    // Initialize TabController for 2 tabs
    _tabController = TabController(length: 2, vsync: this);
    fetchHistoryData();
    fetchTransactionHistoryData();
  }

  Future<void> fetchHistoryData() async {
    String url = 'http://72.61.229.6/bot/index.php/get-history';
    SharedPreferences authPrefs = await SharedPreferences.getInstance();
    String? authToken = authPrefs.getString('auth_token_v2');

    if (authToken == null) {
      CustomSnackbar.show(context, 'Authentication token not found.');
      return;
    }

    var headers = {'auth-token': authToken};

    try {
      var response = await http.get(Uri.parse(url), headers: headers);
      if (response.statusCode == 200) {
        setState(() {
          historyData = History.fromJson(jsonDecode(response.body));
        });
      } else {
        CustomSnackbar.show(context, 'Failed to load history data.');
      }
    } catch (e) {
      CustomSnackbar.show(context, 'Error in fetching history.');
    } finally {
      setState(() {
        isServiceLoading = false;
      });
    }
  }

  Future<void> fetchTransactionHistoryData() async {
    // Replace with your actual transaction history endpoint.
    String url =
        'http://72.61.229.6/bot/index.php/get-store-transaction-history';
    SharedPreferences authPrefs = await SharedPreferences.getInstance();
    String? authToken = authPrefs.getString('auth_token_v2');

    if (authToken == null) {
      CustomSnackbar.show(context, 'Authentication token not found.');
      return;
    }

    var headers = {'auth-token': authToken};

    try {
      var response = await http.get(Uri.parse(url), headers: headers);
      if (response.statusCode == 200) {
        setState(() {
          transactionData =
              TransactionHistory.fromJson(jsonDecode(response.body));
        });
      } else {
        CustomSnackbar.show(context, 'Failed to load transaction history.');
      }
    } catch (e) {
      CustomSnackbar.show(context, 'Error in fetching transaction history.');
    } finally {
      setState(() {
        isTransactionLoading = false;
      });
    }
  }

  // Helper method to get a color based on the status (for service history)
  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'canceled':
        return Colors.red;
      case 'processing':
        return Colors.orange;
      case 'pending':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String formatDateTime(String dateTimeStr) {
    DateTime dateTime = DateTime.parse(dateTimeStr);
    return DateFormat('hh:mm a, d\'th\' MMMM yyyy').format(dateTime);
  }

  Widget myRow(String title, String subTitle) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$title',
            style: MyTextStyle.verySmall
                .copyWith(color: Colors.black, fontWeight: FontWeight.w500),
          ),
          Expanded(
            child: Text(
              ' $subTitle',
              style:
                  MyTextStyle.verySmall.copyWith(color: Colors.grey.shade900),
            ),
          ),
        ],
      ),
    );
  }

  Widget myMainRow(String title, String subTitle) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$title',
            style: MyTextStyle.verySmall.copyWith(
                color: Colors.grey.shade700, fontWeight: FontWeight.w500),
          ),
          Expanded(
            child: Text(
              ' $subTitle',
              style:
                  MyTextStyle.verySmall.copyWith(color: Colors.grey.shade700),
            ),
          ),
        ],
      ),
    );
  }

  _showServiceDetailDialog(BuildContext context, Detail detail) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(1.h),
          ),
          surfaceTintColor: Colors.white,
          child: Container(
            width: 73.w,
            padding: EdgeInsets.all(0.4.h),
            child: Container(
              padding: EdgeInsets.all(2.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(1.h),
                border: Border(
                  right: BorderSide(color: Colors.green, width: 4),
                  bottom: BorderSide(color: Colors.green, width: 4),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.center,
                    child: Text(
                      'Service Details',
                      style: MyTextStyle.smallMedium
                          .copyWith(fontWeight: FontWeight.w500),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  myRow('Name: ', detail.name),
                  myRow('Service Code: ', detail.serviceCode),
                  GestureDetector(
                    onTap: () async {
                      try {
                        await EasyLauncher.url(url: detail.link);
                      } catch (e) {
                        CustomSnackbar.show(context, 'Cannot open url');
                      }
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Link:  ',
                          style: MyTextStyle.verySmall.copyWith(
                              color: Colors.black, fontWeight: FontWeight.w500),
                        ),
                        Expanded(
                          child: Text(
                            detail.link,
                            style: MyTextStyle.verySmall.copyWith(
                                color: Colors.blue,
                                decoration: TextDecoration.underline,
                                decorationColor: Colors.blue),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  myRow('Target: ', detail.target),
                  myRow('Created On: ', formatDateTime(detail.createdAt)),
                  SizedBox(height: 6.h),
                  Align(
                    alignment: Alignment.center,
                    child: Container(
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border:
                            Border.all(color: Colors.grey.shade400, width: 1.5),
                        borderRadius: BorderRadius.circular(1.h),
                      ),
                      child: Center(
                        child: Text(
                          'Back',
                          style: MyTextStyle.verySmall.copyWith(
                              color: Colors.black, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildServiceHistoryItem(Detail detail) {
    return GestureDetector(
      onTap: () => _showServiceDetailDialog(context, detail),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 2.3.w, vertical: 1.3.h),
        margin: EdgeInsets.symmetric(vertical: 1.5.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(1.2.h),
          border: Border.all(color: Colors.grey.shade300, width: 1.6),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              spreadRadius: 3,
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // First row: Service Name and Status Chip
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'Service Name: ${detail.name}',
                    style: MyTextStyle.verySmall
                        .copyWith(fontWeight: FontWeight.w500),
                  ),
                ),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                  decoration: BoxDecoration(
                    color: getStatusColor(detail.status).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(1.h),
                  ),
                  child: Text(
                    detail.status,
                    style: MyTextStyle.verySmall.copyWith(
                      fontWeight: FontWeight.w500,
                      color: getStatusColor(detail.status),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 1.h),
            // Second row: Created At date
            Text(
              'Order Date: ${formatDateTime(detail.createdAt)}',
              style:
                  MyTextStyle.verySmall.copyWith(color: Colors.grey.shade700),
            ),
            SizedBox(height: 1.h),
            // Third row: Link and target details
            GestureDetector(
              onTap: () async {
                try {
                  await EasyLauncher.url(url: detail.link);
                } catch (e) {
                  CustomSnackbar.show(context, 'Cannot open url');
                }
              },
              child: Row(
                children: [
                  Text(
                    'Link: ',
                    style: MyTextStyle.verySmall.copyWith(
                        fontWeight: FontWeight.w500, color: Colors.black),
                  ),
                  Expanded(
                    child: Text(
                      detail.link,
                      style: MyTextStyle.verySmall.copyWith(
                          fontWeight: FontWeight.w500,
                          color: Colors.blue,
                          decoration: TextDecoration.underline),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 1.h),
            Row(
              children: [
                Expanded(
                  child: myMainRow("Objective: ", detail.target),
                ),
                Expanded(
                  child: myMainRow("Order No: ", detail.orderNo),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionHistoryItem(TransactionDetail detail) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 2.3.w, vertical: 1.3.h),
      margin: EdgeInsets.symmetric(vertical: 1.5.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(1.2.h),
        border: Border.all(color: Colors.grey.shade300, width: 1.6),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 3,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Transaction ID and Type Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Transaction ID: ${detail.transactionId}',
                  style: MyTextStyle.verySmall
                      .copyWith(fontWeight: FontWeight.w500),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: detail.transactionType.toLowerCase() == 'purchase'
                      ? Colors.green.withOpacity(0.2)
                      : Colors.orange.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(1.h),
                ),
                child: Text(
                  detail.transactionType.capitalize(),
                  style: MyTextStyle.verySmall.copyWith(
                    fontWeight: FontWeight.w500,
                    color: detail.transactionType.toLowerCase() == 'purchase'
                        ? Colors.green
                        : Colors.orange,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          // Amount and Points Earned
          Text(
            'Amount Paid: \₹${detail.amountPaid}',
            style: MyTextStyle.verySmall.copyWith(color: Colors.grey.shade700),
          ),
          SizedBox(height: 0.5.h),
          Text(
            'Points Earned: ${detail.pointsEarned}',
            style: MyTextStyle.verySmall.copyWith(color: Colors.grey.shade700),
          ),
          SizedBox(height: 1.h),
          // Date and User Info
          Text(
            'Date: ${formatDateTime(detail.createdAt)}',
            style: MyTextStyle.verySmall.copyWith(color: Colors.grey.shade700),
          ),
          SizedBox(height: 0.5.h),
          // If the transaction type is referral, display the referrer name
          if (detail.transactionType.toLowerCase() == 'referral' &&
              detail.referrerName != null)
            Padding(
              padding: EdgeInsets.only(top: 0.5.h),
              child: Text(
                'Referrer: ${detail.referrerName}',
                style:
                    MyTextStyle.verySmall.copyWith(color: Colors.grey.shade700),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            backgroundColor: myLightGreyColor,
            systemOverlayStyle:
                const SystemUiOverlayStyle(statusBarColor: Colors.black),
            centerTitle: true,
            title: Text(
              'History',
              style: MyTextStyle.mediumLarge
                  .copyWith(color: Colors.white, fontWeight: FontWeight.w500),
            ),
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              tabs: const [
                Tab(text: 'Service History'),
                Tab(text: 'Transaction History'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              // Service History Tab
              isServiceLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Colors.black,
                      ),
                    )
                  : historyData?.details != null &&
                          historyData!.details!.isNotEmpty
                      ? ListView.builder(
                          padding: EdgeInsets.symmetric(
                              horizontal: 4.w, vertical: 2.h),
                          itemCount: historyData!.details!.length,
                          itemBuilder: (context, index) {
                            final detail = historyData!.details![index];
                            return _buildServiceHistoryItem(detail);
                          },
                        )
                      : Center(
                          child: Text(
                            "You haven't purchased any service.",
                            style: MyTextStyle.mediumText.copyWith(
                              color: Colors.black,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
              // Transaction History Tab
              isTransactionLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Colors.black,
                      ),
                    )
                  : transactionData?.details != null &&
                          transactionData!.details!.isNotEmpty
                      ? ListView.builder(
                          padding: EdgeInsets.symmetric(
                              horizontal: 4.w, vertical: 2.h),
                          itemCount: transactionData!.details!.length,
                          itemBuilder: (context, index) {
                            final detail = transactionData!.details![index];
                            return _buildTransactionHistoryItem(detail);
                          },
                        )
                      : Center(
                          child: Text(
                            "No transaction history found.",
                            style: MyTextStyle.mediumText.copyWith(
                              color: Colors.black,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
            ],
          ),
        ),
      ),
    );
  }
}

// Extension to capitalize a string (for Transaction Type text)
extension StringCasingExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}

///
/// Transaction History Model
///

class TransactionHistory {
  final String status;
  final String message;
  final List<TransactionDetail>? details;

  TransactionHistory({
    required this.status,
    required this.message,
    this.details,
  });

  factory TransactionHistory.fromJson(Map<String, dynamic> json) {
    return TransactionHistory(
      status: json['status'] as String,
      message: json['message'] as String,
      details: (json['details'] as List<dynamic>?)
          ?.map((detailJson) =>
              TransactionDetail.fromJson(detailJson as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'details': details?.map((detail) => detail.toJson()).toList(),
    };
  }
}

class TransactionDetail {
  final String id;
  final String transactionId;
  final String userId;
  final String amountPaid;
  final String planId;
  final String pointsEarned;
  final String? referrerId;
  final String? referrerType;
  final String createdAt;
  final String transactionType;
  final String userName;
  final String? referrerName;

  TransactionDetail({
    required this.id,
    required this.transactionId,
    required this.userId,
    required this.amountPaid,
    required this.planId,
    required this.pointsEarned,
    this.referrerId,
    this.referrerType,
    required this.createdAt,
    required this.transactionType,
    required this.userName,
    this.referrerName,
  });

  factory TransactionDetail.fromJson(Map<String, dynamic> json) {
    return TransactionDetail(
      id: json['id'] as String,
      transactionId: json['transaction_id'] as String,
      userId: json['user_id'] as String,
      amountPaid: json['amount_paid'] as String,
      planId: json['plan_id'] as String,
      pointsEarned: json['points_earned'] as String,
      referrerId: json['referrer_id']?.toString(),
      referrerType: json['referrer_type']?.toString(),
      createdAt: json['created_at'] as String,
      transactionType: json['transaction_type'] as String,
      userName: json['user_name'] as String,
      referrerName: json['referrer_name']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transaction_id': transactionId,
      'user_id': userId,
      'amount_paid': amountPaid,
      'plan_id': planId,
      'points_earned': pointsEarned,
      'referrer_id': referrerId,
      'referrer_type': referrerType,
      'created_at': createdAt,
      'transaction_type': transactionType,
      'user_name': userName,
      'referrer_name': referrerName,
    };
  }
}
