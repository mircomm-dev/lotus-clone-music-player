// class YoutubeService {
//   final String _apiKey = 'YOUR_API_KEY';
//
//   Future<List<dynamic>> searchVideos(String query) async {
//     // Using simple 'http' or 'yt' package logic here
//     final response = await http.get(Uri.parse(
//         'https://www.googleapis.com/youtube/v3/search?part=snippet&q=$query&key=$_apiKey'));
//
//     if (response.statusCode == 200) {
//       return json.decode(response.body)['items'];
//     } else {
//       throw Exception('Failed to load videos');
//     }
//   }
// }


import 'package:lotus/domain_layer/repo_contracts/IYoutubeRepository.dart';

class YoutubeUseCase {
  final IYoutubeRepository youtubeRepository;

  YoutubeUseCase(this.youtubeRepository);

  Future<String> getVideoByKeyword(String query) {
    final response = youtubeRepository.getVideosByKeyword(query);
    return response;
  }
}