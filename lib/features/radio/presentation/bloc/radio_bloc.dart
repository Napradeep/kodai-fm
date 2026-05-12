import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:kodai_fm/features/radio/domain/repositories/radio_repository.dart';
import 'radio_event.dart';
import 'radio_state.dart';

class RadioBloc extends Bloc<RadioEvent, RadioState> {
  final RadioRepository repository;
  final Connectivity connectivity;

  StreamSubscription? _metadataSubscription;
  StreamSubscription? _playbackSubscription;
  StreamSubscription? _bufferingSubscription;
  StreamSubscription? _errorSubscription;
  StreamSubscription? _connectivitySubscription;

  RadioBloc({required this.repository, required this.connectivity}) : super(const RadioState()) {
    on<PlayRadio>(_onPlayRadio);
    on<PauseRadio>(_onPauseRadio);
    on<StopRadio>(_onStopRadio);
    on<UpdateMetadata>(_onUpdateMetadata);
    on<RadioPlaybackStateChanged>(_onPlaybackStateChanged);
    on<RadioBufferingStateChanged>(_onBufferingStateChanged);
    on<RadioErrorOccurred>(_onErrorOccurred);
    on<ConnectivityChanged>(_onConnectivityChanged);

    _initSubscriptions();
  }

  void _initSubscriptions() {
    _metadataSubscription = repository.currentMetadataStream.listen((metadata) {
      add(UpdateMetadata(metadata));
    });

    _playbackSubscription = repository.isPlayingStream.listen((isPlaying) {
      add(RadioPlaybackStateChanged(isPlaying));
    });

    _bufferingSubscription = repository.isBufferingStream.listen((isBuffering) {
      add(RadioBufferingStateChanged(isBuffering));
    });

    _errorSubscription = repository.errorStream.listen((error) {
      add(RadioErrorOccurred(error));
    });

    _connectivitySubscription = connectivity.onConnectivityChanged.listen((results) {
      final isConnected = results.isNotEmpty && results.any((r) => r != ConnectivityResult.none);
      add(ConnectivityChanged(isConnected));
    });
  }

  Future<void> _onPlayRadio(PlayRadio event, Emitter<RadioState> emit) async {
    if (!state.isConnected) {
      emit(state.copyWith(status: PlayerState.offline, errorMessage: "No internet connection"));
      return;
    }
    emit(state.copyWith(status: PlayerState.loading, errorMessage: null));
    try {
      await repository.play(event.station);
    } catch (e) {
      emit(state.copyWith(status: PlayerState.error, errorMessage: e.toString()));
    }
  }

  Future<void> _onPauseRadio(PauseRadio event, Emitter<RadioState> emit) async {
    await repository.pause();
  }

  Future<void> _onStopRadio(StopRadio event, Emitter<RadioState> emit) async {
    await repository.stop();
    emit(state.copyWith(status: PlayerState.stopped, metadata: 'Kodai FM'));
  }

  void _onUpdateMetadata(UpdateMetadata event, Emitter<RadioState> emit) {
    emit(state.copyWith(metadata: event.metadata));
  }

  void _onPlaybackStateChanged(RadioPlaybackStateChanged event, Emitter<RadioState> emit) {
    if (state.status == PlayerState.error) return; // don't override error state just from play state change
    if (event.isPlaying) {
      emit(state.copyWith(status: PlayerState.playing));
    } else {
      if (state.status != PlayerState.stopped && state.status != PlayerState.idle) {
        emit(state.copyWith(status: PlayerState.paused));
      }
    }
  }

  void _onBufferingStateChanged(RadioBufferingStateChanged event, Emitter<RadioState> emit) {
    if (event.isBuffering && state.status != PlayerState.stopped) {
      emit(state.copyWith(status: PlayerState.buffering));
    }
  }

  void _onErrorOccurred(RadioErrorOccurred event, Emitter<RadioState> emit) {
    emit(state.copyWith(status: PlayerState.error, errorMessage: event.message));
  }

  void _onConnectivityChanged(ConnectivityChanged event, Emitter<RadioState> emit) {
    if (event.isConnected && !state.isConnected) {
      if (state.status == PlayerState.offline || state.status == PlayerState.error) {
        emit(state.copyWith(isConnected: true, status: PlayerState.reconnecting));
        // Auto-reconnect could be triggered here by adding a PlayRadio event if we saved the last station
      } else {
        emit(state.copyWith(isConnected: true));
      }
    } else if (!event.isConnected) {
      emit(state.copyWith(isConnected: false, status: PlayerState.offline));
    }
  }

  @override
  Future<void> close() {
    _metadataSubscription?.cancel();
    _playbackSubscription?.cancel();
    _bufferingSubscription?.cancel();
    _errorSubscription?.cancel();
    _connectivitySubscription?.cancel();
    return super.close();
  }
}
