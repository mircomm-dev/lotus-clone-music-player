class PlaylistOutputModels {
  final List<PlaylistOutputModel> items;

  const PlaylistOutputModels({required this.items });
}

class PlaylistOutputModel {
  final int id;
  final String title;
  final String? coverImgUrl;

  PlaylistOutputModel({
    required this.id,
    required this.title,
    this.coverImgUrl
  });
}