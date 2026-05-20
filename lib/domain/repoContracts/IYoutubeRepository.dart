abstract class IYoutubeRepository {
  /// Downloads audio stream from a YouTube URL and returns the local file path.
  /// Accepts a callback function to stream download progression percentage back up.
  Future<String> downloadMp3AudioFromUrl(String ytUrl, void Function(double progress) onProgressUpdate);

  Future<List<String>> searchVideosByKeyword(String keyword);

}