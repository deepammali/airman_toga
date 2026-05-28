# Video Integration — TOGA Flutter App

## Overview
The TOGA app integrates video-based lectures directly into the Study Chapters using the `youtube_player_flutter` package. This allows cadets to watch instructional videos (e.g., aerodynamics, weather systems) without leaving the app.

## Architecture

Videos are served dynamically based on the API response. In the `StudySubject` payload, individual chapters can optionally include a `video_id` property.

```json
{
  "id": "ch_001",
  "chapter": "Atmosphere",
  "completed": true,
  "duration_mins": 45,
  "video_id": "4b-p_fR1_k4",
  "content": "The atmosphere is a mixture of gases..."
}
```

If `video_id` is present, `chapter_content_screen.dart` automatically initializes a `YoutubePlayerController`.

## Implementation Details

### `YoutubePlayerBuilder`
The video player must be wrapped in a `YoutubePlayerBuilder`. This is critical for properly handling full-screen transitions. Without the builder, tapping the full-screen button may cause UI layout breaks or overlapping system UI.

```dart
return YoutubePlayerBuilder(
  player: YoutubePlayer(
    controller: _controller!,
    showVideoProgressIndicator: true,
    progressIndicatorColor: AppTheme.accentBlue,
  ),
  builder: (context, player) {
    return _buildScaffold(context, player: player);
  },
);
```

### Lifecycle Management
To prevent videos from continuing to play in the background when a user hits the "Back" button, the controller must be paused in the `deactivate()` lifecycle method:

```dart
@override
void deactivate() {
  // Pauses video while navigating to the previous page.
  _controller?.pause();
  super.deactivate();
}

@override
void dispose() {
  _controller?.dispose();
  super.dispose();
}
```

## Known Limitations
1. **Requires Internet:** YouTube video playback cannot be cached for offline viewing due to YouTube's Terms of Service. If the cadet is offline, the video player will not load, though the text content will still be visible if synced.
2. **Web Support:** The `youtube_player_flutter` package utilizes `YoutubePlayerIFrame` under the hood for web support, but the current configuration is strictly optimized for Android/iOS native views.
3. **Embedding Restrictions (Error 150):** The app uses YouTube's IFrame API. If a video creator disables "Allow Embedding" in their YouTube Studio settings, the video will throw `Error 150` and fail to play. When selecting video IDs for the curriculum, always ensure they are fully public and embeddable.
