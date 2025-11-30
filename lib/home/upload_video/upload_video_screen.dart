import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_circular_progress_bar/simple_circular_progress_bar.dart';
import 'package:video_player/video_player.dart';
import 'package:zilly_funny_clone/global_data/global_data.dart';
import 'package:zilly_funny_clone/home/upload_video/upload_controller.dart';
import 'package:zilly_funny_clone/home/upload_video/upload_video_form_file.dart';

import '../../custom_widget/custom_input_field.dart';
import '../../global_data/global_controller.dart';

class UploadVideoScreen extends StatefulWidget {
  const UploadVideoScreen({super.key});

  @override
  State<UploadVideoScreen> createState() => _UploadVideoScreenState();
}

class _UploadVideoScreenState extends State<UploadVideoScreen> {
  final GlobalController globalController = Get.find<GlobalController>();
  File? _videoFile;
  File? _thumbnailFile;
  VideoPlayerController? videoPlayerController;
  TextEditingController artistSongNameEditingController = TextEditingController();
  TextEditingController songDescriptionEditingController = TextEditingController();
  UploadController uploadController = UploadController();

  /// Picks video from gallery or camera
  Future<void> getVideoFile(ImageSource source) async {
    final pickedFile = await ImagePicker().pickVideo(source: source);
    if (pickedFile != null) {
      setState(() {
        _videoFile = File(pickedFile.path);
        videoPlayerController = VideoPlayerController.file(_videoFile!)
          ..initialize().then((_) {
            setState(() {});
            videoPlayerController!.setVolume(2);
            videoPlayerController!.setLooping(false);
          }).catchError((error) {
            debugPrint("Error initializing video: $error");
          });
      });
    } else {
      Get.snackbar("Error", "No video file selected");
    }
  }

  /// Picks thumbnail image
  Future<void> pickThumbnail() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _thumbnailFile = File(pickedFile.path);
      });
    }
  }

  /// Displays dialog for choosing video source
  void displayDialog() {
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        children: [
          SimpleDialogOption(
            onPressed: () {
              Navigator.pop(context);
              getVideoFile(ImageSource.gallery);
            },
            child: _dialogOption(Icons.image, "Choose from Gallery"),
          ),
          SimpleDialogOption(
            onPressed: () {
              Navigator.pop(context);
              getVideoFile(ImageSource.camera);
            },
            child: _dialogOption(Icons.camera_alt, "Record Video"),
          ),
          SimpleDialogOption(
            onPressed: () {
              Navigator.pop(context);
            },
            child: _dialogOption(Icons.close, "Cancel"),
          ),
        ],
      ),
    );
  }

  /// Helper for dialog options
  Widget _dialogOption(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.lightGreenAccent),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(text, style: const TextStyle(fontSize: 16)),
        ),
      ],
    );
  }

  @override
  void dispose() {
    videoPlayerController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _uploadImageWidget(),
            const SizedBox(height: 20),
            _uploadButton(),
          ],
        ),
      ),
    );
  }

  /// Upload Image Placeholder
  Widget _uploadImageWidget() {
    return Container(
      width: 150,
      height: 150,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.lightGreenAccent, width: 3),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Image.asset("images/upload_image.png"),
      ),
    );
  }

  /// Upload Button
  Widget _uploadButton() {
    return ElevatedButton(
      onPressed: () {
        _showBottomSheet();
      },
      style: ElevatedButton.styleFrom(
        shadowColor: Colors.white,
        elevation: 5,
        backgroundColor: Colors.black,
        foregroundColor: Colors.lightGreenAccent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Colors.lightGreenAccent, width: 1),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
      child: const Text("Upload Now", style: TextStyle(fontSize: 20)),
    );
  }

  /// Input Field Widget
  Widget inputField(TextEditingController controller, String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(2.0),
      margin: const EdgeInsets.symmetric(horizontal: 10),
      child: CustomInputField(
        textEditingController: controller,
        labelString: label,
        isObsecure: false,
        iconData: icon,
      ),
    );
  }

  /// Bottom Sheet for Upload
  void _showBottomSheet({bool isUpdate = false}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Color(CustomColors.baseColor),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isUpdate ? "Update Video" : "Upload Video",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 25, color: Colors.white),
              ),
              const SizedBox(height: 20),
              inputField(artistSongNameEditingController, "Enter title", Icons.title),
              const SizedBox(height: 20),
              inputField(songDescriptionEditingController, "Enter description", Icons.description),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _iconButton(Icons.video_collection_rounded, "Select Video", displayDialog),
                  _iconButton(Icons.image, "Select Thumbnail", pickThumbnail),
                ],
              ),
              const SizedBox(height: 20),
              _uploadNowButton(),
            ],
          ),
        );
      },
    );
  }

  /// Icon Button
  Widget _iconButton(IconData icon, String text, Function onPressed) {
    return Container(
      width: 145,
      child: ElevatedButton(
        onPressed: () => onPressed(),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          shadowColor: Colors.lightGreenAccent,
          elevation: 7,
          foregroundColor: Colors.lightGreenAccent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Colors.lightGreenAccent, width: 1),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Icon(icon, size: 30),
              Text(text, style: const TextStyle(fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }

  /// Upload Now Button
  Widget _uploadNowButton() {
    return Obx(()=>globalController.showProgressBar.value?SimpleCircularProgressBar(
      size: 40,
      progressColors: [Colors.black, Colors.green, Colors.lightGreenAccent, Colors.yellowAccent],
      backColor: Colors.transparent,
      animationDuration: 1,
    ):Container(
      margin: EdgeInsets.only(bottom: 20.0),
      width: 300,
      child: Padding(
        padding: const EdgeInsets.all(1.0),
        child:OutlinedButton(
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.all(8),
            shadowColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11.0),
            ),
          ),
          onPressed: () async {
            String artistSongName = artistSongNameEditingController.text;
            String songDescription = songDescriptionEditingController.text;
            SharedPreferences prefs = await SharedPreferences.getInstance();
            String? uid = prefs.getString('user_id');

            if (artistSongName.isNotEmpty && songDescription.isNotEmpty && uid != null && _thumbnailFile != null && _videoFile != null) {
              uploadController.uploadDataInDatabase(uid, artistSongName, songDescription, _thumbnailFile!, _videoFile!);
            } else {
              Get.snackbar("Error", "❌ Please fill all fields and select video & thumbnail.");
            }
          },
          child: const Icon(Icons.upload, size: 40,),
        ),
      ),
      ),
    );
  }
}
