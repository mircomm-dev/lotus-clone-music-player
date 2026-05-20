import 'dart:async';

import 'package:lotus/domain/entities/Song.dart';

class SearchSongUseCase {
  SearchSongUseCase();

  Future<List<Song>> searchSongByKeyword(String keyword) {
    if (keyword.isEmpty) {
      return Future.error(ArgumentError("No keyword passed"));
    }

    final response = <Song>[
      Song("If I Had a Gun", "Noel Gallagher", "fake-url-if-i-had-a-gun", null, "3:45"),
      Song("What do you know", "Two doors cinema club", "fake-url-what-do-you-know", null, "4.13"),
      Song("Numb", "Linkin Park", "fake-url-numb", null, "10.54")
    ];

    // Future.delayed(const Duration(seconds: 2), () => 'Large Latte');
    return Future.value(response);
  }
}