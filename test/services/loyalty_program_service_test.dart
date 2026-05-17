import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:loyaltycustomer/services/loyalty_program_service.dart';
import 'package:loyaltycustomer/services/api_service.dart';
import 'package:loyaltycustomer/models/loyalty_program.dart';

class MockApiService extends Mock implements ApiService {}

void main() {
  late LoyaltyProgramService service;
  late MockApiService mockApiService;

  setUp(() {
    mockApiService = MockApiService();
    service = LoyaltyProgramService(mockApiService);
  });

  group('LoyaltyProgramService', () {
    const testDeviceId = 'device-123';
    const testProgramId = 'program-456';

    test('fetchLoyaltyPrograms returns list of LoyaltyProgram on success', () async {
      final mockData = [
        {
          'id': 1,
          'name': 'Test Program',
          'description': 'A test program',
          'points_per_dollar': 5,
          'joined_at': '2024-04-22T12:00:00Z'
        }
      ];

      when(() => mockApiService.get(any())).thenAnswer((_) async => mockData);

      final result = await service.fetchLoyaltyPrograms(testDeviceId);

      expect(result, isA<List<LoyaltyProgram>>());
      expect(result.length, 1);
      expect(result.first.id, 1);
      expect(result.first.name, 'Test Program');
      verify(() => mockApiService.get('/api/v1/loyalty_programs/$testDeviceId')).called(1);
    });

    test('fetchLoyaltyPrograms returns empty list if data is not a list', () async {
      when(() => mockApiService.get(any())).thenAnswer((_) async => {'error': 'none'});

      final result = await service.fetchLoyaltyPrograms(testDeviceId);

      expect(result, isEmpty);
    });

    test('joinProgram calls post with correct parameters', () async {
      when(() => mockApiService.post(any(), any())).thenAnswer((_) async => {});

      await service.joinProgram(testDeviceId, testProgramId);

      verify(() => mockApiService.post('/api/v1/join', {
            "join": {
              "device_id": testDeviceId,
              "loyalty_program_id": testProgramId,
            },
          })).called(1);
    });
  });
}
