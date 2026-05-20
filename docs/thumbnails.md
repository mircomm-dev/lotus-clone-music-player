# Song Thumbnails — Download & Storage

## How YouTube Thumbnails Work

YouTube exposes thumbnails as plain JPEG files at predictable public URLs — no API key or `youtube_explode_dart` needed:

```
https://img.youtube.com/vi/<videoId>/mqdefault.jpg   → 320×180  (safe, always exists)
https://img.youtube.com/vi/<videoId>/hqdefault.jpg   → 480×360  (usually exists)
https://img.youtube.com/vi/<videoId>/maxresdefault.jpg → 1280×720 (only on some videos)
```

`mqdefault` is the safest pick — always present, reasonable quality for a music app list tile.

The `videoId` is already available on the `YoutubeVideoItem` entity (the `id.videoId` field) that comes back from search, so you can construct this URL before any download happens.

---

## Storage Strategy

Don't store the remote URL alone — the app is meant to work offline. Download the JPEG alongside the MP3 and store the local path in Isar.

```
lotus/
├── audio/          ← MP3 files
└── thumbnails/     ← JPEG thumbnails, named by videoId
```

Naming by `videoId` (e.g., `dQw4w9WgXcQ.jpg`) is collision-free and makes it trivial to check whether a thumbnail is already cached without querying Isar.

---

## Downloading the Thumbnail

Add a dedicated method to `YoutubeRepository`. Use the `http` package (already a transitive dependency via `youtube_explode_dart`) to fetch the bytes:

```dart
Future<String> downloadThumbnail(String videoId) async {
  final thumbnailDir = await _getThumbnailDirectory();
  final file = File('${thumbnailDir.path}/$videoId.jpg');

  // Skip re-download if already cached
  if (await file.exists()) return file.path;

  final url = 'https://img.youtube.com/vi/$videoId/mqdefault.jpg';
  final response = await http.get(Uri.parse(url));

  if (response.statusCode != 200) {
    throw Exception('Failed to fetch thumbnail for $videoId');
  }

  await file.writeAsBytes(response.bodyBytes);
  return file.path;
}

Future<Directory> _getThumbnailDirectory() async {
  final base = Platform.isAndroid
      ? await getExternalStorageDirectory() ?? await getApplicationDocumentsDirectory()
      : await getApplicationDocumentsDirectory();
  return Directory('${base.path}/lotus/thumbnails')..createSync(recursive: true);
}
```

Add `downloadThumbnail(String videoId)` to `IYoutubeRepository` so the domain layer can call it without knowing about `http` or file paths.

---

## When to Download

Download the thumbnail **as part of the song download flow**, not lazily. Both files should arrive together so the `Song` entity is always consistent: either it has both `localPath` and `thumbnailPath`, or neither.

Inside `DownloadSongUseCase` (or directly in `DownloadNotifier`):

```dart
Future<void> executeDownload(Song song) async {
  // ... set state to DownloadLoading

  final videoId = extractVideoId(song.youtubeUrl); // parse from URL

  final results = await Future.wait([
    repo.downloadMp3AudioFromUrl(song.youtubeUrl, onProgress),
    repo.downloadThumbnail(videoId),
  ]);

  final updatedSong = song.copyWith(
    localPath: results[0],      // MP3 path
    thumbnailPath: results[1],  // JPEG path
  );

  await isar.writeTxn(() => isar.songs.put(updatedSong));
  // ... set state to DownloadSuccess
}
```

`Future.wait` runs both downloads concurrently. The thumbnail is small (< 20 KB) so it finishes well before the MP3.

---

## Isar Schema Update

Add `thumbnailPath` as a nullable field alongside `localPath`:

```dart
@collection
class Song {
  Id id = Isar.autoIncrement;
  late String title;
  late String artist;
  late String youtubeUrl;
  String? localPath;       // absolute path to .mp3
  String? thumbnailPath;   // absolute path to .jpg
  String? imageUrl;        // remote thumbnail URL (kept as fallback)
  int? durationSeconds;

  bool get isDownloaded => localPath != null;
}
```

`imageUrl` (the remote URL) is worth keeping as a fallback — it lets you show the thumbnail in search results before any download has started, using `Image.network`.

---

## Displaying the Thumbnail in the UI

Three-tier fallback in `SongTile`:

```dart
Widget _thumbnail(Song song) {
  if (song.thumbnailPath != null) {
    // Offline: local file
    return Image.file(
      File(song.thumbnailPath!),
      width: 48, height: 48,
      fit: BoxFit.cover,
    );
  }
  if (song.imageUrl != null) {
    // Online: network image (search results before download)
    return Image.network(
      song.imageUrl!,
      width: 48, height: 48,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const Icon(Icons.music_note),
    );
  }
  return const Icon(Icons.music_note, size: 48);
}
```

For the network case, consider adding `cached_network_image` to avoid re-fetching the same thumbnail on every scroll. It caches to a temp directory automatically and requires zero extra code beyond swapping `Image.network` for `CachedNetworkImage`.

---

## Cleanup

When a song is deleted from the library, delete both files together:

```dart
Future<void> deleteSong(Song song) async {
  if (song.localPath != null) await File(song.localPath!).delete();
  if (song.thumbnailPath != null) await File(song.thumbnailPath!).delete();
  await isar.writeTxn(() => isar.songs.delete(song.id));
}
```

Never leave orphaned files — they accumulate silently and the user has no way to clear them.
