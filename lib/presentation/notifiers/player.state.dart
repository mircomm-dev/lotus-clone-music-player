import 'package:lotus/domain/models/song.output-model.dart';

enum PlayerStatus { INITIAL, LOADING, PLAYING, PAUSED, COMPLETED }

class MusicPlayerState {
  /* can also be considered the current playlist player, since it will contain all the songs of the current listening playlist + the current song */

  final SongOutputModelList songList;
  final SongOutputModel? currentSong;
  final PlayerStatus status;
  final Duration progress;

  const MusicPlayerState({
    this.songList = const SongOutputModelList(items: []),
    this.currentSong,
    this.status = PlayerStatus.INITIAL,
    this.progress = Duration.zero
  });

  MusicPlayerState copyWith({
    SongOutputModelList? songList,
    SongOutputModel? currentSong,
    PlayerStatus? status,
    Duration? progress
  }) {
    return MusicPlayerState(
      songList: songList ?? this.songList,
      currentSong: currentSong ?? this.currentSong,
      status: status ?? this.status,
      progress: progress ?? this.progress
    );
  }


}