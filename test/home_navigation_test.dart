import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_project/fonctionnalites/accueil/home_navigation.dart';

void main() {
  testWidgets('shows all catalog species and selects the requested filter', (
    tester,
  ) async {
    var selectedKind = 'Tous';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AnimalFilterRow(
            selectedKind: selectedKind,
            radiusKm: 25,
            counts: const {
              'Ma sélection': 9,
              'Tous': 19,
              'Chiens': 7,
              'Chats': 8,
              'Lapins': 2,
              'Rongeurs': 2,
              'Autres': 0,
            },
            onKindSelected: (kind) => selectedKind = kind,
            onFilters: () {},
          ),
        ),
      ),
    );

    expect(find.text('Ma sélection  9'), findsOneWidget);
    expect(find.text('Lapins  2'), findsOneWidget);
    expect(find.text('Rongeurs  2'), findsOneWidget);
    await tester.tap(find.text('Lapins  2'));

    expect(selectedKind, 'Lapins');
  });
}
