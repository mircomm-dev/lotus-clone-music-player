import 'package:lotus/domain/models/playlist.output-model.dart';
import 'package:lotus/domain/models/song.output-model.dart';

abstract class IDatabaseRepository {

  Future<PlaylistOutputModels> getRecentPlaylists();

  Future<SongOutputModelList> getRecentSongs();

}