import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:loyaltycustomer/pages/qr/result.dart';
import 'package:loyaltycustomer/services/api_service.dart';

class MockApiService extends Mock implements ApiService {}

void main() {
  late MockApiService mockApiService;

  setUp(() {
    mockApiService = MockApiService();
  });

  testWidgets('ResultsPage displays correctly and handles join action', (WidgetTester tester) async {
    const testProgramId = '123';
    const testDeviceId = 'device-456';

    when(() => mockApiService.post(any(), any())).thenAnswer((_) async => {});

    // Create a simple GoRouter for testing navigation
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => ResultsPage(
            loyaltyProgramId: testProgramId,
            deviceId: testDeviceId,
            apiService: mockApiService,
          ),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const Scaffold(body: Text('Home')),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
      ),
    );

    // Verify UI elements
    expect(find.text('Join Loyalty Program'), findsOneWidget);
    expect(find.textContaining(testProgramId), findsOneWidget);

    // Tap the join button
    await tester.tap(find.text('Confirm & Join'));
    await tester.pumpAndSettle();

    // Verify API call was made
    verify(() => mockApiService.post('/api/v1/join', any())).called(1);
  });

  testWidgets('ResultsPage cancel button pops the route', (WidgetTester tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => ElevatedButton(
            onPressed: () => context.push('/result'),
            child: const Text('Go to Result'),
          ),
        ),
        GoRoute(
          path: '/result',
          builder: (context, state) => const ResultsPage(
            loyaltyProgramId: '123',
            deviceId: 'abc',
          ),
        ),
      ],
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    // Navigate to Result
    await tester.tap(find.text('Go to Result'));
    await tester.pumpAndSettle();
    expect(find.text('Cancel'), findsOneWidget);

    // Tap Cancel
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // Verify we are back
    expect(find.text('Go to Result'), findsOneWidget);
  });
}
