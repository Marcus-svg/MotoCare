import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  static const _configuredUrl = String.fromEnvironment('API_BASE_URL');
  static String get baseUrl {
    if (_configuredUrl.isNotEmpty) return _configuredUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  final http.Client _client;
  String? token;
  void Function()? onUnauthorized;

  Future<dynamic> get(String path) => _send('GET', path);
  Future<dynamic> post(String path, [Map<String, dynamic>? data]) => _send('POST', path, data);
  Future<dynamic> put(String path, Map<String, dynamic> data) => _send('PUT', path, data);
  Future<dynamic> delete(String path) => _send('DELETE', path);

  Future<dynamic> _send(String method, String path, [Map<String, dynamic>? data]) async {
    try {
      final request = http.Request(method, Uri.parse('$baseUrl$path'));
      request.headers['Accept'] = 'application/json';
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
      if (data != null) {
        request.headers['Content-Type'] = 'application/json; charset=utf-8';
        request.body = jsonEncode(data);
      }
      final streamed = await _client.send(request).timeout(const Duration(seconds: 12));
      final response = await http.Response.fromStream(streamed).timeout(const Duration(seconds: 12));
      if (response.statusCode == 204) return null;
      if (response.statusCode == 401 && token != null && path != '/auth/logout') {
        onUnauthorized?.call();
      }
      dynamic decoded;
      try {
        decoded = jsonDecode(utf8.decode(response.bodyBytes));
      } on FormatException {
        throw ApiException('O servidor retornou uma resposta inválida.', statusCode: response.statusCode);
      }
      if (response.statusCode >= 200 && response.statusCode < 300) return decoded;
      final error = decoded is Map ? decoded['error'] : null;
      var message = error is Map ? error['message']?.toString() : null;
      if (error is Map && error['fields'] is Map) {
        final fields = error['fields'] as Map;
        if (fields.isNotEmpty) message = fields.values.first.toString();
      }
      throw ApiException(message ?? 'Erro HTTP ${response.statusCode}', statusCode: response.statusCode);
    } on TimeoutException {
      throw const ApiException('O servidor demorou para responder.');
    } on http.ClientException {
      throw const ApiException('Sem conexão com a API. Inicie o servidor MotoCare.');
    }
  }

  void dispose() => _client.close();
}
