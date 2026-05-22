import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:loyaltycustomer/pages/home/home_page.dart';
import 'package:loyaltycustomer/services/api_service.dart';

class MockApiService extends Mock implements ApiService {}

void main() {
  late MockApiService mockApiService;
  const deviceId = 'test-device';

  setUp(() {
    mockApiService = MockApiService();
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: HomePage(deviceId: deviceId, apiService: mockApiService),
    );
  }

  testWidgets('Shows CircularProgressIndicator while loading', (
    WidgetTester tester,
  ) async {
    when(() => mockApiService.get(any())).thenAnswer(
      (_) async => Future.delayed(const Duration(milliseconds: 500), () => []),
    );

    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
  });

  testWidgets('Shows Welcome header and empty state when no programs joined', (
    WidgetTester tester,
  ) async {
    // Mock customer call
    when(() => mockApiService.get('/api/v1/customer/$deviceId')).thenAnswer(
      (_) async => {
        'data': {
          'id': 1,
          'name': 'John Doe',
          'device_id': deviceId,
          'points': 150,
        },
      },
    );
    // Mock programs call
    when(
      () => mockApiService.get('/api/v1/loyalty_programs/$deviceId'),
    ).thenAnswer((_) async => []);

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('John Doe'), findsOneWidget);
    expect(find.text('150 pts'), findsOneWidget);
    expect(find.text('No loyalty programs joined yet.'), findsOneWidget);
  });

  testWidgets('Shows list of loyalty programs when data is returned', (
    WidgetTester tester,
  ) async {
    final mockPrograms = [
      {
        'id': 1,
        'name': 'Coffee Rewards',
        'description': 'Buy 10 get 1 free',
        'points_per_dollar': 10,
        'joined_at': '2024-04-22T12:00:00Z',
      },
      {
        'id': 2,
        'name': 'Pizza Points',
        'description': 'Free topping at 50 pts',
        'points_per_dollar': 5,
        'joined_at': '2024-04-20T12:00:00Z',
      },
    ];

    // Mock customer call
    when(() => mockApiService.get('/api/v1/customer/$deviceId')).thenAnswer(
      (_) async => {
        'data': {
          'id': 1,
          'name': 'John Doe',
          'device_id': deviceId,
          'points': 150,
        },
      },
    );
    // Mock programs call
    when(
      () => mockApiService.get('/api/v1/loyalty_programs/$deviceId'),
    ).thenAnswer((_) async => mockPrograms);

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('John Doe'), findsOneWidget);
    expect(find.text('Coffee Rewards'), findsOneWidget);
    expect(find.text('Buy 10 get 1 free'), findsOneWidget);
    expect(find.text('Pizza Points'), findsOneWidget);
    expect(find.byType(Card), findsNWidgets(2));
  });

  testWidgets('Accepts flat customer payloads from the API', (
    WidgetTester tester,
  ) async {
    when(() => mockApiService.get('/api/v1/customer/$deviceId')).thenAnswer(
      (_) async => {
        'id': 1,
        'name': 'John Doe',
        'device_id': deviceId,
        'points': 150,
      },
    );
    when(
      () => mockApiService.get('/api/v1/loyalty_programs/$deviceId'),
    ).thenAnswer((_) async => []);

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('John Doe'), findsOneWidget);
    expect(find.text('150 pts'), findsOneWidget);
    expect(find.text('No loyalty programs joined yet.'), findsOneWidget);
  });

  testWidgets('Shows error message when API fails', (
    WidgetTester tester,
  ) async {
    when(() => mockApiService.get(any())).thenThrow(Exception('Network error'));

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Error: Exception: Network error'),
      findsOneWidget,
    );
  });
}
