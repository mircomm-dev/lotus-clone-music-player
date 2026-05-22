# Lotus Music Player — Architecture & Feature Specification

## Overview

Lotus is a Flutter-based Spotify-style music player that sources audio from YouTube. The user searches for songs, which are resolved to YouTube videos, downloaded as MP3 files to local storage, and played back via an in-app audio player. There is no streaming — every song must be downloaded before it can be played.

---

## High-Level Flow

```
User types a query
      │
      ▼
YouTube Data API v3
      │  returns video metadata (title, channel, thumbnail, videoId)
      ▼
User taps a result
      │
      ▼
Download pipeline
  ├─ youtube_explode_dart resolves audio-only stream URL
  ├─ HTTP stream written to <Documents>/lotus/audio/<sanitized_title>.mp3
  └─ Progress reported 0.0 → 1.0 via DownloadNotifier
      │
      ▼
Song stored in local DB (sqflite / SQLite)
      │
      ▼
Audio player (just_audio) loads local file path
      │
      ▼
Playback controls (play / pause / seek / skip)
```

---

## Architecture

The project follows **Clean Architecture** with three layers. Each layer only depends inward — presentation depends on domain, data depends on domain, nothing depends on presentation.

```
lib/
├── core/              # Shared utilities (HttpResourceState, etc.)
├── domain/            # Pure Dart, no Flutter — business rules
│   ├── entities/      # Song, YoutubeVideo data models
│   ├── repoContracts/ # Abstract interfaces (IYoutubeRepository)
│   └── usecases/      # One class per use case
├── data/              # Implements domain contracts
│   ├── repos/         # YoutubeRepository (youtube_explode_dart, HTTP)
│   └── models/        # JSON deserialization models
├── presentation/      # Flutter widgets and Riverpod notifiers
│   ├── pages/         # Full-screen pages
│   ├── theme/         # LotusTheme, LotusColors, LotusIcons
│   └── widgets/       # Shared reusable widgets
└── notifiers/         # Global state (ThemeNotifier, DownloadNotifier)
```

**State management:** Flutter Riverpod (`StateNotifierProvider`). Every page that needs async state has a paired `Notifier` + `State` + `Provider` triple.

---

## Domain Layer

### Entities

**`Song`** — the canonical in-app representation of an audio track:

| Field | Type | Notes |
|-------|------|-------|
| `title` | `String` | Song/video title |
| `artist` | `String` | Channel name or parsed artist |
| `url` | `String` | YouTube video URL |
| `imageUrl` | `String?` | Thumbnail URL |
| `length` | `Duration?` | Video duration |
| `localPath` | `String?` | Populated after download |
| `isDownloaded` | `bool` | Derived from `localPath != null` |

**`YoutubeVideo`** — raw YouTube API response mapped from JSON. Used only inside the data layer before being converted to `Song`.

### Repository Contract

`IYoutubeRepository` declares:

```dart
Future<List<Song>> searchVideosByKeyword(String keyword);

Future<String> downloadMp3AudioFromUrl(
  String url,
  void Function(double progress) onProgressUpdate,
);
```

The data layer implements this; the domain layer never sees `youtube_explode_dart` directly.

### Use Cases

| Class | Method | Responsibility |
|-------|--------|---------------|
| `SearchSongUseCase` | `searchSongByKeyword(String)` | Validates input, calls repo, returns `List<Song>` |
| `DownloadSongUseCase` | `downloadSong(Song, onProgress)` | Calls repo download, returns updated `Song` with `localPath` |
| `YoutubeUseCase` | _(to be expanded)_ | Orchestrates multi-step YouTube operations |

Each use case takes its repository dependency via constructor injection, making them trivially testable with a mock.

---

## Data Layer

### `YoutubeRepository`

The single data source. Implements `IYoutubeRepository` using `youtube_explode_dart`.

**`searchVideosByKeyword`**

```
YoutubeExplode.search(keyword)
  → List<Video>
  → map each Video to Song(title, artist=author.channelTitle, url, imageUrl=thumbnail)
```

The YouTube Data API key is not required when using `youtube_explode_dart` because the library scrapes the YouTube web interface. No API quota is consumed for search.

**`downloadMp3AudioFromUrl`**

```
1. yt.videos.get(videoId)              — fetch video metadata
2. yt.videos.streamsClient.getManifest — get available streams
3. Pick highest-bitrate audio-only stream (muxedStreams fallback)
4. Open stream as byte chunks
5. Write chunks to <Documents>/lotus/audio/<safeFileName>.mp3
   - Report progress = bytesWritten / totalBytes on each chunk
6. Return absolute file path
7. finally: close YoutubeExplode instance
```

File name sanitization removes characters outside `[a-zA-Z0-9 _-]` and truncates to 100 chars.

---

## Presentation Layer

### Navigation

`MainScreen` holds an `IndexedStack` (preserves scroll state) with a `BottomNavigationBar`:

| Index | Page | Icon |
|-------|------|------|
| 0 | `HomePage` | home |
| 1 | `SearchPage` | search |
| 2 | `PlaylistPage` | playlist |
| 3 | `SettingsPage` | settings |

### Pages

#### `HomePage`
Displays recently played songs and downloaded library. Currently only has a theme toggle button — full implementation pending.

#### `SearchPage`

State-driven search page:

```
User types
  → 500ms debounce (Timer)
  → SearchPageNotifier.searchSongsByKeyword(keyword)
      → state = LOADING
      → SearchSongUseCase.searchSongByKeyword(keyword)
      → state = COMPLETED (songs=[...])
          or FAILED (errorMessage)

Display:
  IDLE     → "Type to search" prompt
  LOADING  → CircularProgressIndicator
  FAILED   → error message
  COMPLETED → ListView of SongTile widgets
```

