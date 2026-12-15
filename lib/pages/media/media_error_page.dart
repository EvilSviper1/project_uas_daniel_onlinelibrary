import 'package:flutter/material.dart';

enum MediaErrorType { gameLaunch, playback }

class MediaErrorPage extends StatelessWidget {
  final MediaErrorType type;
  final VoidCallback onRetry;

  const MediaErrorPage({super.key, required this.type, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final gameLaunch = type == MediaErrorType.gameLaunch;
    return Scaffold(
      appBar: AppBar(
        title: Text(gameLaunch ? 'Game launch failed' : 'Playback interrupted'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  gameLaunch
                      ? Icons.sports_esports_outlined
                      : Icons.play_circle_outline,
                  size: 72,
                  color: const Color(0xFF7257A5),
                ),
                const SizedBox(height: 16),
                Text(
                  gameLaunch ? 'Game launch failed' : 'Playback interrupted',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  gameLaunch
                      ? 'The game could not start. Try again or return to the library.'
                      : 'Playback stopped unexpectedly. Resume or try again.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: onRetry,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: Text(gameLaunch ? 'Retry launch' : 'Resume playback'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: const Text('Return'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
