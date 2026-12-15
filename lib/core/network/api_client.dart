import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/token_storage.dart';
import 'api_exception.dart';

class ApiClient {
  // Builds the headers. Adds the token if we have one.
  Future<Map<String, String>> _headers(bool withToken) async {
    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (withToken) {
      final token = await TokenStorage.read();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Future<Map<String, dynamic>> post(
      String url, {
        Map<String, dynamic>? body,
        bool withToken = true,
      }) {
    return _send(() async => http.post(
      Uri.parse(url),
      headers: await _headers(withToken),
      body: jsonEncode(body ?? {}),
    ));
  }

  Future<Map<String, dynamic>> get(String url, {bool withToken = true}) {
    return _send(() async => http.get(
      Uri.parse(url),
      headers: await _headers(withToken),
    ));
  }

  // Sends a file (multipart request). Used for image uploads.
  Future<Map<String, dynamic>> postFile(
      String url, {
        required String fieldName, // the field name the backend expects
        required File file,
      }) {
    return _send(() async {
      final request = http.MultipartRequest('POST', Uri.parse(url));

      // Same headers as the other requests (includes the token)
      final headers = await _headers(true);
      headers.remove('Content-Type'); // multipart sets its own
      request.headers.addAll(headers);

      // Attach the image
      request.files.add(await http.MultipartFile.fromPath(fieldName, file.path));

      final streamed = await request.send();
      return http.Response.fromStream(streamed);
    });
  }

  // Runs the request and turns every problem into an ApiException
  Future<Map<String, dynamic>> _send(
      Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(const Duration(seconds: 15));

      // Shows the real server response in your debug console
      debugPrint('API ${response.statusCode}: ${response.body}');

      // Try to read the response as JSON
      Map<String, dynamic> body = {};
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          body = decoded;
        } else if (decoded is List) {
          body = {'data': decoded}; // API returned a plain list
        }
      } catch (_) {}

      // Success
      if (response.statusCode >= 200 && response.statusCode < 300) {
        // Some servers answer "OK" even when the request failed,
        // for example {"status": false, "message": "..."}.
        // In that case we show an error instead of success.
        if (body['status'] == false || body['success'] == false) {
          throw ApiException.fromResponse(response.statusCode, body);
        }
        return body;
      }

      // Server sent an error but no readable message
      if (body.isEmpty) {
        throw ApiException(
          'Server error (${response.statusCode}). Please try again.',
          statusCode: response.statusCode,
        );
      }

      // Server sent a message and/or field errors
      throw ApiException.fromResponse(response.statusCode, body);
    } on SocketException {
      throw const ApiException('No internet connection.');
    } on TimeoutException {
      throw const ApiException('Request timed out. Please try again.');
    }
  }
}
// Finds the list in {"data": [...]} or {"data": {"data": [...]}}
// Finds the list in the most common response shapes
List<dynamic> listFromResponse(Map<String, dynamic> body) {
  final data = body['data'];
  if (data is List) return data;
  if (data is Map) {
    if (data['data'] is List) return data['data'] as List;
    if (data['products'] is List) return data['products'] as List;
  }
  if (body['products'] is List) return body['products'] as List;
  if (body['categories'] is List) return body['categories'] as List;
  return [];
}
// Does the server have another page after this one?
bool hasMorePages(Map<String, dynamic> body, int page, int received) {
  // Laravel puts the info in the body, in body["data"], or in body["meta"]
  final sources = <Map>[body];
  final data = body['data'];
  final meta = body['meta'];
  if (data is Map) sources.add(data);
  if (meta is Map) sources.add(meta);

  for (final source in sources) {
    if (source.containsKey('next_page_url')) {
      return source['next_page_url'] != null;
    }
    if (source['last_page'] != null) {
      final lastPage = int.tryParse('${source['last_page']}') ?? page;
      return page < lastPage;
    }
  }

  // No pagination info found: keep going until a page comes back empty
  return received > 0;
}