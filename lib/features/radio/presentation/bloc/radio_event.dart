import 'package:equatable/equatable.dart';
import 'package:kodai_fm/features/radio/domain/entities/radio_station.dart';

abstract class RadioEvent extends Equatable {
  const RadioEvent();

  @override
  List<Object?> get props => [];
}

class PlayRadio extends RadioEvent {
  final RadioStation station;
  const PlayRadio(this.station);

  @override
  List<Object?> get props => [station];
}

class PauseRadio extends RadioEvent {}

class StopRadio extends RadioEvent {}

class UpdateMetadata extends RadioEvent {
  final String metadata;
  const UpdateMetadata(this.metadata);

  @override
  List<Object?> get props => [metadata];
}

class RadioPlaybackStateChanged extends RadioEvent {
  final bool isPlaying;
  const RadioPlaybackStateChanged(this.isPlaying);

  @override
  List<Object?> get props => [isPlaying];
}

class RadioBufferingStateChanged extends RadioEvent {
  final bool isBuffering;
  const RadioBufferingStateChanged(this.isBuffering);

  @override
  List<Object?> get props => [isBuffering];
}

class RadioErrorOccurred extends RadioEvent {
  final String message;
  const RadioErrorOccurred(this.message);

  @override
  List<Object?> get props => [message];
}

class ConnectivityChanged extends RadioEvent {
  final bool isConnected;
  const ConnectivityChanged(this.isConnected);

  @override
  List<Object?> get props => [isConnected];
}
