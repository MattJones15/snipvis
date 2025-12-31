import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:snipvisualizer/main.dart';

void main() {
  testWidgets('SnipVisualizer loads and displays UI', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SnipVisualizerHome(),
    ));

    // Verify that app title is displayed
    expect(find.text('SnipVisualizer'), findsOneWidget);
    
    // Verify no file is loaded initially
    expect(find.text('No track loaded.'), findsOneWidget);
    
    // Verify import button is present
    expect(find.byIcon(Icons.add), findsWidgets);
  });
}
