import 'package:flutter_riverpod/legacy.dart';
import 'package:lotus/core/state/HttpResourceState.dart';
import 'package:lotus/domain/usecases/SearchSongUseCase.dart';
import 'package:lotus/presentation/pages/search-page/notifiers/search-page.state.dart';

class SearchPageNotifier extends StateNotifier<SearchPageState> {

  final SearchSongUseCase _searchSongUseCase;

  SearchPageNotifier(this._searchSongUseCase) : super(SearchPageState.initial());

  void clearSearch() {
    // TODO: it's not correct to initialize again the state of the screen after clearing the search bar
    // it should just empty the songList
    state.songs.clear(); // = SearchPageState.initial();
    state = state.copyWith(status: HttpResourceStatus.IDLE);
  }

 void searchSongsByKeyword(String keyword) async {
    final response = _searchSongUseCase.searchSongByKeyword(keyword);
    response.then((songList) => state = state.copyWith(status: HttpResourceStatus.COMPLETED, songs: songList));
  }

}