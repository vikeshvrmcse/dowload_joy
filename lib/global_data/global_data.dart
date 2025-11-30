import 'package:get/get.dart';

class GlobalData extends GetxController{
  static String ip="192.168.96.60";
  var showProgressBar=false.obs;
  static  String insertUrl="http://${ip}:8280/download_joy/user_credential.php";
  static  String loginUrl="http://${ip}:8280/download_joy/login.php";
  static  String sessonUrl="http://${ip}:8280/download_joy/session.php";
  static  String logoutUrl="http://${ip}:8280/download_joy/logout.php";
  static  String uploadVideoUrl="http://${ip}:8280/download_joy/upload_video.php";
  static  String fetchVideoUrl="http://${ip}:8280/download_joy/fetch_videos.php";
  static  String likeDislike="http://${ip}:8280/download_joy/like_dislike.php";
}

class CustomColors{
  static int baseColor=0xFF081100;
}