import 'package:audio_service/audio_service.dart';
import 'package:kodai_fm/features/radio/data/datasources/radio_audio_handler.dart';
import 'package:kodai_fm/features/radio/domain/entities/radio_station.dart';
import 'package:kodai_fm/features/radio/domain/repositories/radio_repository.dart';

class RadioRepositoryImpl implements RadioRepository {
  final RadioAudioHandler _audioHandler;

  RadioRepositoryImpl(this._audioHandler);

  @override
  Future<void> initService() async {
    // Initialization is handled by AudioService.init() in di/injection_container.dart
  }

  @override
  Future<void> play(RadioStation station) async {
    final mediaItem = MediaItem(
      id: station.id,
      album: "Live Radio",
      title: station.title,
      artUri: station.artUri != null ? Uri.parse(station.artUri!) : null,
      extras: {'url': station.url},
    );
    await _audioHandler.playMediaItem(mediaItem);
  }

  @override
  Future<void> pause() async {
    await _audioHandler.pause();
  }

  @override
  Future<void> stop() async {
    await _audioHandler.stop();
  }

  @override
  Stream<String> get currentMetadataStream => _audioHandler.metadataStream;

  @override
  Stream<bool> get isPlayingStream => _audioHandler.playbackState.map((state) => state.playing);

  @override
  Stream<bool> get isBufferingStream => _audioHandler.playbackState.map(
      (state) => state.processingState == AudioProcessingState.loading || 
                 state.processingState == AudioProcessingState.buffering
  );

  @override
  Stream<String> get errorStream => _audioHandler.errorStream;
}
