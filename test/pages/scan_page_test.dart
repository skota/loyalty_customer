import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loyaltycustomer/pages/qr/scan.dart';

void main() {
  testWidgets('ScanPage UI structure test', (WidgetTester tester) async {
    // We wrap in a Scaffold and MaterialApp to provide necessary context
    await tester.pumpWidget(
      const MaterialApp(
        home: ScanPage(),
      ),
    );

    // Verify AppBar title
    expect(find.text('Scan QR Code'), findsOneWidget);

    // Verify existence of instructional text
    expect(find.text('Align QR code inside the box'), findsOneWidget);

    // Verify Verify Button exists
    expect(find.text('Verify Now'), findsOneWidget);
    expect(find.byIcon(Icons.verified), findsOneWidget);
  });
}
