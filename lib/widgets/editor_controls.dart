import 'package:flutter/material.dart';

class EditorControls extends StatelessWidget {
  final Duration totalDuration;
  final RangeValues currentRange;
  final bool isLooping;
  final Function(RangeValues) onRangeChanged;
  final Function(bool) onLoopChanged;
  final VoidCallback onPlayPressed;
  final bool isPlaying;

  const EditorControls({
    super.key,
    required this.totalDuration,
    required this.currentRange,
    required this.isLooping,
    required this.onRangeChanged,
    required this.onLoopChanged,
    required this.onPlayPressed,
    required this.isPlaying,
  });

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitSeconds = twoDigits(d.inSeconds.remainder(60));
    return "${twoDigits(d.inMinutes)}:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Requirement 2: Display total length
            Text("Total Track Length: ${_formatDuration(totalDuration)}"),
            const SizedBox(height: 10),

            // Requirement 3: Trimming Sliders
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_formatDuration(Duration(seconds: currentRange.start.toInt()))),
                Text(_formatDuration(Duration(seconds: currentRange.end.toInt()))),
              ],
            ),
            RangeSlider(
              values: currentRange,
              min: 0.0,
              max: totalDuration.inSeconds.toDouble() + 1.0, // Add buffer
              divisions: totalDuration.inSeconds > 0 ? totalDuration.inSeconds : 1,
              labels: RangeLabels(
                _formatDuration(Duration(seconds: currentRange.start.toInt())),
                _formatDuration(Duration(seconds: currentRange.end.toInt())),
              ),
              onChanged: onRangeChanged,
            ),

            // Requirement 4: Loop Toggle
            SwitchListTile(
              title: const Text("Loop Snippet"),
              value: isLooping,
              onChanged: onLoopChanged,
            ),
            
            const Divider(),
            ElevatedButton.icon(
              onPressed: onPlayPressed,
              icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
              label: Text(isPlaying ? "Pause" : "Play Snippet"),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50), // Bigger button
              ),
            ),
          ],
        ),
      ),
    );
  }
}