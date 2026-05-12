import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kodai_fm/core/di/injection_container.dart';
import 'package:kodai_fm/features/radio/domain/entities/radio_station.dart';
import 'package:kodai_fm/features/radio/presentation/bloc/radio_bloc.dart';
import 'package:kodai_fm/features/radio/presentation/bloc/radio_event.dart';
import 'package:kodai_fm/features/radio/presentation/bloc/radio_state.dart';
import 'package:kodai_fm/features/radio/presentation/widgets/player_controls.dart';

class RadioPage extends StatelessWidget {
  const RadioPage({super.key});

  @override
  Widget build(BuildContext context) {
    // The test station requested by the user
    const station = RadioStation(
      id: 'pbaudio051',
      title: 'Kodai FM 100.5',
      url: 'https://air.pc.cdn.bitgravity.com/air/live/pbaudio051/master.m3u8',

      artUri: 'assets/images/kodai_fm_logo.png',
    );

    return BlocProvider(
      create: (_) => sl<RadioBloc>()..add(const PlayRadio(station)),
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: Theme.of(context).brightness == Brightness.dark
                  ? [const Color(0xFF0D1B2A), const Color(0xFF1B263B)]
                  : [const Color(0xFFF0F4F8), Colors.white],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 32.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.keyboard_arrow_down,
                          color: Theme.of(context).iconTheme.color,
                          size: 32,
                        ),
                        onPressed: () {},
                      ),
                      Text(
                        'KODAI FM 100.5',
                        style: TextStyle(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white70
                              : Colors.black54,
                          fontSize: 12,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.more_vert,
                          color: Theme.of(context).iconTheme.color,
                        ),
                        onPressed: () {},
                      ),
                    ],
                  ),
                  const Spacer(),
                  // Logo / Album Art
                  Container(
                    width: MediaQuery.of(context).size.width * 0.75,
                    height: MediaQuery.of(context).size.width * 0.75,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.2),
                          offset: const Offset(0, 20),
                          blurRadius: 50,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/kodai_fm_logo.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 48),
                  // Metadata Info
                  BlocBuilder<RadioBloc, RadioState>(
                    builder: (context, state) {
                      return Column(
                        children: [
                          Text(
                            station.title,
                            style: TextStyle(
                              color:
                                  Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? Colors.white
                                  : Colors.black87,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            state.metadata,
                            style: TextStyle(
                              color:
                                  Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? Colors.white70
                                  : Colors.black54,
                              fontSize: 18,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 16),
                          if (!state.isConnected)
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.wifi_off,
                                  color: Colors.redAccent,
                                  size: 16,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  "Offline",
                                  style: TextStyle(color: Colors.redAccent),
                                ),
                              ],
                            ),
                          if (state.errorMessage != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                state.errorMessage!,
                                style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: 12,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const Spacer(),
                  PlayerControls(station: station),
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
