import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netscan/app.dart';
import 'package:netscan/core/providers/scan_provider.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('App title smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ScanProvider()),
        ],
        child: const NetScanApp(),
      ),
    );

    // Verify that our app title is present.
    expect(find.text('NetScan'), findsOneWidget);
    expect(find.byIcon(Icons.radar), findsOneWidget);
  });
}
