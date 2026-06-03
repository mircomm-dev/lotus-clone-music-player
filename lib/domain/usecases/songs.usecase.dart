import 'package:lotus/domain/models/song.output-model.dart';
import 'package:lotus/domain/repoContracts/database.repo-interface.dart';

class SongsUseCase {
  final  IDatabaseRepository _databaseRepository;

  SongsUseCase(this._databaseRepository);

  Future<List<SongOutputModel>> getRecentSongs() async {
    final recentSongs = await _databaseRepository.getRecentSongs();
    return recentSongs.items;
  }

  // play song call
  Future<void> playSong(String songUrl) async {

  }
}