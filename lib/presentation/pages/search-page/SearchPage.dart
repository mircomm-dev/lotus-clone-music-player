import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotus/presentation/pages/search-page/widgets/SongTile.widget.dart';
import 'package:lotus/presentation/pages/search-page/notifiers/SearchPageState.dart';
import 'package:lotus/presentation/pages/search-page/notifiers/SearchPage_state_provider.dart';

@immutable
class SearchPage extends ConsumerWidget {

  final SearchController _searchController = SearchController();
  Timer? _searchDebounce;

  SearchPage({ super.key });

  @override
  Widget build(BuildContext ctx, WidgetRef ref) {
    final state = ref.watch(searchPageNotifierProvider);

    return Scaffold(
        appBar: AppBar(
          title: TextField(
            controller: _searchController,
            onChanged: (value) => _onChangedValue(ref, state, value),
            decoration: InputDecoration(
              hintText: 'Search for a song...',
              prefixIcon: Icon(Icons.search),
              suffixIcon: _searchController.text.isEmpty == true ? null : IconButton(icon: Icon(Icons.clear), onPressed: () => _clear(ref))
            ),
          ),
        ),
        body: _buildBody(state)
    );
  }

  Widget _buildBody(SearchPageState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.songs.isEmpty == true && state.isIdle) {
      return const Center(child: Text("Type to search our catalog!"));
    }

    return ListView.builder(
      itemCount: state.songs.length,
      itemBuilder: (context, index) => SongTile(
          song: state.songs[index],
          onTap: () => _onSongTap(index),
      ),
    );
  }

  void _onSongTap(int index) {
    // TODO: to implement download of the song (maybe download while streaming??)
    debugPrint("Song tapped: $index ");
  }

  void _onChangedValue(WidgetRef ref, SearchPageState state, String value) {
    if (_searchDebounce?.isActive == true) {
      _searchDebounce?.cancel();
    }

    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      if (value.isEmpty) {
        _clear(ref);
      }
      else {
        ref.read(searchPageNotifierProvider.notifier).searchSongsByKeyword(value);
      }
    });
  }

  void _clear(WidgetRef ref) {
    _searchController.clear();
    ref.read(searchPageNotifierProvider.notifier).clearSearch();
  }

}