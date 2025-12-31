import 'dart:io';
import 'package:flutter/material.dart';
// Imports for our custom bricks
import 'services/audio_service.dart';
import 'services/library_service.dart';
import 'widgets/visualizer_display.dart';
import 'widgets/editor_controls.dart';
import 'widgets/library_drawer.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: SnipVisualizerHome(),
  ));
}

class SnipVisualizerHome extends StatefulWidget {
  const SnipVisualizerHome({super.key});

  @override
  // ignore: no_leading_underscores_for_local_identifiers
  State<SnipVisualizerHome> createState() => _SnipVisualizerHomeState();
}

class _SnipVisualizerHomeState extends State<SnipVisualizerHome> {
  // Services
  final AudioService _audio = AudioService();
  final LibraryService _library = LibraryService();

  // App State
  String? _currentFilePath;
  bool _isPlaying = false;
  bool _isLooping = true;
  RangeValues _currentRange = const RangeValues(0, 10); // Default 0-10s
  Duration _totalDuration = Duration.zero;

  @override
  void initState() {
    super.initState();
    // Listen to player state changes to update UI automatically
    _audio.player.playerStateStream.listen((state) {
      setState(() {
        _isPlaying = state.playing;
      });
    });
  }

  @override
  void dispose() {
    _audio.stop().ignore();
    _audio.dispose().ignore();
    super.dispose();
  }

  // Logic to load a new file into the app
  Future<void> _loadFile(String path) async {
    _audio.stop(); // Stop previous song
    await _audio.loadFile(path);
    // Small delay to ensure duration is read
    await Future.delayed(const Duration(milliseconds: 200)); 

    setState(() {
      _currentFilePath = path;
      _totalDuration = _audio.totalDuration;
      // Reset sliders to beginning of new song
      _currentRange = RangeValues(0, _totalDuration.inSeconds.toDouble() > 10 ? 10 : _totalDuration.inSeconds.toDouble());
    });
  }

  void _handleImportTap() async {
    final file = await _library.importMp3();
    if (file != null) {
      await _loadFile(file.path);
      // Force drawer to reload by rebuilding parent (simple trigger)
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("File saved to Library!")));
      }
    }
  }

  void _handlePlayTap() {
    if (_isPlaying) {
      _audio.stop();
    } else {
      _audio.playSnippet(
        filePath: _currentFilePath!,
        startSeconds: _currentRange.start,
        endSeconds: _currentRange.end,
        shouldLoop: _isLooping,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("SnipVisualizer"),
        backgroundColor: Colors.black87,
      ),
      // The drawer appears when you swipe from left or click the menu icon
      drawer: LibraryDrawer(
        onFileSelected: (path) => _loadFile(path),
      ),
      body: Column(
        children: [
          // 1. The Visualizer Widget
          VisualizerDisplay(isPlaying: _isPlaying),

          Expanded(
            child: Center(
              child: _currentFilePath == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("No track loaded."),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: _handleImportTap,
                          icon: const Icon(Icons.add),
                          label: const Text("Import new MP3"),
                        ),
                        const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text("Or open the menu (top left) to see your library.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                        )
                      ],
                    )
                  // 2. The Editor Controls Widget (only shows if file loaded)
                  : SingleChildScrollView(
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text("Loaded: ${_currentFilePath!.split(Platform.pathSeparator).last}", style: const TextStyle(fontWeight: FontWeight.bold)),
                          ),
                          EditorControls(
                            totalDuration: _totalDuration,
                            currentRange: _currentRange,
                            isLooping: _isLooping,
                            isPlaying: _isPlaying,
                            onRangeChanged: (values) => setState(() => _currentRange = values),
                            onLoopChanged: (val) => setState(() => _isLooping = val),
                            onPlayPressed: _handlePlayTap,
                          ),
                          TextButton.icon(onPressed: _handleImportTap, icon: const Icon(Icons.add), label: const Text("Import another file"))
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}