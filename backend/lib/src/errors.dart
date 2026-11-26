import 'dart:convert';

import 'package:shelf/shelf.dart';

class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;
}

Response jsonResponse(
  Object? value, {
  int statusCode = 200,
  Map<String, Object> headers = const {},
}) => Response(
  statusCode,
  body: jsonEncode(value),
  headers: {'content-type': 'application/json; charset=utf-8', ...headers},
);

Future<Map<String, dynamic>> readJsonObject(Request request) async {
  if ((request.contentLength ?? 0) > 65536) {
    throw const ApiException(413, 'La requête est trop volumineuse.');
  }
  try {
    final decoded = jsonDecode(await request.readAsString());
    if (decoded is Map<String, dynamic>) return decoded;
  } on FormatException {
    throw const ApiException(400, 'Le corps JSON est invalide.');
  }
  throw const ApiException(400, 'Un objet JSON est attendu.');
}

Middleware errorMiddleware() =>
    (innerHandler) => (request) async {
      try {
        return await innerHandler(request);
      } on ApiException catch (error) {
        return jsonResponse({
          'error': error.message,
        }, statusCode: error.statusCode);
      } catch (error, stackTrace) {
        // Keep details in server logs; never return database errors to clients.
        // ignore: avoid_print
        print('API error: $error\n$stackTrace');
        return jsonResponse({
          'error': 'Une erreur interne est survenue.',
        }, statusCode: 500);
      }
    };

Middleware corsMiddleware(List<String> allowedOrigins) =>
    (innerHandler) => (request) async {
      final origin = request.headers['origin'];
      final allowOrigin = origin == null
          ? '*'
          : allowedOrigins.contains('*') || allowedOrigins.contains(origin)
          ? origin
          : null;
      final headers = <String, Object>{
        'access-control-allow-headers': 'authorization, content-type',
        'access-control-allow-methods': 'GET, POST, DELETE, OPTIONS',
        'vary': 'Origin',
      };
      if (allowOrigin != null) {
        headers['access-control-allow-origin'] = allowOrigin;
      }
      if (request.method == 'OPTIONS') {
        return Response(204, headers: headers);
      }
      final response = await innerHandler(request);
      return response.change(headers: {...response.headers, ...headers});
    };
