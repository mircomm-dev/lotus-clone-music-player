import 'package:flutter/material.dart';
import 'package:lotus/domain/entities/song.db-output.dart';
import 'package:lotus/domain/models/song.output-model.dart';

class SongTile extends StatelessWidget {

  final SongOutputModel song;
  final VoidCallback? onTap;
  final VoidCallback? onMorePressed;

  const SongTile({
    super.key, required this.song, this.onTap, this.onMorePressed
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(4.0),
              child: const Icon(Icons.music_note)
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis),

                  const SizedBox(height: 4),

                  // Artist and metadata Row
                  Row(
                    children: [
                      Expanded(
                        child: Text(song.artist ?? "Unknown", maxLines: 1, overflow: TextOverflow.ellipsis)
                      )
                    ],
                  )
                ],
              ),
            ),

            // 3 dots icon
            IconButton(
              icon: const Icon(Icons.more_vert, color: Colors.grey),
              onPressed: onMorePressed ?? () { /* Default action if none passed */ },
            ),
          ],
        )
      )
    );
  }
}