import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

class RadioAudioHandler extends BaseAudioHandler with SeekHandler {
  final AudioPlayer _player = AudioPlayer();
  final StreamController<String> _metadataController =
      StreamController<String>.broadcast();
  final StreamController<String> _errorController =
      StreamController<String>.broadcast();

  RadioAudioHandler() {
    _init();
  }

  Future<void> _init() async {
    // Broadcast player state changes
    _player.playbackEventStream.listen(_broadcastState);

    // Listen to ICY Metadata for the currently playing stream
    _player.icyMetadataStream.listen((IcyMetadata? metadata) {
      if (metadata != null && metadata.info != null) {
        final title = metadata.info?.title;
        if (title != null && title.isNotEmpty) {
          _metadataController.add(title);
          // Update media item with new title
          if (mediaItem.value != null) {
            final currentItem = mediaItem.value!;
            mediaItem.add(currentItem.copyWith(displaySubtitle: title));
          }
        }
      }
    });

    // Handle player errors
    _player.playbackEventStream.listen(
      (event) {},
      onError: (Object e, StackTrace stackTrace) {
        _errorController.add("Stream error: $e");
      },
    );
  }

  Stream<String> get metadataStream => _metadataController.stream;
  Stream<String> get errorStream => _errorController.stream;

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() async {
    await _player.stop();
    return super.stop();
  }

  @override
  Future<void> playMediaItem(MediaItem item) async {
    mediaItem.add(item);
    try {
      // Create audio source with icy metadata extraction enabled
      final source = AudioSource.uri(
        Uri.parse(item.extras?['url'] as String? ?? item.id),
      );

      await _player.setAudioSource(source);
      _player.play();
    } catch (e) {
      _errorController.add("Failed to load stream: $e");
    }
  }

  void _broadcastState(PlaybackEvent event) {
    final playing = _player.playing;
    playbackState.add(
      playbackState.value.copyWith(
        controls: [
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.stop,
        ],
        systemActions: const {MediaAction.seek, MediaAction.playPause},
        androidCompactActionIndices: const [0, 1],
        processingState: const {
          ProcessingState.idle: AudioProcessingState.idle,
          ProcessingState.loading: AudioProcessingState.loading,
          ProcessingState.buffering: AudioProcessingState.buffering,
          ProcessingState.ready: AudioProcessingState.ready,
          ProcessingState.completed: AudioProcessingState.completed,
        }[_player.processingState]!,
        playing: playing,
        updatePosition: _player.position,
        bufferedPosition: _player.bufferedPosition,
        speed: _player.speed,
        queueIndex: event.currentIndex,
      ),
    );
  }
}
