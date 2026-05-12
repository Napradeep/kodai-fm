import 'package:equatable/equatable.dart';

enum PlayerState { idle, loading, buffering, playing, paused, stopped, reconnecting, offline, error }

class RadioState extends Equatable {
  final PlayerState status;
  final String metadata;
  final String? errorMessage;
  final bool isConnected;

  const RadioState({
    this.status = PlayerState.idle,
    this.metadata = 'Kodai FM',
    this.errorMessage,
    this.isConnected = true,
  });

  RadioState copyWith({
    PlayerState? status,
    String? metadata,
    String? errorMessage,
    bool? isConnected,
  }) {
    return RadioState(
      status: status ?? this.status,
      metadata: metadata ?? this.metadata,
      errorMessage: errorMessage ?? this.errorMessage,
      isConnected: isConnected ?? this.isConnected,
    );
  }

  @override
  List<Object?> get props => [status, metadata, errorMessage, isConnected];
}
