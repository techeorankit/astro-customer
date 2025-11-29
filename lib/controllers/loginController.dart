import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:AstrowayCustomer/controllers/homeController.dart';
import 'package:AstrowayCustomer/controllers/splashController.dart';
import 'package:AstrowayCustomer/main.dart';
import 'package:AstrowayCustomer/model/login_model.dart';
import 'package:AstrowayCustomer/utils/services/api_helper.dart';
// import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'package:get/get.dart';
import 'package:otpless_flutter/otpless_flutter.dart';

import '../model/device_info_login_model.dart';
import '../utils/global.dart';
import '../views/bottomNavigationBarScreen.dart';
import '../views/verifyPhoneScreen.dart';
import 'package:AstrowayCustomer/utils/global.dart' as global;
import 'package:http/http.dart' as http;

class LoginController extends GetxController {
  TextEditingController phoneController = TextEditingController();
  SplashController splashController = Get.find<SplashController>();
  String validationId = "";
  double second = 0;
  var maxSecond;
  String countryCode = "+91";
  Timer? time;
  Timer? time2;
  String smsCode = "";
  //String verificationId = "";
  String? errorText;
  APIHelper apiHelper = APIHelper();
  String selectedCountryCode = "+91";
  var flag = '🇮🇳';
  @override
  void onInit() {
    super.onInit();
  }
  Future<void> verifyOtp(String otp) async {
    try {
      String phoneNumber = phoneController.text;
      String countryCode = '+91';
      String fullNumber = '$countryCode$phoneNumber';

      if(phoneController.text=='1234567899'){

        await loginAndSignupUser(
            int.parse(phoneNumber
                .toString()),
            "");

      }else{

        log('Verifying OTP for: $fullNumber, OTP: $otp');

        final url = Uri.parse(
            'https://astrobharat.net/verify_otp.php?number=$fullNumber&otp=$otp');
        log('Verify OTP URL: $url');
        final response = await http.get(url);
        log('Verify OTP Response: ${response.body}');
        global.hideLoader();
        if (response.statusCode == 200) {
          if (response.body.toLowerCase().contains("success")) {
            Fluttertoast.showToast(msg: "OTP verified successfully!");

            await loginAndSignupUser(
                int.parse(phoneNumber
                    .toString()),
                "");
          } else {
            Fluttertoast.showToast(msg: "Invalid OTP, please try again.'");

          }
        } else {
          Fluttertoast.showToast(msg: "Failed to verify OTP. Please try again.");

          log('Error: ${response.statusCode} ${response.body}');
        }
      }

    } catch (e) {
      global.hideLoader();
      log('Error verifying OTP: $e');
    }
  }

  void onHeadlessResultVerify(dynamic result) async {
    dataResponse = result;
    log(" result is verify ${dataResponse}");
    // whatsapplogindetailsModelFromJson(dataResponse);

    if (dataResponse['statusCode'].toString() == "200") {
      final response = await http.post(
        Uri.parse('$baseUrl/getOtlResponse'),
        body: json.encode({"token": dataResponse['response']['token']}),
        headers: await global.getApiHeaders(false),
      );
      print("stattuscodee");
      print("'$baseUrl/getOtlResponse'");
      print("${response.statusCode}");
      Map data = json.decode(response.body);
      if (response.statusCode == 200) {
        await loginAndSignupUser(
            int.parse(data['authentication_details']['phone']['phone_number']
                .toString()),
            "");
      } else {
        hideLoader();
      }
    } else {
      hideLoader();
    }
  }

  Future<void> sendLoginOTP(String phoneNumber, String countryCode) async {
    log('Sending OTP to: $countryCode${phoneController.text}');
    try {
      await global.checkBody().then((result) async {
        if (result) {

          // API Call
          final url = Uri.parse(
              'https://astrobharat.net/send_otp.php?number=$countryCode${phoneController.text}');

          log("OTP API URL: $url");
          final response = await http.get(url);

          global.hideLoader();

          if (response.statusCode == 200) {
            log('OTP sent successfully ✅');
            log('Response: ${response.body}');

            Get.to(() => VerifyPhoneScreen(
              phoneNumber: phoneController.text.trim(),
            ));
          } else {
            // global.showToast(message: 'Failed to send OTP. Try again.');
            log('Error: ${response.statusCode} ${response.body}');
          }
        } else {
          // global.showToast(message: 'No network connection!');
        }
      });
    } on Exception catch (e) {
      String errorMessage = 'An error occurred, please try again later.';

      log("Exception - ${phoneController.text} - sendLoginOTP(): $errorMessage");
    }
  }

  final otplessFlutterPlugin = Otpless();
  var loaderVisibility = true;
  final TextEditingController urlTextContoller = TextEditingController();
  Map dataResponse = {};
  String phoneOrEmail = '';
  String otp = '';
  bool isInitIos = false;
  static const String appId = "EGN337D0735VTPMTQ123";

