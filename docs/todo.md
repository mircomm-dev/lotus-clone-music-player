# TODO

## Do Now

These are the load-bearing features. The app is unusable without them.

1. **Connect to YouTube and download audio**
   The entire point of the app. Uncomment `YoutubeRepository`, wire it into the provider tree, replace the mock in `SearchSongUseCase` with a real repo call, uncomment `DownloadNotifier`. See `architecture.md` for the full sequence.

2. **Implement local DB and persist downloaded song paths**
   Without this, downloaded files are orphaned on disk with no way to find them after a restart. Use SQLite (`sqflite`) as documented in `storage.md`. Store `localPath`, `thumbnailPath`, title, artist, duration.

3. **Download thumbnails alongside audio**
   Keep this bundled with the audio download step — both arrive together so `Song` is never in a half-populated state. Flag-gated by `downloadThumbnails` setting. See `thumbnails.md` and `feature-flags.md`.

4. **Wave progress bar for the player**
   The player screen is dead without a seek control. Implement `WaveProgressPainter` + `WaveProgressBar` as documented in `wave-progress-bar.md`. Connect to `PlayerNotifier` position stream.

---

## Do Later

Polish and personalization. None of these block core playback.

5. **Playlist management — create, reorder, delete**
   Let users group songs into named playlists. The SQLite schema already has a `playlist_songs` junction table. Needs a `PlaylistPage` implementation and a "add to playlist" action in `SongTile`'s overflow menu.

6. **Progress bar style selector**
   Let users pick between wave, squared wave, and a plain flat bar from `SettingsPage`. Each style is its own `CustomPainter`. The selector stores the choice in `AppSettings` alongside the other feature flags. Implement the flat bar first (trivial), then squared wave as a variant of the sine painter.

7. **Custom playlist thumbnail**
   Let users pick an image from their camera roll to use as a playlist cover. Use `image_picker`. Store the local path in the `playlists` table. Falls back to a 2×2 mosaic of the first four song thumbnails when no custom image is set.

8. **Custom song thumbnail**
   Let users replace the YouTube-sourced JPEG with any image from their library. Same `image_picker` flow. Overwrite `image_url` in the `songs` table with the new path, delete the old file. Useful for songs whose auto-fetched thumbnail is a low-quality or irrelevant frame.


## Possible extensions

Playback
- Sleep timer — stop playback after X minutes, useful for falling asleep to music
- Playback speed control — 0.5× to 2×, easy with just_audio
- Crossfade between tracks — smooth transition at the end of each song
- Equalizer — boost/cut frequency bands, just_audio has an equalizer plugin

Discovery
- "Related songs" — when a song ends, auto-search YouTube for similar tracks based on the current song title
- Recently played / most played smart playlists — auto-generated from play history stored in SQLite

Library
- Bulk download — queue multiple songs at once, DownloadNotifier would manage a download queue instead of a single active download
- Storage usage breakdown in Settings — how much space audio vs thumbnails are consuming

Player UI
- Lyrics display — fetch from a free API like LRCLIB (has synced .lrc timestamps), scroll them in sync with playback position
- Lock screen controls + notification player — just_audio + audio_service package handles this natively on both iOS and Android
- Home screen widget — Android only via home_widget package

Polish
- Animated album art — rotate the thumbnail like a vinyl record while playing
- Export/share a playlist — generate a shareable list of YouTube links

  ---
The two I'd flag as highest value given what you already have: lock screen / notification controls (users expect it, audio_service wraps
just_audio cleanly) and lyrics (LRCLIB is free, no API key, and it would make the player screen genuinely interesting to look at). Want me to
write either of those up as a doc?