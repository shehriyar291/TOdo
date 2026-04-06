import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/app_constants.dart';

class ApiService {
  String _baseUrl;

  ApiService({String? baseUrl}) : _baseUrl = baseUrl ?? AppConstants.baseUrl;

  String get baseUrl => _baseUrl;

  set baseUrl(String url) {
    _baseUrl = url;
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Uri _buildUri(String path, {Map<String, String>? queryParams}) {
    final uri = Uri.parse('$_baseUrl$path');
    if (queryParams != null && queryParams.isNotEmpty) {
      final filtered = Map<String, String>.fromEntries(
        queryParams.entries.where((e) => e.value.isNotEmpty),
      );
      return uri.replace(queryParameters: filtered);
    }
    return uri;
  }

  dynamic _decode(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    }
    _handleError(response);
  }

  Never _handleError(http.Response response) {
    String message;
    try {
      final body = jsonDecode(response.body);
      message = body['message']?.toString() ?? body['error']?.toString() ?? 'Unknown error';
    } catch (_) {
      message = 'Server error (${response.statusCode})';
    }
    throw ApiException(message, response.statusCode);
  }

  Future<dynamic> get(String path, {Map<String, String>? queryParams}) async {
    try {
      final response = await http
          .get(_buildUri(path, queryParams: queryParams), headers: _headers)
          .timeout(const Duration(seconds: 15));
      return _decode(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to connect to server: $e', 0);
    }
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    try {
      final response = await http
          .post(_buildUri(path), headers: _headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: 15));
      return _decode(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to connect to server: $e', 0);
    }
  }

  Future<dynamic> put(String path, Map<String, dynamic> body) async {
    try {
      final response = await http
          .put(_buildUri(path), headers: _headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: 15));
      return _decode(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to connect to server: $e', 0);
    }
  }

  Future<dynamic> delete(String path) async {
    try {
      final response = await http
          .delete(_buildUri(path), headers: _headers)
          .timeout(const Duration(seconds: 15));
      return _decode(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to connect to server: $e', 0);
    }
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;

  const ApiException(this.message, this.statusCode);

  @override
  String toString() => 'ApiException($statusCode): $message';
}
