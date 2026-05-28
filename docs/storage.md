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

Use **SQLite via `sqflite`**. Isar was the original choice but is no longer actively maintained — the last release is years old and the repo has been archived. SQLite is the safer long-term bet: it is the standard embedded database on both Android and iOS, `sqflite` is a well-maintained Flutter plugin, and the song ↔ playlist relationship is straightforward with a junction table.

| | sqflite (SQLite) | Isar | Drift (SQLite) |
|---|---|---|---|
| Maintenance | Active | Archived / unmaintained | Active |
| Setup | Simple | Simple | Heavy (codegen + migrations) |
| Relations (songs ↔ playlists) | Junction table + JOIN | `IsarLinks` — built in | SQL joins (type-safe) |
| Reactive queries (Riverpod) | Manual `StreamController` | `watchObject` / `watchLazy` | Stream queries |
| Query API | Raw SQL strings | Type-safe, fluent | Type-safe, fluent |
| Performance | Good (native SQLite) | Fastest (native C) | Good (native SQLite) |
| iOS + Android | Yes | Yes | Yes |

### Implementation steps

1. **Add dependency**

   ```yaml
   # pubspec.yaml
   dependencies:
     sqflite: ^2.3.3
     path: ^1.9.0        # already likely present via path_provider
   ```

   Run `flutter pub get`.

2. **Create `DatabaseHelper` singleton**

   ```dart
   // lib/data/database/database_helper.dart
   import 'package:sqflite/sqflite.dart';
   import 'package:path/path.dart';

   class DatabaseHelper {
     static final DatabaseHelper instance = DatabaseHelper._();
     static Database? _db;

     DatabaseHelper._();

     Future<Database> get database async {
       _db ??= await _open();
       return _db!;
     }

     Future<Database> _open() async {
       final dir = await getDatabasesPath();
       final path = join(dir, 'lotus.db');
       return openDatabase(path, version: 1, onCreate: _onCreate);
     }

     Future<void> _onCreate(Database db, int version) async {
       await db.execute('''
         CREATE TABLE songs (
           id            INTEGER PRIMARY KEY AUTOINCREMENT,
           title         TEXT NOT NULL,
           artist        TEXT NOT NULL,
           youtube_url   TEXT NOT NULL,
           local_path    TEXT,
           image_url     TEXT,
           duration_secs INTEGER,
           cached_lyrics TEXT
         )
       ''');

       await db.execute('''
         CREATE TABLE playlists (
           id   INTEGER PRIMARY KEY AUTOINCREMENT,
           name TEXT NOT NULL
         )
       ''');

       // Junction table — many-to-many songs ↔ playlists
       await db.execute('''
         CREATE TABLE playlist_songs (
           playlist_id INTEGER NOT NULL REFERENCES playlists(id) ON DELETE CASCADE,
           song_id     INTEGER NOT NULL REFERENCES songs(id) ON DELETE CASCADE,
           PRIMARY KEY (playlist_id, song_id)
         )
       ''');
     }
   }
   ```

3. **Create `SongDao`**

   ```dart
   // lib/data/database/song_dao.dart
   class SongDao {
     final DatabaseHelper _helper;
     SongDao(this._helper);

     Future<int> insert(Song song) async {
       final db = await _helper.database;
       return db.insert('songs', _toMap(song));
     }

     Future<void> updateLocalPath(int id, String localPath) async {
       final db = await _helper.database;
       await db.update(
         'songs',
         {'local_path': localPath},
         where: 'id = ?',
         whereArgs: [id],
       );
     }

     Future<List<Song>> getDownloaded() async {
       final db = await _helper.database;
       final rows = await db.query(
         'songs',
         where: 'local_path IS NOT NULL',
       );
       return rows.map(_fromMap).toList();
     }

     Future<List<Song>> search(String keyword) async {
       final db = await _helper.database;
       final rows = await db.query(
         'songs',
         where: 'title LIKE ?',
         whereArgs: ['%$keyword%'],
       );
       return rows.map(_fromMap).toList();
     }

     Map<String, dynamic> _toMap(Song s) => {
       'title': s.title,
       'artist': s.artist,
       'youtube_url': s.url,
       'local_path': s.localPath,
       'image_url': s.imageUrl,
       'duration_secs': s.length?.inSeconds,
     };

     Song _fromMap(Map<String, dynamic> m) => Song(
       id: m['id'] as int,
       title: m['title'] as String,
       artist: m['artist'] as String,
       url: m['youtube_url'] as String,
       localPath: m['local_path'] as String?,
       imageUrl: m['image_url'] as String?,
       length: m['duration_secs'] != null
           ? Duration(seconds: m['duration_secs'] as int)
           : null,
       cachedLyrics: m['cached_lyrics'] as String?,
     );
   }
   ```

4. **Wire into the provider tree**

   ```dart
   final databaseHelperProvider = Provider((_) => DatabaseHelper.instance);

   final songDaoProvider = Provider(
     (ref) => SongDao(ref.read(databaseHelperProvider)),
   );
   ```

   `DownloadNotifier` injects `SongDao` and calls `insert` / `updateLocalPath` after a successful download.

5. **Reactive updates with Riverpod**

   `sqflite` has no built-in watch streams. Drive re-reads from `DownloadNotifier` state changes:

   ```dart
   final downloadedSongsProvider = FutureProvider<List<Song>>((ref) {
     ref.watch(downloadStateProvider); // invalidates when a download completes
     final dao = ref.read(songDaoProvider);
     return dao.getDownloaded();
   });
   ```

### Common queries

```sql
-- All downloaded songs
SELECT * FROM songs WHERE local_path IS NOT NULL;

-- Search by title (case-insensitive via LIKE)
SELECT * FROM songs WHERE title LIKE '%keyword%';

-- Songs in a playlist
SELECT s.* FROM songs s
JOIN playlist_songs ps ON ps.song_id = s.id
WHERE ps.playlist_id = ?;
```