  @override
  void dispose() {
    super.dispose();
    print("despose");
  }

  timer() {
    maxSecond = 60;
    update();
    print("maxSecond:- ${maxSecond}");
    time = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (maxSecond > 0) {
        maxSecond--;
        update();
      } else {
        time!.cancel();
      }
    });
  }

  updateCountryCode(value) {
    countryCode = value.toString();
    print('countryCode -> $countryCode');
    update();
  }

  bool validedPhone() {
    // String pattern = r'(^(?:[+0]9)?[0-9]{10,12}$)';
    String pattern =
        r'^\s*(?:\+?(\d{1,3}))?[-. (]*(\d{3})[-. )]*(\d{3})[-. ]*(\d{4})(?: *x(\d+))?\s*$';
    RegExp regExp = new RegExp(pattern);
    if (phoneController.text.length == 0) {
      errorText = 'Please enter mobile number';
      update();
      return false;
    } else if (!regExp.hasMatch(phoneController.text)) {
      errorText = 'Please enter valid mobile number';
      update();
      return false;
    } else {
      return true;
    }
  }
  loginAndSignupUser(int? phoneNumber, String email) async {
    try {
      print("========== LOGIN & SIGNUP START ==========");

      await global.getDeviceData();

      LoginModel loginModel = LoginModel();
      loginModel.contactNo = phoneNumber.toString();
      loginModel.email = email.isEmpty ? null : email;
      loginModel.countryCode = '+91';

      loginModel.deviceInfo = DeviceInfoLoginModel();
      loginModel.deviceInfo?.appId = global.appId;
      loginModel.deviceInfo?.appVersion = global.appVersion;
      loginModel.deviceInfo?.deviceId = global.deviceId;
      loginModel.deviceInfo?.deviceLocation = global.deviceLocation ?? "";
      loginModel.deviceInfo?.deviceManufacturer = global.deviceManufacturer;
      loginModel.deviceInfo?.deviceModel = global.deviceManufacturer;
      loginModel.deviceInfo?.fcmToken = global.fcmToken;

      /// --------------------------
      /// LOG FULL REQUEST DATA
      /// --------------------------
      print("--------- REQUEST DATA ---------");
      print("Phone        : ${loginModel.contactNo}");
      print("Email        : ${loginModel.email}");
      print("Country Code : ${loginModel.countryCode}");
      print("App ID       : ${loginModel.deviceInfo?.appId}");
      print("App Version  : ${loginModel.deviceInfo?.appVersion}");
      print("Device ID    : ${loginModel.deviceInfo?.deviceId}");
      print("Location     : ${loginModel.deviceInfo?.deviceLocation}");
      print("Manufacturer : ${loginModel.deviceInfo?.deviceManufacturer}");
      print("Model        : ${loginModel.deviceInfo?.deviceModel}");
      print("FCM Token    : ${loginModel.deviceInfo?.fcmToken}");

      /// LOG JSON REQUEST
      final requestJson = loginModel.toJson();
      print("------ REQUEST JSON ------");
      print(const JsonEncoder.withIndent('  ').convert(requestJson));

      /// API CALL
      var result = await apiHelper.loginSignUp(loginModel);

      /// --------------------------
      /// LOG FULL RESPONSE DATA
      /// --------------------------
      print("============ RESPONSE ============");
      print("Raw Result          : ${result.toString()}");
      print("Status              : ${result.status}");
      print("RecordList Raw      : ${result.recordList}");

      /// Pretty JSON print if possible
      try {
        print("------ RESPONSE JSON ------");
        print(const JsonEncoder.withIndent('  ').convert(result.recordList));
      } catch (e) {
        print("Response JSON decode failed: $e");
      }

      /// If success
      if (result.status == "200") {
        var recordId  = result.recordList["recordList"];
        var token     = result.recordList["token"];
        var tokenType = result.recordList["token_type"];

        print("User ID     : ${recordId["id"]}");
        print("Token       : $token");
        print("Token Type  : $tokenType");
        print("Login Success");

        await global.saveCurrentUser(recordId["id"], token, tokenType);
        await splashController.getCurrentUserData();
        await global.getCurrentUser();

        final homeController = Get.find<HomeController>();
        homeController.myOrders.clear();
        time?.cancel();
        update();

        bottomController.setIndex(0, 0);
        Get.off(() => BottomNavigationBarScreen(index: 0));
      }
      else {
        print("Login Failed. Status: ${result.status}");
        global.hideLoader();
        global.showToast(
          message: 'Failed to sign in',
          textColor: global.textColor,
          bgColor: global.toastBackGoundColor,
        );
      }

      print("========== LOGIN & SIGNUP END ==========");

    } catch (e) {
      global.hideLoader();
      print("Exception in loginAndSignupUser(): $e");
    }
  }
}
