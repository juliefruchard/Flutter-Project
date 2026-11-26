import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_project/donnees/pet_match_api.dart';
import 'package:flutter_project/donnees/pet_profile.dart';

void main() {
  const shelter = {
    'id': 'refuge-test',
    'name': 'Refuge de démonstration',
    'city': 'Lyon',
    'rating': 4.8,
    'reviewCount': 12,
    'staffNote': 'Accueil sur rendez-vous.',
    'responseTime': 'Sous 24 h',
  };

  test('converts an API animal and its shelter into app models', () {
    final profile = PetProfile.fromJson({
      'id': 'coco',
      'name': 'Coco',
      'breed': 'Lapin nain',
      'age': '1 an',
      'distanceKm': 7,
      'kind': 'rabbit',
      'photo': 'assets/animals/vic.jpg',
      'description': 'Lapin de démonstration.',
      'traits': ['Curieuse', 'Sociable'],
      'temperament': 'Calme.',
      'history': 'Recueillie.',
      'healthNotes': 'Suivi à confirmer.',
      'compatibility': ['Enclos spacieux'],
      'shelter': shelter,
    });

    expect(profile.kind, PetKind.rabbit);
    expect(profile.name, 'Coco');
    expect(profile.shelter.name, 'Refuge de démonstration');
    expect(profile.compatibility, ['Enclos spacieux']);
  });

  test('rejects an API animal without its required shelter details', () {
    expect(
      () => PetProfile.fromJson({
        'id': 'coco',
        'name': 'Coco',
        'breed': 'Lapin nain',
        'age': '1 an',
        'distanceKm': 7,
        'kind': 'rabbit',
        'photo': 'assets/animals/vic.jpg',
        'description': 'Lapin de démonstration.',
        'traits': [],
        'temperament': 'Calme.',
        'history': 'Recueillie.',
        'healthNotes': 'Suivi à confirmer.',
        'compatibility': [],
      }),
      throwsFormatException,
    );
  });

  test(
    'loads the adopter account and saved questionnaire for the profile page',
    () {
      final account = AdopterAccount.fromJson({
        'id': '0c5d77e3-378f-46a1-82bb-43833a2a6036',
        'name': 'Camille Martin',
        'email': 'camille@example.test',
        'questionnaire': {
          'housingType': 'maison',
          'hasGarden': true,
          'childrenAtHome': false,
          'otherAnimals': '',
          'hoursAlone': 2,
          'desiredSpecies': ['chat'],
          'experience': '',
          'privacyConsent': true,
        },
      });

      expect(account.id, '0c5d77e3-378f-46a1-82bb-43833a2a6036');
      expect(account.questionnaire.housingType, 'maison');
      expect(account.questionnaire.desiredSpecies, ['chat']);
    },
  );
}
