/* import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotus/domain/repoContracts/IYoutubeRepository.dart';
import 'package:path_provider/path_provider.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

// Dependency injection container hook for repo layer mapping instance
final youtubeRepository = Provider<IYoutubeRepository>((ref) {
  return const YoutubeRepository();
});

class YoutubeRepository implements IYoutubeRepository {

  const YoutubeRepository();

  Future<List<String>> searchVideosByKeyword(String keyword) async {
    return <String>[];
  }

  @override
  Future<String> downloadMp3AudioFromUrl(String url, void Function(double progress) onProgressUpdate) async {
    final yt = YoutubeExplode();

    try {
      // 1. Get Video Metadata metadata
      final video = await yt.videos.get(url);
      final manifest = await yt.videos.streams.getManifest(video.id);

      // 2. Extract the highest quality audio-only stream manifest entry
      final audioStreamInfo = manifest.audioOnly.withHighestBitrate();

      // 3. Setup client targets on local disk storage
      final directory = await getApplicationDocumentsDirectory();
      // Sanitize filename roughly by stripping out invalid filesystem special symbols
      final sanitizedTitle = video.title.replaceAll(RegExp(r'[^\w\s\-]'), '');
      final filePath = '${directory.path}/$sanitizedTitle.mp3';

      final file = File(filePath);
      if (await file.exists()) {
        await file.delete(); // Clear file path space
      }

      // 4. Download chunks sequentially and calculate progress percentage metrics
      final outputStream = file.openWrite();
      final responseStream = yt.videos.streams.get(audioStreamInfo);

      final totalSize = audioStreamInfo.size.totalBytes;
      int downloadedBytes = 0;

      await for (final dataChunk in responseStream) {
        downloadedBytes += dataChunk.length;

        // Push the ongoing progress scale back up to the presentation layer
        final double fractionalPercentage = downloadedBytes / totalSize;
        onProgressUpdate(fractionalPercentage);

        outputStream.add(dataChunk);
      }

      await outputStream.flush();
      await outputStream.close();
      return filePath;
    }
    finally {
      yt.close(); // Clean up connections context resources safely
    }
  }
}

*/