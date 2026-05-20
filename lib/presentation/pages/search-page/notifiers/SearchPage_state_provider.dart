import 'package:flutter_riverpod/legacy.dart';
import 'package:lotus/domain/usecases/SearchSongUseCase.dart';
import 'package:lotus/presentation/pages/search-page/notifiers/SearchPageNotifier.dart';
import 'package:lotus/presentation/pages/search-page/notifiers/SearchPageState.dart';

final searchPageNotifierProvider = StateNotifierProvider<SearchPageNotifier, SearchPageState>((ref) {
  return SearchPageNotifier(SearchSongUseCase());
});