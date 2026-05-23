import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

class MusicPlayerScreen extends ConsumerWidget{

  final AudioPlayer _audioPlayer = AudioPlayer();
  String? audioFilePath;

  MusicPlayerScreen({
    super.key, this.audioFilePath
  });

  Future<void> pickAudioFile() async {
    FilePickerResult? result = await FilePicker.pickFiles();

    if (result != null) {
      String filPath = result.files.single.path!;
      audioFilePath = filPath;
      playAudio(filPath);
    } else {
      //User cancelled the picker.
    }
  }

  Future<void> playAudio(String filePath) async {
    await _audioPlayer.setFilePath(filePath);
    debugPrint("song path: $filePath");
    await _audioPlayer.play();
  }

  Future<void> stopAudio() async {
    await _audioPlayer.stop();
  }

  Future<void> dispose() async {
    await _audioPlayer.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: () => pickAudioFile(),
                icon: Icon(Icons.play_arrow),
                label: const Text("Toggle Theme"),
              ),
            ],
          ),
        )
      )
    );
  }
}