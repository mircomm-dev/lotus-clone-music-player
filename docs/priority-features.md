# Priority Features — Lock Screen Controls & Lyrics

## 1. Lock Screen & Notification Controls

### Why

Users expect to control playback without unlocking their phone. Without this, the app feels broken the moment the screen turns off. `audio_service` wraps `just_audio` and handles the entire OS integration — media session, notification, lock screen, Bluetooth headset buttons, and CarPlay/Android Auto.

### Dependencies

```yaml
just_audio: ^0.9.40
audio_service: ^0.18.15
```

These two are designed to work together. `audio_service` runs the player in a background isolate that the OS keeps alive even when the app is in the background.

### Architecture

`audio_service` introduces a `AudioHandler` — a class that the OS talks to directly. All player commands (play, pause, seek, skip) flow through it.

```
OS / Notification / Lock Screen
        │
        ▼
  AudioHandler          ← background isolate, kept alive by OS
  (LotusAudioHandler)
        │
        ▼
    AudioPlayer         ← just_audio instance lives here
        │
        ▼
  PlayerNotifier        ← Riverpod, broadcasts state to UI
```

### Implementation

#### `LotusAudioHandler`

```dart
class LotusAudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  final _player = AudioPlayer();

  LotusAudioHandler() {
    _player.playbackEventStream.map(_transformEvent).pipe(playbackState);
    _player.currentIndexStream.listen((index) {
      if (index != null) mediaItem.add(queue.value[index]);
    });
  }

  // Called by OS / notification buttons
  @override Future<void> play() => _player.play();
  @override Future<void> pause() => _player.pause();
  @override Future<void> stop() => _player.stop();
  @override Future<void> seek(Duration position) => _player.seek(position);
  @override Future<void> skipToNext() => _player.seekToNext();
  @override Future<void> skipToPrevious() => _player.seekToPrevious();

  Future<void> loadSong(Song song) async {
    final item = MediaItem(
      id: song.localPath!,
      title: song.title,
      artist: song.artist,
      duration: Duration(seconds: song.durationSeconds ?? 0),
      artUri: song.thumbnailPath != null
          ? Uri.file(song.thumbnailPath!)
          : null,
    );
    mediaItem.add(item);
    await _player.setFilePath(song.localPath!);
  }

  PlaybackState _transformEvent(PlaybackEvent event) {
    return PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        _player.playing ? MediaControl.pause : MediaControl.play,
        MediaControl.skipToNext,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      playing: _player.playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState]!,
    );
  }
}
```

#### Registering the Handler at Startup

`main.dart` initializes the handler before `runApp`:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final audioHandler = await AudioService.init(
    builder: () => LotusAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.lotus.music.channel',
      androidNotificationChannelName: 'Lotus Music',
      androidNotificationOngoing: true,  // keeps notification alive while playing
      androidStopForegroundOnPause: true,
    ),
  );

  runApp(
    ProviderScope(
      overrides: [
        audioHandlerProvider.overrideWithValue(audioHandler),
      ],
      child: const MyApp(),
    ),
  );
}
```

#### Riverpod Provider

```dart
// Injected at startup via override — never constructed by Riverpod itself
final audioHandlerProvider = Provider<LotusAudioHandler>((_) => throw UnimplementedError());

// UI reads player state from here
final playerStateProvider = StreamProvider((ref) {
  return ref.watch(audioHandlerProvider).playbackState;
});

final currentSongProvider = StreamProvider((ref) {
  return ref.watch(audioHandlerProvider).mediaItem;
});
```

### Platform Setup

**Android** — `AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK"/>

<service
  android:name="com.ryanheise.audioservice.AudioServiceService"
  android:foregroundServiceType="mediaPlayback"
  android:exported="true">
  <intent-filter>
    <action android:name="android.media.browse.MediaBrowserService"/>
  </intent-filter>
</service>

<receiver android:name="com.ryanheise.audioservice.MediaButtonReceiver"
  android:exported="true">
  <intent-filter>
    <action android:name="android.intent.action.MEDIA_BUTTON"/>
  </intent-filter>
</receiver>
```

**iOS** — `Info.plist`:

```xml
<key>UIBackgroundModes</key>
<array>
  <string>audio</string>
</array>
```

That single key is all iOS needs. `audio_service` handles the AVAudioSession configuration internally.

---

## 2. Synced Lyrics

### Why

Synced lyrics scroll line by line in time with the song, turning the player screen into something worth looking at. LRCLIB provides them for free — no API key, no quota, no account.

### API

```
GET https://lrclib.net/api/get
  ?track_name=<title>
  &artist_name=<artist>
  &duration=<seconds>
