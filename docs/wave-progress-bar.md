# Wave Progress Bar

A sinusoidal progress bar for the music player screen. The bar renders as a continuous sine wave that flows horizontally while the song plays. The portion left of the playhead is drawn in the active color; the portion right is drawn in a muted color. Tapping or dragging seeks the song.

---

## Visual Breakdown

```
─────╮   ╭─────╮   ╭──|──╮   ╭─────╮   ╭─────
      ╰─╯       ╰─╯  |    ╰─╯       ╰─╯
                      ↑
                  progress point
     [  active color  ] [    inactive color    ]
```

- The wave flows left continuously (phase shifts over time)
- When paused, the wave freezes in place
- The split point moves right as the song progresses
- A small circular thumb sits on the wave at the progress point

---

## Implementation

### 1. Painter

```dart
import 'dart:math';
import 'package:flutter/material.dart';

class WaveProgressPainter extends CustomPainter {
  final double progress;   // 0.0 → 1.0
  final double phase;      // 0.0 → 2π, animated over time
  final Color activeColor;
  final Color inactiveColor;
  final double amplitude;  // wave height in logical pixels
  final double frequency;  // number of full cycles across the bar width

  WaveProgressPainter({
    required this.progress,
    required this.phase,
    required this.activeColor,
    required this.inactiveColor,
    this.amplitude = 6.0,
    this.frequency = 3.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final progressX = size.width * progress.clamp(0.0, 1.0);

    // Draw inactive (right) segment
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(progressX, 0, size.width, size.height));
    _drawWave(canvas, size, inactiveColor, strokeWidth: 2.5);
    canvas.restore();

    // Draw active (left) segment
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(0, 0, progressX, size.height));
    _drawWave(canvas, size, activeColor, strokeWidth: 3.0);
    canvas.restore();

    // Thumb circle at the split point
    final thumbY = size.height / 2 +
        amplitude * sin((progressX / size.width) * frequency * 2 * pi + phase);
    _drawThumb(canvas, Offset(progressX, thumbY), activeColor);
  }

  void _drawWave(Canvas canvas, Size size, Color color, {required double strokeWidth}) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    final centerY = size.height / 2;
    // Step every 2px — smooth enough, cheap enough
    const step = 2.0;

    path.moveTo(0, centerY + amplitude * sin(phase));

    for (double x = step; x <= size.width; x += step) {
      final y = centerY +
          amplitude * sin((x / size.width) * frequency * 2 * pi + phase);
      path.lineTo(x, y);
    }

    canvas.drawPath(path, paint);
  }

  void _drawThumb(Canvas canvas, Offset center, Color color) {
    canvas.drawCircle(
      center,
      5.0,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(WaveProgressPainter old) =>
      old.progress != progress || old.phase != phase;
}
```

### 2. Widget

```dart
class WaveProgressBar extends StatefulWidget {
  final double progress;           // 0.0 → 1.0, driven by audio player
  final bool isPlaying;
  final ValueChanged<double>? onSeek; // called with new progress on drag/tap
  final Color activeColor;
  final Color inactiveColor;
  final double amplitude;
  final double frequency;
  final Duration animationSpeed;   // time for one full phase cycle

  const WaveProgressBar({
    super.key,
    required this.progress,
    required this.isPlaying,
    this.onSeek,
    this.activeColor = const Color(0xFF4C662B),
    this.inactiveColor = const Color(0x554C662B),
    this.amplitude = 6.0,
    this.frequency = 3.0,
    this.animationSpeed = const Duration(seconds: 2),
  });

  @override
  State<WaveProgressBar> createState() => _WaveProgressBarState();
}

class _WaveProgressBarState extends State<WaveProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _phaseController;

  @override
  void initState() {
    super.initState();
    _phaseController = AnimationController(
      vsync: this,
      duration: widget.animationSpeed,
    );
    if (widget.isPlaying) _phaseController.repeat();
  }

  @override
  void didUpdateWidget(WaveProgressBar old) {
    super.didUpdateWidget(old);
    if (widget.isPlaying && !_phaseController.isAnimating) {
      _phaseController.repeat();
    } else if (!widget.isPlaying && _phaseController.isAnimating) {
      _phaseController.stop(); // freeze wave when paused
    }
  }

  @override
  void dispose() {
    _phaseController.dispose();
    super.dispose();
  }

  void _handleSeek(Offset localPosition, double totalWidth) {
    final newProgress = (localPosition.dx / totalWidth).clamp(0.0, 1.0);
    widget.onSeek?.call(newProgress);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _phaseController,
      builder: (context, _) {
        final phase = _phaseController.value * 2 * pi;
        return GestureDetector(
          onTapDown: (d) => _handleSeek(d.localPosition, context.size!.width),
          onHorizontalDragUpdate: (d) =>
              _handleSeek(d.localPosition, context.size!.width),
          child: SizedBox(
            height: 32, // tall enough to comfortably tap
            child: CustomPaint(
              painter: WaveProgressPainter(
                progress: widget.progress,
                phase: phase,
                activeColor: widget.activeColor,
                inactiveColor: widget.inactiveColor,
                amplitude: widget.amplitude,
                frequency: widget.frequency,
              ),
              size: Size.infinite,
            ),
          ),
        );
      },
    );
  }
}
```

### 3. Usage in the Player Page

```dart
WaveProgressBar(
  progress: playerState.position.inMilliseconds /
            playerState.duration.inMilliseconds,
  isPlaying: playerState.isPlaying,
  onSeek: (p) {
    final target = playerState.duration * p;
    ref.read(playerNotifierProvider.notifier).seekTo(target);
  },
  activeColor: Theme.of(context).colorScheme.primary,
  inactiveColor: Theme.of(context).colorScheme.primary.withOpacity(0.3),
)
```

---

## Parameters

| Parameter | Default | Effect |
|-----------|---------|--------|
| `amplitude` | `6.0` | Wave height in px — increase for more dramatic waves |
| `frequency` | `3.0` | Number of full sine cycles visible across the bar |
| `animationSpeed` | `2s` | Time per full phase cycle — lower = faster flowing wave |
| `inactiveColor` | `primary @ 33%` | Right-side (unplayed) wave color |

---

## Behavior Notes

- **Paused** — `_phaseController.stop()` freezes the wave mid-animation. The progress split and thumb still render correctly, just statically.
- **Seeking** — `onSeek` is fired continuously during drag so the split moves in real time. Debounce the actual `AudioPlayer.seek()` call if needed to avoid hammering the player.
- **Zero duration** — guard against division by zero when `duration` is zero (before the file loads). Clamp progress to `0.0` in that case.
- **Performance** — `shouldRepaint` only returns true when `progress` or `phase` changes, keeping repaints tight. The step size of `2px` keeps path nodes low (~200 points on a typical phone width).

---

## Tuning the Look

To make the wave subtler when inactive (like a near-flat line that barely moves):

```dart
// Pass a smaller amplitude to the inactive side by drawing two painters
// or conditionally scale amplitude based on isPlaying in the widget
final effectiveAmplitude = widget.isPlaying ? widget.amplitude : 2.0;
```

To add a soft glow on the active side, use `MaskFilter.blur` on the active paint:

```dart
..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0)
```
