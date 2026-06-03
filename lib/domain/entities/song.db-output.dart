import 'package:lotus/domain/models/song.output-model.dart';

class SongDbOutput {

  final int id;
  final String title;
  final String url;
  final String? artist;
  final String? imageUrl;
  final String? length;

  const SongDbOutput({
    required this.id,
    required this.title,
    required this.url,
    this.artist,
    this.imageUrl,
    this.length
  });

  factory SongDbOutput.fromJson(Map<String, dynamic> json) {
    return SongDbOutput(
      id: json["song_id"] as int,
      title: json["song_title"] as String,
      url: json["song_url"] as String,
      artist: json["song_artist"] as String,
      imageUrl: json["song_image_url"] as String,
      length: json["song_length"] as String,
    );
  }

  static SongOutputModelList toSongOutputModelList(List<SongDbOutput> dbOutputList) {
    return SongOutputModelList(
      items: dbOutputList.map((item) => _toSongOutputModel(item)).toList()
    );
  }

  static SongOutputModel _toSongOutputModel(SongDbOutput dbOutput) {
    return SongOutputModel(
      id: dbOutput.id,
      title: dbOutput.title,
      url: dbOutput.url,
      artist: dbOutput.artist,
      imageUrl: dbOutput.imageUrl,
      length: dbOutput.length
    );
  }
}