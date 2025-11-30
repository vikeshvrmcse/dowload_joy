import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_circular_progress_bar/simple_circular_progress_bar.dart';
import 'package:video_player/video_player.dart';
import 'package:zilly_funny_clone/global_data/global_data.dart';
import 'package:zilly_funny_clone/home/upload_video/upload_controller.dart';
import '../../custom_widget/custom_input_field.dart';
import '../../global_data/global_controller.dart';

class UploadVideoFormFile extends StatefulWidget {
  final File videoFile;
  final String videoPath;

  const UploadVideoFormFile({super.key, required this.videoFile, required this.videoPath});

  @override
  State<UploadVideoFormFile> createState() => _UploadVideoFormFileState();
}

class _UploadVideoFormFileState extends State<UploadVideoFormFile> {
  File? _thumbnailFile;
  bool cond = false;
  VideoPlayerController? videoPlayerController;
  TextEditingController artistSongNameEditingController = TextEditingController();
  TextEditingController songDescriptionEditingController = TextEditingController();
  UploadController uploadController = UploadController();
  final GlobalController globalController = Get.find<GlobalController>();
  Future<void> pickThumbnail() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _thumbnailFile = File(pickedFile.path);
      });
    }
  }

  @override
  void initState() {
    super.initState();

    if (widget.videoFile != null) {
      videoPlayerController = VideoPlayerController.file(widget.videoFile);
      videoPlayerController!.initialize().then((_) {
        setState(() {}); // Ensures UI updates after video initializes
        //videoPlayerController!.play();
        videoPlayerController!.setVolume(2);
        videoPlayerController!.setLooping(false);
      }).catchError((error) {
        debugPrint("Error initializing video: $error");
      });
    } else {
      debugPrint("Video file is null");
    }
  }


  @override
  void dispose() {
    videoPlayerController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Watch video")),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height / 1.4,
                child: videoPlayerController != null && videoPlayerController!.value.isInitialized
                    ? VideoPlayer(videoPlayerController!)
                    : const Center(child: CircularProgressIndicator()),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Get.snackbar("Message", "App testing");
                  showModalBottomSheet(
                    context: context,
                    builder: (context) {
                      return getBottomSheet();
                    },
                  );
                },
                style: ElevatedButton.styleFrom(
                  shadowColor: Colors.white,
                  elevation: 5,
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.lightGreenAccent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Colors.lightGreenAccent, width: 1)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                child: const Text("Upload Now", style: TextStyle(fontWeight: FontWeight.w100, fontSize: 20)),
              ),
              const SizedBox(height: 15),
                  Obx(() => globalController.showProgressBar.value? const SimpleCircularProgressBar(
                size: 40,
                progressColors: [Colors.black, Colors.green, Colors.lightGreenAccent, Colors.yellowAccent],
                backColor: Colors.transparent,
                animationDuration: 5,
              )
                  : Column(
                children: [

                ],
              ),
                  )
            ],
          ),
        ),
      ),
    );
  }

  Widget inputField(TextEditingController controller, String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      width: MediaQuery.of(context).size.width,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: CustomInputField(
        textEditingController: controller,
        labelString: label,
        isObsecure: false,
        iconData: icon,
      ),
    );
  }

  Widget getBottomSheet({bool isUpdate = false}) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            isUpdate ? "Update note in database" : "Add note in database",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
          ),
          const SizedBox(height: 20),
          inputField(artistSongNameEditingController, "Enter title", Icons.title),
          const SizedBox(height: 20),
          inputField(songDescriptionEditingController, "Enter description", Icons.description),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,

            children: [
               Container(
                 width: 170,
                 child: ElevatedButton(
                    onPressed: pickThumbnail,
                    child: const Icon(Icons.video_collection_rounded),
                    style: ElevatedButton.styleFrom(
                      shadowColor: Colors.white,
                      elevation: 5,
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.lightGreenAccent,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: Colors.lightGreenAccent, width: 1)),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    ),
                  ),
               ),

               ElevatedButton(
                onPressed: pickThumbnail,
                child: const Icon(Icons.camera_alt_outlined),
                style: ElevatedButton.styleFrom(
                  shadowColor: Colors.white,
                  elevation: 5,
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.lightGreenAccent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Colors.lightGreenAccent, width: 1)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                ),
              ),
            ],
          ),
          SizedBox(height: 20,),
          Row(
            children: [
              SizedBox(width: 28,),
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    String artistSongName = artistSongNameEditingController.text;
                    String songDescription = songDescriptionEditingController.text;

                    SharedPreferences prefs = await SharedPreferences.getInstance();
                    String? uid = prefs.getString('user_id');

                    if (artistSongName.isNotEmpty &&
                        songDescription.isNotEmpty &&
                        uid != null &&
                        _thumbnailFile != null) {
                      uploadController.uploadDataInDatabase(uid, artistSongName, songDescription, _thumbnailFile!, widget.videoFile);
                    } else {
                      Get.snackbar("Error: $uid", "❌ Please fill all fields and select a thumbnail.");

                    }
                  },
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11.0),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: const Text("Upload now", style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w100
                    ),),
                  ),
                ),
              ),

              SizedBox(width: 25,),
            ],
          ),
        ],
      ),
    );
  }
}
