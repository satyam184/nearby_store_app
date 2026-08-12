import 'dart:convert';

import 'package:http/http.dart' as http;

import 'dart:io';

import 'network_exception.dart';

class ApiClient {
  final http.Client _client;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  Future<dynamic> get(
    String url, {
    Map<String, String>? queryParameters,
  }) async {
    final uri = Uri.parse(url).replace(queryParameters: queryParameters);

    try {
      final response = await _client
          .get(uri, headers: {'Content-Type': 'application/json'})
          .timeout(const Duration(seconds: 15));

      return _handleResponse(response);
    } on SocketException {
      throw const NoInternetException();
    } on HttpException {
      throw const NoInternetException();
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw NetworkException(e.toString());
    }
  }

  Future<dynamic> post(String url, {Map<String, dynamic>? body}) async {
    final response = await _client.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: body == null ? null : jsonEncode(body),
    );

    return _handleResponse(response);
  }

  Future<dynamic> put(String url, {Map<String, dynamic>? body}) async {
    final response = await _client.put(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: body == null ? null : jsonEncode(body),
    );

    return _handleResponse(response);
  }

  Future<dynamic> patch(String url, {Map<String, dynamic>? body}) async {
    final response = await _client.patch(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: body == null ? null : jsonEncode(body),
    );

    return _handleResponse(response);
  }

  Future<dynamic> delete(String url) async {
    final response = await _client.delete(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
    );

    return _handleResponse(response);
  }

  dynamic _handleResponse(http.Response response) {
    dynamic data;

    if (response.body.isNotEmpty) {
      try {
        data = jsonDecode(response.body);
      } catch (_) {
        data = response.body;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    String message = 'Something went wrong';

    if (data is Map<String, dynamic>) {
      message = data['message']?.toString() ?? message;
    }

    throw ApiException(statusCode: response.statusCode, message: message);
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException({required this.statusCode, required this.message});

  @override
  String toString() => message;
}
