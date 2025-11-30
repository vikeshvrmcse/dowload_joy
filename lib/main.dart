import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zilly_funny_clone/authentication/login_screen.dart';
import 'package:zilly_funny_clone/global_data/global_data.dart';
import 'authentication/authentication_controller.dart';
import 'firebase_options.dart';
import 'package:http/http.dart' as http;
import 'global_data/global_controller.dart';
import 'home/home_screen.dart';
void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(GlobalController());
  bool isLoggedIn = await checkSession();
  await Firebase.initializeApp(
    // options: DefaultFirebaseOptions.currentPlatform,
  ).then((value){
    Get.put(AuthenticationController());
  });
  runApp(MyApp(isLoggedIn: isLoggedIn));
}

Future<bool> checkSession() async {
  final response = await http.get(Uri.parse(GlobalData.sessonUrl));
  final data = jsonDecode(response.body);
  return data["status"] == "success";
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'DownloadJoy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black
      ),
      home: isLoggedIn ? const HomeScreen() : const LoginScreen(),
    );
  }

}

