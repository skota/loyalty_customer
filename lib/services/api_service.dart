import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:loyaltycustomer/constants.dart';

// [ADDED] Base API Service to centralize network logic and JSON handling
class ApiService {
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Uri _buildUri(String path) => Uri.parse('$serverUrl$path');

  // [ADDED] Centralized header management with situational authorization
  Map<String, String> _getHeaders(String path, {String? contentType}) {
    final headers = <String, String>{};
    if (contentType != null) {
      headers['Content-Type'] = contentType;
    }
    if (path.contains('/api/v1')) {
      headers['authorization'] = 'Bearer secret123';
    }
    return headers;
  }

  Future<dynamic> get(String path) async {
    try {
      final response = await _client.get(
        _buildUri(path),
        headers: _getHeaders(path),
      );
      return _handleResponse(response);
    } catch (e) {
      debugPrint('Error during GET request to $path: $e');
      rethrow;
    }
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    try {
      final response = await _client.post(
        _buildUri(path),
        headers: _getHeaders(path, contentType: 'application/json'),
        body: jsonEncode(body),
      );
      return _handleResponse(response);
    } catch (e) {
      debugPrint('Error during POST request to $path: $e');
      rethrow;
    }
  }

  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    } else {
      debugPrint('API Error: ${response.statusCode} - ${response.body}');
      throw Exception('Failed request: ${response.statusCode}');
    }
  }
}