Each `SongTile` shows thumbnail (or music_note icon fallback), title, artist, and a "more" overflow button. Tapping a tile triggers the download flow.

#### `PlaylistPage`
Displays user-created playlists and the auto-generated "Downloads" playlist (all locally stored songs). Placeholder — not yet implemented.

#### `SettingsPage`
App settings: theme toggle, download directory info, cache management. Placeholder — not yet implemented.

### State Pattern

Every async page follows this triple:

```
SearchPageState      — immutable state class, extends HttpResourceState
SearchPageNotifier   — StateNotifier<SearchPageState>, contains business logic
searchPageProvider   — StateNotifierProvider, wires Notifier + UseCase together
```

`HttpResourceState` holds `status: HttpResourceStatus` (IDLE / LOADING / FAILED / COMPLETED) and `errorMessage`. Page states extend it and add domain-specific fields (e.g., `songs: List<Song>?`).

### Theme

`LotusTheme` exposes `lightTheme` and `darkTheme`, both `ThemeData` built from `LotusColors`. Colors follow Material Design 3 with a green primary (#4C662B light / #B1D18A dark). `ThemeNotifier` holds `ThemeMode` and is toggled from any page via `ref.read(themeProvider.notifier).toggleTheme()`.

---

## Download Flow (Detailed)

```
User taps SongTile
      │
      ▼
DownloadNotifier.executeDownload(song.url)
      │
      ├─ state = DownloadLoading(progress: 0.0)
      │
      ▼
YoutubeRepository.downloadMp3AudioFromUrl(url, onProgress)
      │
      ├─ onProgress callback → state = DownloadLoading(progress: p)
      │   (triggers UI progress bar update)
      │
      ├─ Success → state = DownloadSuccess(filePath: '...')
      │   → update Song entity with localPath
      │   → persist to local DB
      │
      └─ Failure → state = DownloadFailure(errorMessage: '...')
```

`DownloadNotifier` uses sealed state classes so the UI can `switch` exhaustively:

```dart
switch (downloadState) {
  DownloadInitial()  => download button,
  DownloadLoading(p) => CircularProgressIndicator(value: p),
  DownloadSuccess()  => play button,
  DownloadFailure(e) => retry button + error snackbar,
}
```

---

## Local Storage

Downloaded songs need to persist across app restarts. Two pieces of data must be stored:

1. **The audio file** — written to `getApplicationDocumentsDirectory()/lotus/audio/` by `YoutubeRepository`.
2. **The song metadata** — title, artist, imageUrl, localPath, duration stored in a local database.

Recommended approach: **SQLite via `sqflite`**. See `storage.md` for the full schema (`songs`, `playlists`, `playlist_songs`) and `DatabaseHelper` / `SongDao` setup.

---

## Playback (Not Yet Implemented)

The player should use **`just_audio`** (already in pubspec.yaml as a commented dependency).

```
AudioPlayer.setFilePath(song.localPath)
AudioPlayer.play()
```

A persistent `MiniPlayer` widget sits above the `BottomNavigationBar` and shows the currently playing song. A full-screen player page expands from it. The player state (currentSong, isPlaying, position, queue) lives in a global `PlayerNotifier`.

---

## Key Dependencies

| Package | Purpose | Status |
|---------|---------|--------|
| `flutter_riverpod` | State management | Active |
| `youtube_explode_dart` | YouTube search + audio stream resolution | Installed, partially wired |
| `just_audio` | Local file audio playback | Commented out in pubspec |
| `path_provider` | Resolve documents directory | Commented out in pubspec |
| `sqflite` | Local song metadata persistence | Not yet added |

To enable the download and playback features, uncomment `just_audio`, `path_provider`, and `on_audio_query` in `pubspec.yaml` and run `flutter pub get`.

---

## Known Issues & TODOs

| Location | Issue |
|----------|-------|
| `SearchPageState.copyWith()` | Bug: `errorMessage ?? errorMessage` should be `errorMessage ?? this.errorMessage` |
| `YoutubeRepository` | Entire implementation commented out — needs to be uncommented and wired to provider |
| `DownloadNotifier` | Entire implementation commented out — needs to be uncommented and wired to provider |
| `SearchSongUseCase` | Returns hardcoded mock data — needs real `IYoutubeRepository` injection |
| `SearchPage_state_provider.dart` | Constructs `SearchSongUseCase()` without a real repo — needs `YoutubeRepository` injected |
| `YoutubeUseCase` | Methods are stubs — to be replaced or removed |
| `HomepageProvider` | Empty stub — needs proper provider |
| `PlaylistPage` | Empty scaffold |
| `SettingsPage` | Empty scaffold |
| `provider` package | Listed in pubspec but unused — can be removed |

---

## Implementation Priority Order

1. Fix `SearchPageState.copyWith()` bug
2. Uncomment and connect `YoutubeRepository` — wire it into the provider tree
3. Replace mock in `SearchSongUseCase` with real repo call
4. Uncomment and connect `DownloadNotifier` — add download button to `SongTile`
5. Add `path_provider` and set up the download directory
6. Add `sqflite` and set up `DatabaseHelper` + `SongDao` for song metadata persistence
7. Add `just_audio` and implement `PlayerNotifier` + `MiniPlayer` widget
8. Implement `PlaylistPage` (show downloaded songs)
9. Implement `SettingsPage` (theme toggle, storage info)
10. Expand `HomePage` with recently played / downloaded list
