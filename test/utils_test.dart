import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:loyaltycustomer/utils.dart';
import 'package:loyaltycustomer/services/api_service.dart';

// [ADDED] Mock implementations for the new architecture
class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

class MockApiService extends Mock implements ApiService {}

void main() {
  late MockFlutterSecureStorage mockStorage;
  late MockApiService mockApiService;

  setUp(() {
    mockStorage = MockFlutterSecureStorage();
    mockApiService = MockApiService();
  });

  group('maybeGenerateDeviceID', () {
    test('returns existing deviceId if present', () async {
      when(
        () => mockStorage.read(key: 'deviceId'),
      ).thenAnswer((_) async => 'existing-id');

      final result = await maybeGenerateDeviceID(storage: mockStorage);

      expect(result, 'existing-id');
      verify(() => mockStorage.read(key: 'deviceId')).called(1);
      verifyNever(
        () => mockStorage.write(
          key: 'deviceId',
          value: any(named: 'value'),
        ),
      );
    });

    test('generates and saves new deviceId if not present', () async {
      when(
        () => mockStorage.read(key: 'deviceId'),
      ).thenAnswer((_) async => null);
      when(
        () => mockStorage.write(
          key: 'deviceId',
          value: any(named: 'value'),
        ),
      ).thenAnswer((_) async => Future.value());

      final result = await maybeGenerateDeviceID(storage: mockStorage);

      expect(result, isNotNull);
      expect(result.length, greaterThan(0));
      verify(() => mockStorage.read(key: 'deviceId')).called(1);
      verify(() => mockStorage.write(key: 'deviceId', value: result)).called(1);
    });
  });

  group('maybeGetUserName', () {
    test('returns userName if present', () async {
      when(
        () => mockStorage.read(key: 'userName'),
      ).thenAnswer((_) async => 'John Doe');

      final result = await maybeGetUserName(storage: mockStorage);

      expect(result, 'John Doe');
    });

    test('returns empty string if userName not present', () async {
      when(
        () => mockStorage.read(key: 'userName'),
      ).thenAnswer((_) async => null);

      final result = await maybeGetUserName(storage: mockStorage);

      expect(result, '');
    });
  });

  group('maybeUpdateDeviceToken', () {
    test('sends POST request with correct parameters', () async {
      final deviceId = 'test-device';
      final token = 'test-token';

      // [FIXED] Mocking ApiService.post
      when(
        () => mockApiService.post(any(), any()),
      ).thenAnswer((_) async => null);

      await maybeUpdateDeviceToken(deviceId, token, apiService: mockApiService);

      // [FIXED] Verify using ApiService path and body
      verify(
        () => mockApiService.post('/api/v1/device-token', {
          "device_id": deviceId,
          "device_token": token,
        }),
      ).called(1);
    });
  });
}
