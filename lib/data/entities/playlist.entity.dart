class PlaylistEntity {
  final String id;
  final String name;
  final String coverUrl;

  const PlaylistEntity({
    required this.id, required this.name, required this.coverUrl
  });

  factory PlaylistEntity.fromJson(Map<String, dynamic> json) {
    return PlaylistEntity(
      id: json['song_id'],
      name: json['playlist_name'],
      coverUrl: json['cover_url'],
    );
  }
}

class PlaylistTableColumns {
  static String playlistId = "playlist_id";
  static String name = "name";
  static String coverUrl = "cover_url";
}