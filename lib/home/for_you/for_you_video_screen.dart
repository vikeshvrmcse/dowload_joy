import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../global_data/global_data.dart';
import '../upload_video/video_model.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:open_file/open_file.dart';

class ForYouVideo extends StatefulWidget {
  const ForYouVideo({super.key});

  @override
  State<ForYouVideo> createState() => _ForYouVideoState();
}

class _ForYouVideoState extends State<ForYouVideo> {
  List<VideoModel> videos = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchVideos();
  }



  Future<void> fetchVideos() async {
    try {
      final response = await http.get(Uri.parse(GlobalData.fetchVideoUrl));
      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse["status"] == "success") {
          List<VideoModel> loadedVideos = (jsonResponse["videos"] as List)
              .map((data) => VideoModel.fromJson(data))
              .toList();

          setState(() {
            videos = loadedVideos;
            isLoading = false;
          });
        } else {
          print("Error: ${jsonResponse['message']}");
          setState(() => isLoading = false);
        }
      } else {
        throw Exception("Failed to load videos");
      }
    } catch (error) {
      print("Error fetching videos: $error");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : videos.isEmpty
          ? const Center(child: Text("No videos available"))
          : PageView.builder(
        scrollDirection: Axis.vertical,
        itemCount: videos.length,
        itemBuilder: (context, index) {
          return VideoPlayerScreen(video: videos[index]);
        },
      ),
    );
  }
}

class VideoPlayerScreen extends StatefulWidget {
  final VideoModel video;
  const VideoPlayerScreen({super.key, required this.video});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _controller;
  bool isLiked = false;
  bool isDisliked = false;
  int likes = 0;
  int dislikes = 0;
  String? userId;

  final String apiUrl = GlobalData.likeDislike;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.network(widget.video.videoUrl)
      ..initialize().then((_) {
        setState(() {});
        _controller.play();
      });
    _controller.setLooping(true);

    fetchUserId();
  }

  Future<void> fetchUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      userId = prefs.getString('user_id');
    });
    if (userId != null) {
      fetchLikesDislikes();
    }
  }

  Future<void> fetchLikesDislikes() async {
    if (userId == null) return;

    try {
      final response = await http.post(Uri.parse(apiUrl), body: {
        "video_id": widget.video.videoId.toString(),
        "user_id": userId,
        "like_status": "fetch"
      });

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          likes = data['likes'] ?? 0;
          dislikes = data['dislikes'] ?? 0;
          isLiked = data['user_choice'] == "like";
          isDisliked = data['user_choice'] == "dislike";
        });
      }
    } catch (e) {
      print("Error fetching likes/dislikes: $e");
    }
  }

  Future<void> updateLikeDislike(String status) async {
    if (userId == null) {
      Get.snackbar("Error", "User ID not found");
      return;
    }

    try {
      final response = await http.post(Uri.parse(apiUrl), body: {
        "video_id": widget.video.videoId.toString(),
        "user_id": userId,
        "like_status": status
      });

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          likes = data['likes'] ?? likes;
          dislikes = data['dislikes'] ?? dislikes;

          if (status == "like") {
            isLiked = true;
            isDisliked = false;
          } else if (status == "dislike") {
            isDisliked = true;
            isLiked = false;
          } else if (status == "remove_like") {
            isLiked = false;
          } else if (status == "remove_dislike") {
            isDisliked = false;
          }
        });
      }
    } catch (e) {
      print("Error updating like/dislike: $e");
    }
  }

  Future<void> requestStoragePermission() async {
    var status = await Permission.storage.request();
    if (status.isDenied) {
      print("Permission denied!");
    }
  }

  Future<void> downloadVideo(BuildContext context, String videoUrl, String fileName) async {
    // Request storage permission
    await requestStoragePermission();

    try {
      var dir = await getExternalStorageDirectory();
      String savePath = "${dir!.path}/$fileName.mp4";

      Dio dio = Dio();

      double progress = 0.0; // Track progress

      // Show progress dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text("Downloading..."),
            content: StatefulBuilder(
              builder: (context, setState) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LinearProgressIndicator(value: progress),
                    const SizedBox(height: 10),
                    Text("${(progress * 100).toStringAsFixed(0)}%"),
                  ],
                );
              },
            ),
          );
        },
      );

      await dio.download(
        videoUrl,
        savePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            progress = received / total;
            print("Downloading: ${(progress * 100).toStringAsFixed(0)}%");

            // Update UI
            if (context.mounted) {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Downloading..."),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LinearProgressIndicator(value: progress),
                      const SizedBox(height: 10),
                      Text("${(progress * 100).toStringAsFixed(0)}%"),
                    ],
                  ),
                ),
              );
            }
          }
        },
      );

      // Close progress dialog
      if (context.mounted) {
        Navigator.pop(context);
      }

      print("Download complete: $savePath");

      // Open the file
      OpenFile.open(savePath);
    } catch (e) {
      print("Download error: $e");
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: _controller.value.isInitialized
              ? VideoPlayer(_controller)
              : const Center(child: CircularProgressIndicator()),
        ),

        Positioned(
          top: 50,
          left: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.video.artistName,
                  style: const TextStyle(fontSize: 20, color: Colors.white)),
              Text(widget.video.description,
                  style: const TextStyle(fontSize: 16, color: Colors.white)),
            ],
          ),
        ),

        Positioned(
          bottom: 20,
          right: 20,
          child: Column(
            children: [
              IconButton(
                onPressed: () {
                  downloadVideo(context, widget.video.videoUrl, "video_${widget.video.videoId}");
                },
                icon: const Icon(Icons.download, size: 30, color: Colors.white),
              ),
              Text("Download",
                  style: TextStyle(color: Colors.white, fontSize: 12)),

              IconButton(
                onPressed: () {
                  updateLikeDislike(isLiked ? "remove_like" : "like");
                },
                icon: Icon(Icons.favorite,
                    size: 30, color: isLiked ? Colors.red : Colors.white),
              ),
              Text("$likes Likes",
                  style: TextStyle(color: Colors.white, fontSize: 12)),

              IconButton(
                onPressed: () {
                  updateLikeDislike(isDisliked ? "remove_dislike" : "dislike");
                },
                icon: Icon(Icons.heart_broken,
                    size: 30, color: isDisliked ? Colors.red : Colors.white),
              ),
              Text("$dislikes Dislikes",
                  style: TextStyle(color: Colors.white, fontSize: 12)),

              IconButton(
                onPressed: () => print("Share"),
                icon: const Icon(Icons.ios_share, size: 30, color: Colors.red),
              ),
              Text("Share",
                  style: TextStyle(color: Colors.white, fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }
}
