import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:http/http.dart' as http;
import 'package:path/path.dart';
import 'package:zilly_funny_clone/authentication/login_screen.dart';
import 'package:zilly_funny_clone/authentication/registration_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zilly_funny_clone/home/home_screen.dart';
import '../global_data/global_controller.dart';
import '../global_data/global_data.dart';
class AuthenticationController extends GetxController {
  static AuthenticationController instanceAuth = Get.find();
  final GlobalController globalController = Get.find<GlobalController>();
  Rx<File?> _pickedFile = Rx<File?>(null);
  File? get profileImage => _pickedFile.value;

  void chooseImageFromGallery() async {
    final pickedImageFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedImageFile != null) {
      _pickedFile.value = File(pickedImageFile.path);
      Get.snackbar("Profile image", "You have successfully selected an image from the gallery");
    }
  }

  void captureImageFromCamera() async {
    final pickedImageFile = await ImagePicker().pickImage(source: ImageSource.camera);
    if (pickedImageFile != null) {
      _pickedFile.value = File(pickedImageFile.path);
      Get.snackbar("Profile", "You have successfully captured an image with the camera");
    }
  }

  void createNewAccount(File userPicture, String userName, String userEmail, String userPassword)async{
    String name=path.basename(userPicture.path);
      var insertUri=Uri.parse(GlobalData.insertUrl);
      var request= http.MultipartRequest('POST',insertUri);

      request.fields['userName']=userName;
      request.fields['userEmail']=userEmail;
      request.fields['userPassword']=userPassword;
      request.files.add(await http.MultipartFile.fromPath('userPicture',userPicture.path,filename:name));

      try {
        var response=await request.send();
        var responseBody = await response.stream.bytesToString();
        var data = jsonDecode(responseBody);
        if(response.statusCode==200){
          print("Success: ${data['success']}");
          Get.snackbar('Account create', 'Successfully:${data['success']}');
          globalController.showProgressBar.value=false;
          Get.to(LoginScreen());
        }
        else{

          Get.snackbar("Upload failed",'${response.reasonPhrase}');
          globalController.showProgressBar.value=false;
        }
      } on Exception catch (e) {
        print("=================||||||||||||ANTH||||||||||||=================");
        print(e);
        Get.snackbar("Network issue",'Mobile network or IP address change.');
        globalController.showProgressBar.value=false;
        print("=================||||||||||||ANTH||||||||||||=================");
        Get.to(RegistrationScreen());
      }
  }

  void loginNow({required String email, required String password})async{
    String apiUrl = GlobalData.loginUrl; // Change to your server URL

    final response = await http.post(
      Uri.parse(apiUrl),
      body: {
        "email": email,
        "password": password,
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['success']) {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_id', data['user']['id'].toString());
        await prefs.setString('user_name', data['user']['name']);
        await prefs.setString('user_email', data['user']['email']);
        await prefs.setString('user_picture', data['user']['picture']);
        print(data['user']);
        // Navigate to home screen
        Get.to(HomeScreen());
      } else {
        Get.snackbar("Login failed","${data['message']}");
        globalController.showProgressBar.value=false;
      }
    } else {
      Get.snackbar("Network error","${response.statusCode}");
      globalController.showProgressBar.value=false;
    }
  }
}
