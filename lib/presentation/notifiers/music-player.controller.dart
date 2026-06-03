// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:just_audio/just_audio.dart';
// import 'package:lotus/data/repos/songs.repository.dart';
// import 'package:lotus/presentation/notifiers/player.state.dart';
//
// class PlayerController extends Notifier<MusicPlayerState> {
//   late final AudioPlayer _audioPlayer;
//   late final SongsRepository _songsRepository;
//
//   @override
//   MusicPlayerState build() {
//     _audioPlayer = AudioPlayer();
//
//     _initAudioListeners();
//     _loadPlaylist();
//
//     ref.onDispose(() => onDispose());
//
//     return const MusicPlayerState();
//   }
//
//   void _initAudioListeners() {
//     _audioPlayer.playerStateStream.listen((audioState) {
//       if (audioState.processingState == ProcessingState.completed) {
//         state = state.copyWith(status: PlayerStatus.COMPLETED);
//       }
//       else if (audioState.playing) {
//         state = state.copyWith(status: PlayerStatus.PLAYING);
//       }
//       else {
//         state = state.copyWith(status: PlayerStatus.PAUSED);
//       }
//     });
//
//     // listen to timeline position changes
//     _audioPlayer.positionStream.listen((position) {
//       state = state.copyWith(progress: position);
//     });
//   }
//
//   Future<void> _loadPlaylist() async {
//     state = state.copyWith(status: PlayerStatus.LOADING);
//
//     try {
//       final list = _songsRepository.getPlaylistSongs();
//     }
//   }
//
//   Future<void> playSong(int index) async {
//     final song = state.playlist[index];
//     state = state.copyWith(currentSong: song, status: PlayerStatus.PLAYING);
//
//     try {
//       await _audioPlayer.setUrl(song.url);
//       _audioPlayer.play();
//     } catch(e) {
//       // TODO: set currentSong to null and show snackbar error + show the song disabled (a bit greyish)
//     }
//   }
//
//   void togglePlayPause() {
//     if (state.status == PlayerStatus.PLAYING) {
//       state = state.copyWith(status: PlayerStatus.PAUSED);
//     }
//     else {
//       state = state.copyWith(status: PlayerStatus.PLAYING);
//     }
//   }
//
//   void seek(Duration position) {
//     _audioPlayer.seek(position);
//   }
//
//   void onDispose() {
//     _audioPlayer.dispose();
//   }
//
// }