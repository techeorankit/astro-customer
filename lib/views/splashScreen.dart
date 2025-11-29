// ignore_for_file: must_be_immutable

import 'package:AstrowayCustomer/controllers/splashController.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/life_cycle_controller.dart';

class SplashScreen extends StatelessWidget {
  SplashScreen({Key? key}) : super(key: key);
  final splashController = Get.put(SplashController());
  final homeCheckController = Get.put(HomeCheckController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              height: 100,
              width: 100,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10), // Optional rounded corners
                color: Colors.white,
              ),
              child: Image.asset(
                'assets/images/splash.png',
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(
              height: 15,
            ),
            GetBuilder<SplashController>(builder: (s) {
              return splashController.appName == ''
                  ? const CircularProgressIndicator()
                  : Text(
                      splashController.appName,
                      style: Get.textTheme.headlineSmall,
                    );
            })
          ],
        ),
      ),
    );
  }
}
