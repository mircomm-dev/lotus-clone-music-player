import 'package:flutter/material.dart';
import 'package:lotus/domain/entities/playlist.db-output.dart';
import 'package:lotus/presentation/theme/lotus-colors.dart';

class PlaylistTile extends StatelessWidget {

  final PlaylistDbOutput playlist;
  final VoidCallback? onTap;

  const PlaylistTile({
    super.key,
    required this.playlist,
    this.onTap
  });

  @override
  Widget build(BuildContext context) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: LotusColors.secondaryDark,
          borderRadius: BorderRadius.circular(8)
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                      width: 48,
                      height: 48,
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: const Icon(Icons.book)
                  )
              ),

              const SizedBox(width: 16, height: 48),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(playlist.title, maxLines: 1, overflow: TextOverflow.ellipsis)
                  ],
                ),
              ),
            ],
          )
        )
      );
  }
}