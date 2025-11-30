import 'package:zilly_funny_clone/global_data/global_data.dart';

class VideoModel {
  final String userId;
  final String videoId;
  final String artistName;
  final String description;
  final String videoUrl;
  final String thumbnailUrl;

  VideoModel({
    required this.userId,
    required this.videoId,
    required this.artistName,
    required this.description,
    required this.videoUrl,
    required this.thumbnailUrl,
  });

  factory VideoModel.fromJson(Map<String, dynamic> json) {
    return VideoModel(
      userId: json['user_id_clm'] ?? '',
      videoId: json['video_id_clm'] ?? '',
      artistName: json['artist_name_clm'] ?? '',
      description: json['description_clm'] ?? '',
      videoUrl: "${json['video_url_clm']}", // Ensure full path
      thumbnailUrl: "${json['thumbnail_url_clm']}", // Ensure full path
    );
  }
}
