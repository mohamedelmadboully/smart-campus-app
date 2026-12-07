import 'dart:convert';
import 'dart:async';

import 'package:http/http.dart' as http;

import '../errors/exceptions.dart';

class ApiClient {
  final http.Client _client;
  final Duration timeout;

  ApiClient({http.Client? client, this.timeout = const Duration(seconds: 15)})
    : _client = client ?? http.Client();

  Future<dynamic> get(String url) async {
    try {
      final response = await _client
          .get(Uri.parse(url), headers: const {'Accept': 'application/json'})
          .timeout(timeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          'The campus service returned status ${response.statusCode}.',
          statusCode: response.statusCode,
        );
      }

      if (response.body.isEmpty) {
        throw const ApiException(
          'The campus service returned an empty response.',
        );
      }

      try {
        return jsonDecode(response.body);
      } on FormatException {
        throw const ApiException('The campus service returned malformed data.');
      }
    } on ApiException {
      rethrow;
    } on http.ClientException {
      throw const ApiException(
        'Unable to connect. Check your internet connection and try again.',
      );
    } on TimeoutException {
      throw const ApiException(
        'The campus service timed out. Check your connection and try again.',
      );
    } catch (_) {
      throw const ApiException(
        'A network error occurred. Check your connection and try again.',
      );
    }
  }

  void close() => _client.close();
}
