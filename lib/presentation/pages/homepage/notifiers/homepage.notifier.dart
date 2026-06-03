import 'package:flutter_riverpod/legacy.dart';
import 'package:lotus/domain/usecases/playlist.usecase.dart';
import 'package:lotus/domain/usecases/songs.usecase.dart';
import 'package:lotus/presentation/pages/homepage/notifiers/homepage.state.dart';

class HomePageNotifier extends StateNotifier<HomePageState> {

  final SongsUseCase _songsUseCase;
  final PlaylistUseCase _playlistUseCase;

  HomePageNotifier(this._songsUseCase, this._playlistUseCase) : super(HomePageState.initial());

  void getLastPlayedSongs() async {
    final response = _playlistUseCase.getRecentPlaylists();
    response
        .then((playlists) => state = state.copyWith(latestPlaylists: playlists));
  }

  void getLastPlayedPlaylists() async {
    final response = _songsUseCase.getRecentSongs();
    response
        .then((songList) => state = state.copyWith(latestSongs: songList));
  }



}