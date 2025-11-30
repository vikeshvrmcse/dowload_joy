import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:zilly_funny_clone/authentication/login_screen.dart';
import 'package:http/http.dart' as http;
import 'package:zilly_funny_clone/global_data/global_data.dart';
import 'package:zilly_funny_clone/home/following/following_video_screen.dart';
import 'package:zilly_funny_clone/home/for_you/for_you_video_screen.dart';
import 'package:zilly_funny_clone/home/profile/profile_screen.dart';
import 'package:zilly_funny_clone/home/search/search_screen.dart';
import 'package:zilly_funny_clone/home/upload_video/upload_controller.dart';
import 'package:zilly_funny_clone/home/upload_video/upload_custom_icon.dart';
import 'package:zilly_funny_clone/home/upload_video/upload_video_screen.dart';

import '../custom_widget/custom_input_field.dart';
import '../global_data/global_controller.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalController globalController = Get.find<GlobalController>();

  List<Widget> text =[];
  List screenList=[
    const ForYouVideo(), const SearchScreen(),const UploadVideoScreen(),const FollowingVideoScreen(),const ProfileScreen()
  ];
  int screenIndex=0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          toolbarHeight: 10,
          automaticallyImplyLeading: false,
        ),
      bottomNavigationBar: BottomNavigationBar(onTap: (index){
        setState(() {
          screenIndex=index;
        });
      },type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.black,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.lightGreenAccent,
        currentIndex: screenIndex,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home),
          label: "Home"
          ),
          BottomNavigationBarItem(icon: Icon(Icons.search),
          label: "Search"
          ),
          BottomNavigationBarItem(icon: UploadCustomIcon(),
          label: "",

          ),
          BottomNavigationBarItem(icon: Icon(Icons.inbox_sharp),
          label: "Following"
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person),
          label: "Me"
          ),

        ],
      ),
       body: screenList[screenIndex]
    );
  }

  List<Widget> customText(Map<String, dynamic> map){
    return map.values.map((value) => Text(value.toString(),style: const TextStyle(
      decoration: TextDecoration.none
    ),)).toList();
  }

  Future<void> logout(BuildContext context) async {
    final response = await http.get(Uri.parse(GlobalData.logoutUrl));
    final data = jsonDecode(response.body);

    if (data["status"] == "success") {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.remove('user_id');

      Get.to(const LoginScreen());
      Get.snackbar(data["status"], data["message"]);
      globalController.showProgressBar.value=false;
    }
  }

  Future<void> logoutUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();  // Remove all stored user data
    Get.to(LoginScreen());
  }

}
