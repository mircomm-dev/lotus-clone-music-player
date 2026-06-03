
import 'package:lotus/domain/models/playlist.output-model.dart';
import 'package:lotus/domain/repoContracts/database.repo-interface.dart';

class PlaylistUseCase {
  final IDatabaseRepository _databaseRepository;

  PlaylistUseCase(this._databaseRepository);

  Future<List<PlaylistOutputModel>> getRecentPlaylists() async {
    final recentPlaylists = await _databaseRepository.getRecentPlaylists();
    return recentPlaylists.items;
  }
}