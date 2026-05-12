import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kodai_fm/features/radio/domain/entities/radio_station.dart';
import 'package:kodai_fm/features/radio/presentation/bloc/radio_bloc.dart';
import 'package:kodai_fm/features/radio/presentation/bloc/radio_event.dart';
import 'package:kodai_fm/features/radio/presentation/bloc/radio_state.dart';

class PlayerControls extends StatelessWidget {
  final RadioStation station;

  const PlayerControls({super.key, required this.station});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocBuilder<RadioBloc, RadioState>(
      builder: (context, state) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.stop_circle_outlined),
              iconSize: 48.0,
              color: isDark ? Colors.white38 : Colors.black26,
              onPressed: () {
                context.read<RadioBloc>().add(StopRadio());
              },
            ),
            const SizedBox(width: 20),
            _buildPlayPauseButton(context, state),
            const SizedBox(width: 20),
            IconButton(
              icon: const Icon(Icons.share_outlined),
              iconSize: 32.0,
              color: isDark ? Colors.white38 : Colors.black26,
              onPressed: () {
                // Share functionality
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildPlayPauseButton(BuildContext context, RadioState state) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;

    if (state.status == PlayerState.loading ||
        state.status == PlayerState.buffering ||
        state.status == PlayerState.reconnecting) {
      return Container(
        margin: const EdgeInsets.all(8.0),
        width: 64.0,
        height: 64.0,
        child: CircularProgressIndicator(
          color: primaryColor,
          strokeWidth: 3,
        ),
      );
    } else if (state.status == PlayerState.playing) {
      return IconButton(
        icon: const Icon(Icons.pause_circle_filled),
        iconSize: 84.0,
        color: primaryColor,
        onPressed: () {
          context.read<RadioBloc>().add(PauseRadio());
        },
      );
    } else {
      return IconButton(
        icon: const Icon(Icons.play_circle_fill),
        iconSize: 84.0,
        color: primaryColor,
        onPressed: () {
          context.read<RadioBloc>().add(PlayRadio(station));
        },
      );
    }
  }
}
