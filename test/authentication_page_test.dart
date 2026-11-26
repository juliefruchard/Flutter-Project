import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_project/donnees/pet_match_api.dart';
import 'package:flutter_project/pages/authentication_page.dart';

void main() {
  testWidgets('asks the user to choose before showing an authentication form', (
    tester,
  ) async {
    final api = PetMatchApi(baseUrl: 'http://localhost:8080');
    addTearDown(api.close);

    await tester.pumpWidget(
      MaterialApp(
        home: AuthenticationPage(api: api, onAuthenticated: (_) {}),
      ),
    );

    expect(find.text('Se connecter'), findsOneWidget);
    expect(find.text('Créer un compte'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);

    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Questionnaire d’adoption'), findsNothing);
  });

  testWidgets('opens the registration form when the user chooses to register', (
    tester,
  ) async {
    final api = PetMatchApi(baseUrl: 'http://localhost:8080');
    addTearDown(api.close);

    await tester.pumpWidget(
      MaterialApp(
        home: AuthenticationPage(api: api, onAuthenticated: (_) {}),
      ),
    );

    await tester.tap(find.text('Créer un compte'));
    await tester.pumpAndSettle();

    expect(find.text('Questionnaire d’adoption'), findsOneWidget);
    expect(find.text('Créer mon compte'), findsOneWidget);
  });
}
