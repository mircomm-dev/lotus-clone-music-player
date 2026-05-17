import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';

class MyMusicPlayer extends StatefulWidget {
  const MyMusicPlayer({super.key});

  @override
  State<MyMusicPlayer> createState() => _MyMusicPlayerState();
}

class _MyMusicPlayerState extends State<MyMusicPlayer> {
  final OnAudioQuery _audioQuery = OnAudioQuery();
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Track the currently playing song for the UI
  SongModel? _currentSong;

  @override
  void initState() {
    super.initState();
    requestStoragePermission();
  }

  void requestStoragePermission() async {
    // on_audio_query has built-in permission handling
    bool status = await _audioQuery.permissionsStatus();
    if (!status) {
      await _audioQuery.permissionsRequest();
      setState(() {});
    }
  }

  // Function to play a song
  void _playSong(SongModel song) async {
    try {
      _currentSong = song;
      // We use the data (path) of the song to play it
      await _audioPlayer.setFilePath(song.data);
      _audioPlayer.play();
      setState(() {}); // Refresh to show current song in the bar
    } catch (e) {
      debugPrint("Error playing song: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Downloads"), elevation: 2),
      body: FutureBuilder<List<SongModel>>(
        future: _audioQuery.querySongs(
          sortType: null,
          orderType: OrderType.ASC_OR_SMALLER,
          uriType: UriType.EXTERNAL,
          ignoreCase: true,
        ),
        builder: (context, item) {
          if (item.data == null) return const Center(child: CircularProgressIndicator());
          if (item.data!.isEmpty) return const Center(child: Text("No songs found"));

          return ListView.builder(
            itemCount: item.data!.length,
            itemBuilder: (context, index) {
              SongModel song = item.data![index];
              return ListTile(
                title: Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(song.artist ?? "Unknown Artist"),
                leading: QueryArtworkWidget(id: song.id, type: ArtworkType.AUDIO),
                onTap: () => _playSong(song),
              );
            },
          );
        },
      ),
      // Persistent Player Bar at the bottom
      bottomNavigationBar: _currentSong == null ? null : _buildPlayerBar(),
    );
  }

  Widget _buildPlayerBar() {
    return Container(
      color: Colors.blueGrey.shade900,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_currentSong!.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                Text(_currentSong!.artist ?? "", style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          StreamBuilder<PlayerState>(
            stream: _audioPlayer.playerStateStream,
            builder: (context, snapshot) {
              final playing = snapshot.data?.playing ?? false;
              return IconButton(
                icon: Icon(playing ? Icons.pause_circle : Icons.play_circle, color: Colors.white, size: 40),
                onPressed: () => playing ? _audioPlayer.pause() : _audioPlayer.play(),
              );
            },
          ),
        ],
      ),
    );
  }
}