import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loyaltycustomer/pages/points/rewards.dart';
import 'package:loyaltycustomer/services/api_service.dart';
import 'package:mocktail/mocktail.dart';

class MockApiService extends Mock implements ApiService {}

void main() {
  late MockApiService mockApiService;
  const deviceId = 'device-123';

  setUp(() {
    mockApiService = MockApiService();
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: RewardsPage(deviceId: deviceId, apiService: mockApiService),
    );
  }

  testWidgets('shows loading indicator while rewards load', (tester) async {
    when(() => mockApiService.get('/api/v1/rewards/$deviceId')).thenAnswer(
      (_) async => Future.delayed(const Duration(milliseconds: 500), () => []),
    );

    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
  });

  testWidgets('shows empty state when no rewards are available', (
    tester,
  ) async {
    when(
      () => mockApiService.get('/api/v1/rewards/$deviceId'),
    ).thenAnswer((_) async => []);

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    expect(find.text('no rewards'), findsOneWidget);
  });

  testWidgets('renders rewards and toggles qr visibility', (tester) async {
    when(() => mockApiService.get('/api/v1/rewards/$deviceId')).thenAnswer(
      (_) async => [
        {
          'id': 1,
          'name': 'Free Burrito',
          'description': 'Redeem for a free burrito',
          'points_required': 100,
        },
      ],
    );

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    expect(find.text('Free Burrito'), findsOneWidget);
    expect(find.text('100 pts'), findsOneWidget);
    expect(find.text('Redeem for a free burrito'), findsOneWidget);
    expect(find.text('Show QR'), findsOneWidget);
    expect(find.text('Hide QR'), findsNothing);

    await tester.tap(find.text('Show QR'));
    await tester.pumpAndSettle();

    expect(find.text('Hide QR'), findsOneWidget);

    await tester.tap(find.text('Hide QR'));
    await tester.pumpAndSettle();

    expect(find.text('Show QR'), findsOneWidget);
  });

  testWidgets('shows error state when rewards request fails', (tester) async {
    when(
      () => mockApiService.get('/api/v1/rewards/$deviceId'),
    ).thenThrow(Exception('Network error'));

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Error: Exception: Network error'),
      findsOneWidget,
    );
  });
}
