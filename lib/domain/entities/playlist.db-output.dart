import 'package:lotus/domain/models/playlist.output-model.dart';

class PlaylistDbOutput {

  final int id;
  final String title;
  final String? coverImgUrl;

  const PlaylistDbOutput({
    required this.id,
    required this.title,
    this.coverImgUrl
  });

  factory PlaylistDbOutput.fromJson(Map<String, dynamic> json) {
    return PlaylistDbOutput(
        id: json["playlist_id"] as int,
        title: json["title"] as String,
        coverImgUrl: json["cover_img_url"] as String?
    );
  }

  static PlaylistOutputModels toPlaylistOutputModelList(List<PlaylistDbOutput> dbOutputList) {
    return PlaylistOutputModels(
      items: dbOutputList.map((item) => _toPlaylistOutputModel(item)).toList()
    );
  }

  static PlaylistOutputModel _toPlaylistOutputModel(PlaylistDbOutput dbOutput) {
    return PlaylistOutputModel(
        id: dbOutput.id,
        title: dbOutput.title,
        coverImgUrl: dbOutput.coverImgUrl
    );
  }
}