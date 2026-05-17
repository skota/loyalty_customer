import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:loyaltycustomer/services/api_service.dart';

class MockHttpClient extends Mock implements http.Client {}

void main() {
  late ApiService apiService;
  late MockHttpClient mockClient;

  setUp(() {
    mockClient = MockHttpClient();
    apiService = ApiService(client: mockClient);
    registerFallbackValue(Uri());
  });

  group('ApiService', () {
    const testPath = '/api/v1/test';
    
    test('get returns decoded JSON on success (200)', () async {
      final mockResponse = {'key': 'value'};
      when(() => mockClient.get(any(), headers: any(named: 'headers')))
          .thenAnswer((_) async => http.Response(jsonEncode(mockResponse), 200));

      final result = await apiService.get(testPath);

      expect(result, mockResponse);
      verify(() => mockClient.get(any(), headers: any(named: 'headers'))).called(1);
    });

    test('post sends JSON body and returns decoded JSON on success (201)', () async {
      final body = {'name': 'test'};
      final mockResponse = {'id': 1};
      
      when(() => mockClient.post(any(), headers: any(named: 'headers'), body: any(named: 'body')))
          .thenAnswer((_) async => http.Response(jsonEncode(mockResponse), 201));

      final result = await apiService.post(testPath, body);

      expect(result, mockResponse);
      verify(() => mockClient.post(
            any(),
            headers: any(named: 'headers'),
            body: jsonEncode(body),
          )).called(1);
    });

    test('throws Exception on non-200 response', () async {
      when(() => mockClient.get(any(), headers: any(named: 'headers')))
          .thenAnswer((_) async => http.Response('Not Found', 404));

      expect(() => apiService.get(testPath), throwsException);
    });

    test('handles empty response body gracefully', () async {
      when(() => mockClient.get(any(), headers: any(named: 'headers')))
          .thenAnswer((_) async => http.Response('', 204));

      final result = await apiService.get(testPath);

      expect(result, isNull);
    });
  });
}
