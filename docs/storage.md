# Local Storage — Files & Database

## MP3 File Storage

Use `path_provider` to resolve the save directory at runtime. The target path is `lotus/audio/` inside the platform's appropriate root.

```
iOS     → <app-uuid>/Documents/lotus/audio/
Android → /data/data/<package>/files/lotus/audio/  (internal, fallback)
          /sdcard/Android/data/<package>/files/lotus/audio/  (external, preferred)
```

On Android, internal storage is limited — 5–10 MB per song adds up fast. Prefer external app-specific storage, which requires no permissions on Android 10+ (scoped storage):

```dart
Future<Directory> getAudioDirectory() async {
  if (Platform.isAndroid) {
    final external = await getExternalStorageDirectory();
    if (external != null) {
      return Directory('${external.path}/lotus/audio')..createSync(recursive: true);
    }
  }
  // iOS and Android fallback
  final docs = await getApplicationDocumentsDirectory();
  return Directory('${docs.path}/lotus/audio')..createSync(recursive: true);
}
```

For Android API < 29, add `WRITE_EXTERNAL_STORAGE` to `AndroidManifest.xml`.

If you want downloaded files to appear in the iOS **Files app**, add these keys to `Info.plist`:

```xml
<key>UIFileSharingEnabled</key><true/>
<key>LSSupportsOpeningDocumentsInPlace</key><true/>
```

Otherwise files stay silently sandboxed and invisible to the user outside the app.

---

## Local Database

Use **Isar**. The main reason is the song ↔ playlist relationship — Hive forces you to store ID lists and do manual joins in Dart, while Isar handles it natively with `IsarLinks`. It also exposes reactive watch streams that integrate cleanly with Riverpod.

| | Isar | Hive | Drift (SQLite) |
|---|---|---|---|
| Setup | Simple | Very simple | Heavy (codegen + migrations) |
| Relations (songs ↔ playlists) | `IsarLinks` — built in | Manual (store ID lists) | SQL joins — verbose |
| Reactive queries (Riverpod) | `watchObject` / `watchLazy` | No | Stream queries |
| Query API | Type-safe, fluent | Key-value only | SQL strings |
| Performance | Fastest (native C) | Fast (pure Dart) | Good |
| iOS + Android | Yes | Yes | Yes |

### Schema

```dart
@collection
class Song {
  Id id = Isar.autoIncrement;
  late String title;
  late String artist;
  late String youtubeUrl;
  String? localPath;
  String? imageUrl;
  int? durationSeconds;

  bool get isDownloaded => localPath != null;
}

@collection
class Playlist {
  Id id = Isar.autoIncrement;
  late String name;
  final songs = IsarLinks<Song>(); // many-to-many, handled by Isar
}
```

### Common queries

```dart
// All downloaded songs (for the Downloads playlist)
isar.songs.filter().localPathIsNotNull().findAll();

// Search by title
isar.songs.filter().titleContains(keyword, caseSensitive: false).findAll();

// Watch downloads reactively — UI rebuilds when a download completes
isar.songs.filter().localPathIsNotNull().watchLazy();
```

The `watchLazy()` stream feeds directly into a Riverpod `StreamProvider`, so the playlist page stays in sync with `DownloadNotifier` without any manual refresh logic.
