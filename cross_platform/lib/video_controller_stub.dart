import 'package:video_player/video_player.dart';

VideoPlayerController createVideoController(String path) {
  throw UnsupportedError('Local file playback is only available on supported native platforms.');
}
