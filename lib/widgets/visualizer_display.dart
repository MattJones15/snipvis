import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class VisualizerDisplay extends StatefulWidget {
  final bool isPlaying;
  const VisualizerDisplay({super.key, required this.isPlaying});

  @override
  // ignore: no_leading_underscores_for_local_identifiers
  State<VisualizerDisplay> createState() => _VisualizerDisplayState();
}

class _VisualizerDisplayState extends State<VisualizerDisplay> {
  List<double> bars = [];
  Timer? _timer;
  final Random _rng = Random();

  @override
  void initState() {
    super.initState();
    // Initialize 20 bars with zero height
    bars = List.generate(20, (_) => 0.0);
  }

  @override
  void didUpdateWidget(VisualizerDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && (_timer == null || !_timer!.isActive)) {
      _startAnimation();
    } else if (!widget.isPlaying) {
      _timer?.cancel();
      setState(() => bars = List.generate(20, (_) => 0.0)); // Reset bars
    }
  }

  void _startAnimation() {
    // Simulate audio data updates 30 times a second
    _timer = Timer.periodic(const Duration(milliseconds: 33), (_) {
      setState(() {
        // Generate random heights for a "retro" look
        bars = List.generate(20, (_) => _rng.nextDouble());
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      width: double.infinity,
      color: Colors.black,
      padding: const EdgeInsets.all(8.0),
      child: CustomPaint(
        painter: RetroBarPainter(bars),
      ),
    );
  }
}

// The artist that draws the bars
class RetroBarPainter extends CustomPainter {
  final List<double> heights;
  RetroBarPainter(this.heights);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.greenAccent;
    final barWidth = size.width / heights.length;

    for (int i = 0; i < heights.length; i++) {
      final barHeight = heights[i] * size.height;
      // Draw from bottom up, with a small gap between bars
      canvas.drawRect(
        Rect.fromLTWH(i * barWidth, size.height - barHeight, barWidth - 2, barHeight),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}