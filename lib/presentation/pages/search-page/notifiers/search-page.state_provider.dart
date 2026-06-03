import 'package:flutter_riverpod/legacy.dart';
import 'package:lotus/domain/usecases/youtube.usecase.dart';
import 'package:lotus/presentation/pages/search-page/notifiers/search-page.notifier.dart';
import 'package:lotus/presentation/pages/search-page/notifiers/search-page.state.dart';

final searchPageNotifierProvider = StateNotifierProvider<SearchPageNotifier, SearchPageState>((ref) {
  return SearchPageNotifier(YoutubeUseCase());
});