class SongOutputModel {
  final int id;
  final String title;
  final String url;
  final String? artist;
  final String? imageUrl;
  final String? length;

  const SongOutputModel({
    required this.id,
    required this.title,
    required this.url,
    this.artist,
    this.imageUrl,
    this.length
  });
}

class SongOutputModelList {
  final List<SongOutputModel> items;

  const SongOutputModelList({
    required this.items
  });
}