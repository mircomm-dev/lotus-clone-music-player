
import 'package:lotus/domain/entities/playlist.db-output.dart';
import 'package:lotus/domain/entities/song.db-output.dart';
import 'package:lotus/domain/models/playlist.output-model.dart';
import 'package:lotus/domain/models/song.output-model.dart';

class HomePageState {
  final List<PlaylistOutputModel>? latestPlaylists;
  final List<SongOutputModel>? latestSongs;

  HomePageState({
    this.latestPlaylists, this.latestSongs
  });

  factory HomePageState.initial() {
    return HomePageState(
        latestPlaylists: [],
        latestSongs: []
    );
  }

  HomePageState copyWith({
    List<PlaylistOutputModel>? latestPlaylists,
    List<SongOutputModel>? latestSongs
  }) {
    return HomePageState(
        latestPlaylists: latestPlaylists ?? this.latestPlaylists,
        latestSongs: latestSongs ?? this.latestSongs
    );
  }
}