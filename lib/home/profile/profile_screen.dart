import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:zilly_funny_clone/authentication/login_screen.dart';
import 'package:zilly_funny_clone/global_data/global_data.dart';

import '../../global_data/global_controller.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final GlobalController globalController = Get.find<GlobalController>();
  String? userId;
  String? userName;
  String? userEmail;
  String? userPicture;

  @override
  void initState() {
    super.initState();
    userGetData();
  }

  Future<void> userGetData() async {
    SharedPreferences spref = await SharedPreferences.getInstance();
    setState(() {
      userId = spref.getString('user_id');
      userName = spref.getString('user_name');
      userEmail = spref.getString('user_email');
      userPicture = spref.getString('user_picture');
    });

    print("----->${userId}");
    print("------>${userName.toString()}");
    print("------>${userEmail.toString()}");
    print("------>${userPicture.toString()}");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Side Navigation Bar"),backgroundColor: Color(CustomColors.baseColor),),
      drawer: Drawer(
        backgroundColor: Color(CustomColors.baseColor),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(userName ?? 'Guest'),
              accountEmail: Text(userEmail ?? 'No Email'),
              currentAccountPicture: CircleAvatar(
                backgroundImage: userPicture != null && userPicture!.isNotEmpty
                    ? NetworkImage(userPicture!)
                    : const AssetImage("assets/default_profile.png")
                as ImageProvider,
              ),
              decoration: const BoxDecoration(color:  Color(0xFF081100)),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text("Home"),
              onTap: () {
                Navigator.pop(context); // Close the drawer
              },
            ),
            ListTile(
              leading: const Icon(Icons.search),
              title: const Text("Search"),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("Settings"),
              onTap: () {},
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Logout"),
              onTap: logout,
            ),
          ],
        ),
      ),
      body: const Center(child: Text("Main Content", style: TextStyle(fontSize: 24))),
    );
  }

  Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('user_id');
    await http.get(Uri.parse(GlobalData.logoutUrl));
    Get.to(LoginScreen());
    Get.snackbar("Message", "You are logout");
    globalController.showProgressBar.value=false;
  }
}
