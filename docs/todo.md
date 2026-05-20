# TODO

## Do Now

These are the load-bearing features. The app is unusable without them.

1. **Connect to YouTube and download audio**
   The entire point of the app. Uncomment `YoutubeRepository`, wire it into the provider tree, replace the mock in `SearchSongUseCase` with a real repo call, uncomment `DownloadNotifier`. See `architecture.md` for the full sequence.

2. **Implement local DB and persist downloaded song paths**
   Without this, downloaded files are orphaned on disk with no way to find them after a restart. Use Isar as documented in `storage.md`. Store `localPath`, `thumbnailPath`, title, artist, duration.

3. **Download thumbnails alongside audio**
   Keep this bundled with the audio download step — both arrive together so `Song` is never in a half-populated state. Flag-gated by `downloadThumbnails` setting. See `thumbnails.md` and `feature-flags.md`.

4. **Wave progress bar for the player**
   The player screen is dead without a seek control. Implement `WaveProgressPainter` + `WaveProgressBar` as documented in `wave-progress-bar.md`. Connect to `PlayerNotifier` position stream.

---

## Do Later

Polish and personalization. None of these block core playback.

5. **Playlist management — create, reorder, delete**
   Let users group songs into named playlists. The Isar schema already has `IsarLinks<Song>` on `Playlist`. Needs a `PlaylistPage` implementation and a "add to playlist" action in `SongTile`'s overflow menu.

6. **Progress bar style selector**
   Let users pick between wave, squared wave, and a plain flat bar from `SettingsPage`. Each style is its own `CustomPainter`. The selector stores the choice in `AppSettings` alongside the other feature flags. Implement the flat bar first (trivial), then squared wave as a variant of the sine painter.

7. **Custom playlist thumbnail**
   Let users pick an image from their camera roll to use as a playlist cover. Use `image_picker`. Store the local path in the `Playlist` Isar collection. Falls back to a 2×2 mosaic of the first four song thumbnails when no custom image is set.

8. **Custom song thumbnail**
   Let users replace the YouTube-sourced JPEG with any image from their library. Same `image_picker` flow. Overwrite `thumbnailPath` in Isar with the new path, delete the old file. Useful for songs whose auto-fetched thumbnail is a low-quality or irrelevant frame.
