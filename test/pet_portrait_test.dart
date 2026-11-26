import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_project/donnees/pet_profile.dart';
import 'package:flutter_project/fonctionnalites/accueil/pet_portrait.dart';

void main() {
  const shelter = AdoptionShelter(
    id: 'demo-shelter',
    name: 'Refuge de démonstration',
    city: 'Lyon',
    rating: 4.8,
    reviewCount: 12,
    staffNote: 'Accueil sur rendez-vous.',
    responseTime: 'Sous 24 h',
  );

  testWidgets('draws an offline portrait when a demo photo is unavailable', (
    tester,
  ) async {
    const profile = PetProfile(
      id: 'coco',
      name: 'Coco',
      breed: 'Lapin nain',
      age: '1 an',
      distanceKm: 7,
      kind: PetKind.rabbit,
      photo: '',
      description: 'Lapin de démonstration.',
      traits: ['Curieuse'],
      shelter: shelter,
      temperament: 'Calme.',
      history: 'Recueillie.',
      healthNotes: 'Suivi fictif.',
      compatibility: ['Enclos spacieux'],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: SizedBox(
          width: 300,
          height: 300,
          child: PetPortrait(profile: profile),
        ),
      ),
    );

    expect(find.byType(PetPortrait), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
