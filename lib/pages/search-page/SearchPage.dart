import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotus/notifiers/SearchSongNotifier.dart';

class SearchPage extends ConsumerWidget {

  const SearchPage({ super.key });

  @override
  Widget build(BuildContext ctx, WidgetRef ref) {

    final searchState = ref.watch(youtubeSearchProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          onSubmitted: (value) {
            // Access the notifier to call the method
            ref.read(youtubeSearchProvider.notifier).performSearch(value);
          },
          decoration: const InputDecoration(
            hintText: 'Search YouTube...',
            prefixIcon: Icon(Icons.search),
          ),
        ),
      ),
      body: searchState.when(
        // Handles the Data state
        data: (results) {
          if (results.isEmpty) {
            return const Center(child: Text("Start searching for music!"));
          }
          return ListView.builder(
            itemCount: results.length,
            itemBuilder: (context, index) {
              final item = results[index];
              return ListTile(
                title: Text(item['snippet']['title']),
                leading: const Icon(Icons.play_circle_fill),
              );
            },
          );
        },
        // Handles the Loading state
        loading: () => const Center(child: CircularProgressIndicator()),
        // Handles the Error state
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );

  }

}