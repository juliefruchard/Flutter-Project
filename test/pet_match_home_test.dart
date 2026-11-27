import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_project/donnees/pet_match_api.dart';
import 'package:flutter_project/pages/pet_match_home.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  testWidgets('opens the animals tab for an authenticated user', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final api = PetMatchApi(
      baseUrl: 'http://example.test',
      client: MockClient((request) async {
        final body = switch (request.url.path) {
          '/api/animals' => {'animals': <Object>[]},
          '/api/me/favorites' => {'animalIds': <String>[]},
          _ => throw StateError('Unexpected request: ${request.url}'),
        };
        return http.Response(jsonEncode(body), 200);
      }),
    );
    addTearDown(api.close);

    await tester.pumpWidget(
      MaterialApp(
        home: PetMatchHome(
          api: api,
          user: AdopterAccount(
            id: 'adopter-1',
            name: 'Camille',
            email: 'camille@example.test',
            questionnaire: const AdoptionQuestionnaire(
              housingType: 'appartement',
              hasGarden: false,
              childrenAtHome: false,
              otherAnimals: '',
              hoursAlone: 2,
              desiredSpecies: ['peu importe'],
              experience: '',
              privacyConsent: true,
            ),
          ),
          onSignOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Les profils d’animaux.'), findsOneWidget);
  });
}
