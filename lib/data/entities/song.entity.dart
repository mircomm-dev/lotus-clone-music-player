class SongEntity {
  final int id;
  final String title;
  final String artist;
  final String audioUrl;
  final String coverUrl;
  final Duration duration;

  const SongEntity({
    required this.id,
    required this.title,
    required this.artist,
    required this.audioUrl,
    required this.coverUrl,
    required this.duration
  });

  factory SongEntity.fromJson(Map<String, dynamic> json) {
    return SongEntity(
        id: json['song_id'],
        title: json['title'],
        artist: json['artist'],
        audioUrl: json['audio_url'],
        coverUrl: json['cover_url'],
        duration: Duration(milliseconds: json['duration'])
    );
  }
}

class SongTableColumns {
  static String song_id = "song_id";
  static String title = "title";
  static String artist = "artist";
  static String audio_url = "audio_url";
  static String cover_url = "cover_url";
  static String duration = "duration";
}