```

Returns JSON with a `syncedLyrics` field in `.lrc` format:

```
[00:14.32] First line of the song
[00:18.90] Second line
[00:22.11] ...
```

If no synced lyrics exist, `syncedLyrics` is null but `plainLyrics` may still be populated (static fallback).

### LRC Parsing

```dart
class LrcLine {
  final Duration timestamp;
  final String text;
  const LrcLine({required this.timestamp, required this.text});
}

List<LrcLine> parseLrc(String lrc) {
  final pattern = RegExp(r'\[(\d{2}):(\d{2})\.(\d{2})\](.*)');
  return lrc
      .split('\n')
      .map((line) => pattern.firstMatch(line.trim()))
      .whereType<RegExpMatch>()
      .map((m) => LrcLine(
            timestamp: Duration(
              minutes: int.parse(m.group(1)!),
              seconds: int.parse(m.group(2)!),
              milliseconds: int.parse(m.group(3)!) * 10,
            ),
            text: m.group(4)!.trim(),
          ))
      .where((l) => l.text.isNotEmpty)
      .toList()
    ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
}
```

### State & Provider

```dart
@riverpod
Future<List<LrcLine>> lyrics(LyricsRef ref, Song song) async {
  final uri = Uri.https('lrclib.net', '/api/get', {
    'track_name': song.title,
    'artist_name': song.artist,
    'duration': '${song.durationSeconds ?? 0}',
  });

  final response = await http.get(uri);
  if (response.statusCode == 404) return [];

  final json = jsonDecode(response.body);
  final synced = json['syncedLyrics'] as String?;
  if (synced != null) return parseLrc(synced);

  // Plain lyrics fallback — no timestamps, just display statically
  final plain = json['plainLyrics'] as String?;
  if (plain != null) {
    return plain.split('\n').map((l) => LrcLine(
      timestamp: Duration.zero,
      text: l.trim(),
    )).toList();
  }

  return [];
}
```

### Active Line Detection

```dart
int activeLineIndex(List<LrcLine> lines, Duration position) {
  // Last line whose timestamp is <= current position
  int result = 0;
  for (int i = 0; i < lines.length; i++) {
    if (lines[i].timestamp <= position) result = i;
    else break;
  }
  return result;
}
```

### UI — Scrolling Lyrics Widget

```dart
class LyricsView extends ConsumerStatefulWidget {
  final Song song;
  const LyricsView({super.key, required this.song});

  @override
  ConsumerState<LyricsView> createState() => _LyricsViewState();
}

class _LyricsViewState extends ConsumerState<LyricsView> {
  final _scrollController = ScrollController();
  int _lastIndex = -1;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToActive(int index, int total) {
    if (index == _lastIndex) return;
    _lastIndex = index;

    // Estimate item height ~48px, keep active line centered
    final offset = (index * 48.0) - (_scrollController.position.viewportDimension / 2);
    _scrollController.animateTo(
      offset.clamp(0.0, _scrollController.position.maxScrollExtent),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lyricsAsync = ref.watch(lyricsProvider(widget.song));
    final position = ref.watch(playerStateProvider).valueOrNull?.position ?? Duration.zero;

    return lyricsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const Center(child: Text('No lyrics found')),
      data: (lines) {
        if (lines.isEmpty) return const Center(child: Text('No lyrics found'));

        final activeIndex = activeLineIndex(lines, position);
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _scrollToActive(activeIndex, lines.length),
        );

        return ListView.builder(
          controller: _scrollController,
          itemCount: lines.length,
          itemBuilder: (context, i) {
            final isActive = i == activeIndex;
            return AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              style: TextStyle(
                fontSize: isActive ? 18 : 15,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                color: isActive
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                child: Text(lines[i].text, textAlign: TextAlign.center),
              ),
            );
          },
        );
      },
    );
  }
}
```

### Caching

Don't re-fetch lyrics on every player open. Cache the raw LRC string in SQLite alongside the song — the `songs` table already has a `cached_lyrics` column for this:

```dart
// Already on the Song entity
String? cachedLyrics;  // raw LRC string, null if not yet fetched or not found
```

In the `lyricsProvider`, check `song.cachedLyrics` first before hitting the network. Write back via `SongDao.updateCachedLyrics(id, lrc)` after a successful fetch.

### Player Screen Layout

The player screen splits vertically between the wave progress bar + controls at the bottom and the lyrics view filling the space above:

```
┌─────────────────────────────┐
│                             │
│   previous line (muted)     │
│                             │
│   ACTIVE LINE (bold)        │  ← auto-scrolls, centered
│                             │
│   next line (muted)         │
│                             │
├─────────────────────────────┤
│  [thumbnail]  title/artist  │
│  ▶ ━━━━━━━━━━━━━━━━━━━━━━━  │  ← WaveProgressBar
│  ⏮        ⏸        ⏭       │
└─────────────────────────────┘
```

Tap the lyrics area to toggle between lyrics view and a full album art view.
