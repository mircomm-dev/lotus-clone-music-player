# Feature Flags — User Settings

Feature flags are user-controlled toggles that change app behavior. They live in a dedicated Isar collection and are exposed through `SettingsPage`.

---

## Current Flags

| Flag | Default | Description |
|------|---------|-------------|
| `downloadThumbnails` | `true` | Download JPEG thumbnails alongside MP3 files |

---

## Storage

Settings are persisted in Isar as a singleton document (always `id = 1`):

```dart
@collection
class AppSettings {
  Id id = 1; // singleton — only one settings document ever exists

  bool downloadThumbnails = true;
  // future flags go here
}
```

Using a fixed `id = 1` means read/write never requires a query — just `isar.appSettings.get(1)`.

---

## Settings Notifier

```dart
@riverpod
class SettingsNotifier extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() async {
    final isar = ref.read(isarProvider);
    return await isar.appSettings.get(1) ?? AppSettings();
  }

  Future<void> setDownloadThumbnails(bool value) async {
    final isar = ref.read(isarProvider);
    final current = state.valueOrNull ?? AppSettings();
    final updated = current..downloadThumbnails = value;
    await isar.writeTxn(() => isar.appSettings.put(updated));
    state = AsyncData(updated);
  }
}
```

Any widget that reads `settingsNotifierProvider` will rebuild when a flag changes.

---

## Integration With the Download Flow

`DownloadSongUseCase` (or `DownloadNotifier`) reads the flag before deciding whether to fetch the thumbnail:

```dart
Future<void> executeDownload(Song song) async {
  final settings = ref.read(settingsNotifierProvider).valueOrNull ?? AppSettings();
  final videoId = extractVideoId(song.youtubeUrl);

  final audioFuture = repo.downloadMp3AudioFromUrl(song.youtubeUrl, onProgress);
  final thumbFuture = settings.downloadThumbnails
      ? repo.downloadThumbnail(videoId)
      : Future.value(null); // skip entirely

  final results = await Future.wait([audioFuture, thumbFuture]);

  final updatedSong = song.copyWith(
    localPath: results[0],
    thumbnailPath: results[1], // null when flag is off
  );

  await isar.writeTxn(() => isar.songs.put(updatedSong));
}
```

When `thumbnailPath` is null the UI falls back to `imageUrl` (remote) or the music note icon — no special casing needed in `SongTile`.

---

## What Happens to Existing Thumbnails

Turning the flag **off** does not delete already-downloaded thumbnails. They continue to display for songs that have them. Only future downloads skip the thumbnail step.

If the user also wants to free up disk space, `SettingsPage` should offer a separate **"Clear thumbnails"** action that:

1. Queries `isar.songs.filter().thumbnailPathIsNotNull().findAll()`
2. Deletes each `File(song.thumbnailPath!)`
3. Sets `thumbnailPath = null` on each song and writes back to Isar

This is a destructive action — show a confirmation dialog before running it.

---

## Settings Page UI

```
Downloads
─────────────────────────────────────
Download thumbnails        [toggle]
  Saves ~20 KB per song when off

Storage
─────────────────────────────────────
Clear thumbnails           [button →]
  Frees space used by cover art
```

The toggle binds directly to `settingsNotifier.setDownloadThumbnails(value)`. The clear button is only enabled when at least one song has a `thumbnailPath`.

---

## Adding Future Flags

To add a new flag:

1. Add the field to `AppSettings` with a sensible default.
2. Add a setter method to `SettingsNotifier`.
3. Read it in the relevant use case or notifier.
4. Add a row to `SettingsPage`.

No migrations needed — Isar handles new nullable/defaulted fields automatically.
