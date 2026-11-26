import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_project/donnees/pet_match_api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('loads persisted favorite animal IDs from the API', () async {
    final api = PetMatchApi(
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/me/favorites');
        return httpResponse({
          'animalIds': ['vic', 'pixel', 'vic'],
        });
      }),
      storage: const FlutterSecureStorage(),
      baseUrl: 'http://example.test',
    );
    addTearDown(api.close);

    expect(await api.fetchFavoriteIds(), {'vic', 'pixel'});
  });

  test('adds and removes a favorite using the expected API routes', () async {
    final requests = <String>[];
    final api = PetMatchApi(
      client: MockClient((request) async {
        requests.add('${request.method} ${request.url.path}');
        if (request.method == 'POST') {
          expect(jsonDecode(request.body), {'animalId': 'vic'});
        }
        return http.Response('', 204);
      }),
      storage: const FlutterSecureStorage(),
      baseUrl: 'http://example.test',
    );
    addTearDown(api.close);

    await api.setFavorite('vic', isFavorite: true);
    await api.setFavorite('vic', isFavorite: false);

    expect(requests, [
      'POST /api/me/favorites',
      'DELETE /api/me/favorites/vic',
    ]);
  });

  test('rejects a malformed favorite list response', () async {
    final api = PetMatchApi(
      client: MockClient(
        (_) async => httpResponse({
          'animalIds': ['vic', 12],
        }),
      ),
      storage: const FlutterSecureStorage(),
      baseUrl: 'http://example.test',
    );
    addTearDown(api.close);

    expect(api.fetchFavoriteIds(), throwsFormatException);
  });
}

http.Response httpResponse(Map<String, Object> body) =>
    http.Response(jsonEncode(body), 200);
