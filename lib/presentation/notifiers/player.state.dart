import 'dart:math';

import 'package:lotus/domain/entities/Song.dart';

enum PlayerStatus { INITIAL, LOADING, PLAYING, PAUSED, COMPLETED }

class MusicPlayerState {
  /* can also be considered the current playlist player, since it will contain all the songs of the current listening playlist + the current song */

  final List<Song> playlist;
  final Song? currentSong;
  final PlayerStatus status;
  final Duration progress;

  const MusicPlayerState({
    this.playlist = const [],
    this.currentSong,
    this.status = PlayerStatus.INITIAL,
    this.progress = Duration.zero
  });

  MusicPlayerState copyWith({
    List<Song>? playlist,
    Song? currentSong,
    PlayerStatus? status,
    Duration? progress
  }) {
    return MusicPlayerState(
      playlist: playlist ?? this.playlist,
      currentSong: currentSong ?? this.currentSong,
      status: status ?? this.status,
      progress: progress ?? this.progress
    );
  }


}