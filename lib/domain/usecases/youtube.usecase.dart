import 'package:lotus/domain/models/song.output-model.dart';
import 'package:lotus/domain/repoContracts/IYoutubeRepository.dart';

class YoutubeUseCase {
  final IYoutubeRepository youtubeRepository;

  YoutubeUseCase(this.youtubeRepository);

  Future<List<SongOutputModel>> searchSongByKeyword(String keyword) {
    if (keyword.isEmpty) {
      return Future.error(ArgumentError("No keyword passed"));
    }

    final response = <SongOutputModel>[
      SongOutputModel(
          id: 1,
          title: "If I Had a Gun",
          url: "fake-url-if-i-had-a-gun",
          artist: "Noel Gallagher",
          length: "3:15"
      ),
      SongOutputModel(
          id: 2,
          title: "What do you know",
          url: "fake-url-what-do-you-know",
          artist: "Two doors cinema club",
          length: "4:13"
      ),
      SongOutputModel(
          id: 3,
          title: "Numb",
          url: "fake-url-numb",
          length: "10:54"
      ),
    ];

    // Future.delayed(const Duration(seconds: 2), () => 'Large Latte');
    return Future.value(response);
  }
}