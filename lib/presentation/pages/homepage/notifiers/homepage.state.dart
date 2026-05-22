
import 'package:lotus/domain/entities/Playlist.dart';
import 'package:lotus/domain/entities/Song.dart';

class HomePageState {
  final List<Playlist>? latestPlaylists; // TODO: to be retrieved from db
  final List<Song>? latestSongs; // TODO: to be retrieved from db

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
    List<Playlist>? latestPlaylists,
    List<Song>? latestSongs
  }) {
    return HomePageState(
        latestPlaylists: latestPlaylists ?? this.latestPlaylists,
        latestSongs: latestSongs ?? this.latestSongs
    );
  }
}