import 'package:kodai_fm/features/radio/domain/entities/radio_station.dart';

abstract class RadioRepository {
  Future<void> initService();
  Future<void> play(RadioStation station);
  Future<void> pause();
  Future<void> stop();
  Stream<String> get currentMetadataStream;
  Stream<bool> get isPlayingStream;
  Stream<bool> get isBufferingStream;
  Stream<String> get errorStream;
}
