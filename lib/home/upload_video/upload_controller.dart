import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:zilly_funny_clone/home/home_screen.dart';
import 'package:zilly_funny_clone/home/upload_video/upload_video_screen.dart';
import '../../global_data/global_controller.dart';
import '../../global_data/global_data.dart';

class UploadController extends GetxController {
  final GlobalController globalController = Get.find<GlobalController>();

  Future<void> uploadDataInDatabase(
      String id,
      String songName,
      String songDescription,
      File thumbnailPath,
      File shortVideoPath,
      ) async {
    try {
      Get.snackbar("Success", "✅ Video uploaded successfully!");
      if (!thumbnailPath.existsSync() || !shortVideoPath.existsSync()) {
        Get.snackbar("Error", "❌ Thumbnail or video file not found.");
        return;
      }

      String thumbnailName = path.basename(thumbnailPath.path);
      String shortVideoName = path.basename(shortVideoPath.path);

      var uploadUri = Uri.parse(GlobalData.uploadVideoUrl);
      var request = http.MultipartRequest('POST', uploadUri);

      request.fields['userId'] = id;
      request.fields['videoId'] = "DJ_VID_${DateTime.now().microsecondsSinceEpoch}";
      request.fields['artistName'] = songName;
      request.fields['artistDescription'] = songDescription;

      request.files.add(await http.MultipartFile.fromPath(
        'videoThumbnail',
        thumbnailPath.path,
        filename: thumbnailName,
      ));

      request.files.add(await http.MultipartFile.fromPath(
        'video',
        shortVideoPath.path,
        filename: shortVideoName,
      ));

      var response = await request.send();
      var responseBody = await response.stream.bytesToString();

      // ✅ Handle empty or invalid JSON response
      if (responseBody.isEmpty) {
        throw FormatException("Received empty response from server.");
      }

      var data;
      try {
        data = jsonDecode(responseBody);
      } catch (e) {
        throw FormatException("Invalid JSON response: $responseBody");
      }

      if (response.statusCode == 200 && data != null && data is Map<String, dynamic>) {
        print("✅ Upload Successful!");
        print("Success: ${data['status']}");
        Get.snackbar(data['status'] ?? "Success", data['message'] ?? "Video uploaded successfully.");
        globalController.showProgressBar.value=false;
        Get.to(const HomeScreen());
      } else {
        print("❌ Upload Failed: ${response.reasonPhrase}");
        Get.snackbar("Upload video failed", '${data['message'] ?? response.reasonPhrase}');
        // GlobalData.showProgressBar = false;
        globalController.showProgressBar.value=false;

      }
    } catch (e) {
      Get.snackbar("Error", "❌ Upload failed: $e");
      print("❌ Network Error: $e");

      if (e is FormatException) {
        Get.snackbar("Error", "❌ Server returned an invalid response format.");
      } else {
        Get.snackbar("Network issue", "❌ Mobile network or IP address change.");
      }

      // GlobalData.showProgressBar = false;
      globalController.showProgressBar.value=false;
    }
    finally {
      // Hide progress bar
    }
  }
}
