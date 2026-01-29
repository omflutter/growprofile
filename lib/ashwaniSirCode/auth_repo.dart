// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:http/http.dart';
//
//
// final authRepositryProvider = Provider((ref) => AuthRepo());
//
// class AuthRepo {
//   static final Dio _dio = Dio();
// // ******************** LOGIN ***************************
//   Future<OtpModel?> login(String phoneNumber, BuildContext context) async {
//     try {
//       // Define the login endpoint
//       String loginUrl = '${AppConfig.baseUrl}/provider-log-in';
//
//       final formData = FormData.fromMap({
//         'phone': phoneNumber,
//       });
//
//       // Make the POST request
//       final Response response = await _dio.post(
//         loginUrl,
//         data: formData,
//       );
//
//       // Check if the request was successful (status code 200)
//       if (response.statusCode == 200) {
//         // Parse the response data into OtpModel
//         final otpData = OtpModel.fromJson(response.data);
//
//         // Return the parsed OtpModel
//         return otpData;
//       } else {
//         // If the request was not successful, throw an exception
//         throw DioException(
//           requestOptions: response.requestOptions,
//           response: response,
//         );
//       }
//     } catch (error) {
//       // Handle any Dio errors or exceptions
//       print('Error during login request: $error');
//       MyToast.failToast(error.toString(), context);
//       rethrow;
//     }
//   }
//
// // ******************** REGISTERATION ***************************
//   static Future register({
//     required String ownerFirstName,
//     required String ownerLastName,
//     required int ownerPhone,
//     required String ownerEmail,
//     required String ownerIdProof,
//     required String shopName,
//     required String shopAddress,
//     required int shopPhoneNumber,
//     required String shopGstNumber,
//     required int shopCatId,
//     required String shopImage,
//     required String shopLogo,
//     required String shopWebsite,
//     required int redeemer,
//     required BuildContext context,
//   }) async {
//     try {
//       String registrationUrl = '${AppConfig.baseUrl}/provider-register';
//       final formData = FormData.fromMap({
//         'owner_first_name': ownerFirstName,
//         'owner_last_name': ownerLastName,
//         'owner_phone': ownerPhone,
//         'owner_email': ownerEmail,
//         'owner_id_proof': ownerIdProof,
//         'shop_name': shopName,
//         'shop_address': shopAddress,
//         'shop_phone_number': shopPhoneNumber,
//         'shop_gst_number': shopGstNumber,
//         'shop_category_id': shopCatId,
//         'shop_image': shopImage,
//         'shop_logo': shopLogo,
//         'shop_website_link': shopWebsite,
//         'redeemer': 0,
//       });
//       final Response response = await _dio.post(
//         registrationUrl,
//         data: formData,
//       );
//       if (response.statusCode == 200) {
//         final registrationData = response.data;
//         return registrationData;
//       } else {
//         throw DioException(
//           requestOptions: response.requestOptions,
//           response: response,
//         );
//       }
//     } catch (error) {
//       // Handle any Dio errors or exceptions
//       print('Error during registration request: $error');
//       MyToast.failToast(error.toString(), context);
//       rethrow;
//     }
//   }
//
// // ******************** OTP Verification ***************************
//   Future<LoginSuccessModel?> verifyOtp(
//       String phoneNumber, String otp, BuildContext context) async {
//     try {
//       String verifyOtpUrl = '${AppConfig.baseUrl}/provider-verify-otp';
//       final formData = FormData.fromMap({
//         'phone': phoneNumber,
//         'otp': otp,
//       });
//       final Response response = await _dio.post(
//         verifyOtpUrl,
//         data: formData,
//       );
//       print(response.data);
//       if (response.statusCode == 200) {
//         if (response.data is List<dynamic>) {
//           if (response.data.isNotEmpty) {
//             final userData = LoginSuccessModel.fromJson(response.data[0]);
//             return userData;
//           }
//         } else if (response.data is Map<String, dynamic>) {
//           final userData = LoginSuccessModel.fromJson(response.data);
//           return userData;
//         }
//       }
//       throw DioException(
//         requestOptions: response.requestOptions,
//         response: response,
//       );
//     } catch (error) {
//       MyToast.failToast(error.toString(), context);
//       rethrow;
//     }
//   }
//
// // ******************** UPLOAD MEDIA ***************************
//   static Future<UploadMediaModel?> uploadMedia(
//     File file,
//     BuildContext context,
//     bool isMobile,
//   ) async {
//     try {
//       String uploadMediaUrl = '${AppConfig.baseUrl}/provider-upload-media';
//       final formData = FormData.fromMap({
//         'file': isMobile
//             ? await MultipartFile.fromFile(file.path)
//             : MultipartFile.fromBytes(
//                 file.readAsBytes() as List<int>,
//               ),
//       });
//       final Response response = await _dio.post(
//         uploadMediaUrl,
//         data: formData,
//       );
//
//       print(response.data);
//
//       if (response.statusCode == 200) {
//         final mediaData = UploadMediaModel.fromJson(response.data);
//         return mediaData;
//       } else {
//         throw DioException(
//           requestOptions: response.requestOptions,
//           response: response,
//         );
//       }
//     } catch (error) {
//       MyToast.failToast(error.toString(), context);
//       rethrow;
//     }
//   }
//
// // ******************** GET SHOP CATEGORY ***************************
//   static Future<ShopCategoryModel?> getShopCategory(
//     BuildContext context,
//   ) async {
//     try {
//       String shopCategoryUrl =
//           '${AppConfig.baseUrl}/provider-get-shop-categories';
//
//       final Response response = await _dio.get(
//         shopCategoryUrl,
//       );
//
//       print(response.data);
//
//       if (response.statusCode == 200) {
//         final shopCategoryData = ShopCategoryModel.fromJson(response.data);
//         return shopCategoryData;
//       } else {
//         throw DioException(
//           requestOptions: response.requestOptions,
//           response: response,
//         );
//       }
//     } catch (error) {
//       // ignore: use_build_context_synchronously
//       MyToast.failToast(error.toString(), context);
//       rethrow;
//     }
//   }
//
//   // *********************** LOGOUT ****************************
//   Future logout(String authToken, BuildContext context) async {
//     try {
//       String logoutUrl = '${AppConfig.baseUrl}/provider-log-out';
//       final header = {
//         'auth-token': authToken,
//       };
//       final Response response =
//           await _dio.delete(logoutUrl, options: Options(headers: header));
//       if (response.statusCode == 200) {
//         print(response.data);
//       } else {
//         // If the request was not successful, throw an exception
//         throw DioException(
//           requestOptions: response.requestOptions,
//           response: response,
//         );
//       }
//     } catch (error) {
//       // Handle any Dio errors or exceptions
//       print('Error during logout request: $error');
//       MyToast.failToast(error.toString(), context);
//       rethrow;
//     }
//   }
// }
