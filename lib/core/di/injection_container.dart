import 'package:audio_service/audio_service.dart';
import 'package:get_it/get_it.dart';
import 'package:kodai_fm/features/radio/data/datasources/radio_audio_handler.dart';
import 'package:kodai_fm/features/radio/data/repositories/radio_repository_impl.dart';
import 'package:kodai_fm/features/radio/domain/repositories/radio_repository.dart';
import 'package:kodai_fm/features/radio/presentation/bloc/radio_bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // External
  sl.registerLazySingleton(() => Connectivity());

  // Services
  final audioHandler = await AudioService.init(
    builder: () => RadioAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.example.kodai_fm.channel.audio',
      androidNotificationChannelName: 'Kodai FM Radio',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
      androidNotificationIcon: 'mipmap/ic_launcher',
    ),
  );
  sl.registerLazySingleton<RadioAudioHandler>(() => audioHandler);

  // Repository
  sl.registerLazySingleton<RadioRepository>(
    () => RadioRepositoryImpl(sl<RadioAudioHandler>()),
  );

  // Bloc
  sl.registerFactory(() => RadioBloc(
    repository: sl<RadioRepository>(),
    connectivity: sl<Connectivity>(),
  ));
}
