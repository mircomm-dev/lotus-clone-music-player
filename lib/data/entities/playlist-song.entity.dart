class PlaylistSongEntity {
  final int playlistId;
  final int songId;
  // final int positionOrder; // to decide the playlist song order -- order by this column when fetching the songs by playlistId

  const PlaylistSongEntity({
    required this.playlistId,
    required this.songId,
  });
}

class PLaylistSongTableColumns {
  static String playlistId = "playlist_id";
  static String songId = "song_id";
  // static String positionOrder = "position_order";
}