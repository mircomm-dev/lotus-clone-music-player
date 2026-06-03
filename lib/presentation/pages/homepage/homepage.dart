import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotus/domain/entities/playlist.db-output.dart';
import 'package:lotus/presentation/notifiers/theme.notifier.dart';
import 'package:lotus/presentation/pages/homepage/widgets/playlist-tile.widget.dart';

class HomePage extends ConsumerWidget {
  /*
  * TODO: Implement the complete state with riverpod
  * Things to implement:
  *   - Show last 4 playlists played --> save in db?
  *   - Show last 5-10 songs recently downloaded or played --> save in db
  *   - Remove settings button from bottomBar and add it to the homepage as as settings icon at the top right corner of the screen
  * */

  const HomePage({ super.key,  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // final themeMode = ref.watch(themeProvider);

    // return Scaffold(
    //   body: Center(
    //     child: Center(
    //       child: Column(
    //         mainAxisAlignment: MainAxisAlignment.center,
    //         children: [
    //           ElevatedButton.icon(
    //             onPressed: () => ref.read(themeProvider.notifier).toggleTheme(),
    //             icon: Icon(themeMode == ThemeMode.light ? Icons.dark_mode : Icons.light_mode),
    //             label: const Text("Toggle Theme"),
    //           ),
    //         ],
    //       ),
    //     )
    //   )
    // );

    return Scaffold(
      body: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          crossAxisCount: 2,
          childAspectRatio: 3.5,
        ),
        itemBuilder: (context, index) => PlaylistTile(
          playlist: PlaylistDbOutput(index.toString(), "Vibe coding - $index", "Description of the playlist"),
          onTap: () => _onPlaylistTap(index),
        ),
        itemCount: 4,
        shrinkWrap: true,
      )
    );
  }

  void _onPlaylistTap(int playlistIndex) {
    debugPrint("Playlist index: $playlistIndex");
  }
}