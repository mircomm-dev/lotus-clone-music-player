import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class YoutubeSearchNotifier extends AsyncNotifier<List<dynamic>> {

  @override
  FutureOr<List<dynamic>> build() {
    // The initial state of our search is an empty list
    return [];
  }

  Future<void> performSearch(String query) async {
    if (query.isEmpty) return;

    // Manually set to loading state
    state = const AsyncLoading();

    // Use a guard to catch errors automatically and wrap them in AsyncError
    state = await AsyncValue.guard(() async {
      // In a real app, fetch this from your Service class
      final results = await _mockApiCall(query);
      return results;
    });
  }

  // Mocking the API call for this example
  Future<List<dynamic>> _mockApiCall(String query) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulating network
    return [
      {'snippet': {'title': 'Result for $query 1'}},
      {'snippet': {'title': 'Result for $query 2'}},
    ];
  }
}

// 2. Define the Provider (The Global Access Point)
final youtubeSearchProvider = AsyncNotifierProvider<YoutubeSearchNotifier, List<dynamic>>(() {
  return YoutubeSearchNotifier();
});