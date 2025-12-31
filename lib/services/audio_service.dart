import 'package:just_audio/just_audio.dart';

class AudioService {
  // The core player engine
  final AudioPlayer _player = AudioPlayer();

  // Accessor to get the player (needed later for the visualizer)
  AudioPlayer get player => _player;

  // Add this getter to the AudioService class
  Duration get totalDuration => _player.duration ?? Duration.zero;

  // 1. Load the file and get total length (Requirement 2)
  Future<Duration?> loadFile(String filePath) async {
    return await _player.setFilePath(filePath);
  }

  // 2. Play a specific section (Requirement 3 & 4)
  Future<void> playSnippet({
    required String filePath,
    required double startSeconds,
    required double endSeconds,
    required bool shouldLoop,
  }) async {
    // Define the 'Clip' (The snippet)
    final start = Duration(milliseconds: (startSeconds * 1000).toInt());
    final end = Duration(milliseconds: (endSeconds * 1000).toInt());

    await _player.setAudioSource(
      AudioSource.file(
        filePath,
        // This is the magic part: it tells the player the file "starts" and "ends"
        // exactly where the user moved the sliders.
        tag: "Snippet",
      ),
      initialPosition: start,
    );

    // Toggle Looping (Requirement 4)
    await _player.setLoopMode(shouldLoop ? LoopMode.one : LoopMode.off);

    // Start playing
    _player.play();

    // Safety: Stop the player if it hits the end of the snippet and looping is off
    _player.positionStream.listen((position) {
      if (position >= end && !shouldLoop) {
        _player.pause();
        _player.seek(start); // Reset to start of snippet
      }
    });
  }

  Future<void> stop() => _player.stop();
  Future<void> dispose() => _player.dispose();
}