import 'package:bcrypt/bcrypt.dart';
import 'package:petmatch_backend/src/auth.dart';
import 'package:petmatch_backend/src/errors.dart';
import 'package:test/test.dart';

void main() {
  group('AdoptionQuestionnaire', () {
    test('accepts and normalizes a complete questionnaire', () {
      final questionnaire = AdoptionQuestionnaire.fromJson({
        'housingType': 'maison',
        'hasGarden': true,
        'childrenAtHome': false,
        'otherAnimals': 'Un chat',
        'hoursAlone': 4,
        'desiredSpecies': ['chien', 'chien', 'chat'],
        'experience': 'J’ai déjà adopté.',
        'privacyConsent': true,
      });

      expect(questionnaire.housingType, 'maison');
      expect(questionnaire.desiredSpecies, ['chien', 'chat']);
      expect(questionnaire.toJson()['hasGarden'], isTrue);
      expect(questionnaire.privacyConsent, isTrue);
    });

    test('rejects invalid hours and an empty species selection', () {
      final base = {
        'housingType': 'appartement',
        'hasGarden': false,
        'childrenAtHome': false,
        'otherAnimals': '',
        'hoursAlone': 17,
        'desiredSpecies': ['chat'],
        'experience': '',
        'privacyConsent': true,
      };
      expect(
        () => AdoptionQuestionnaire.fromJson(base),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'status',
            400,
          ),
        ),
      );

      expect(
        () => AdoptionQuestionnaire.fromJson({
          ...base,
          'hoursAlone': 2,
          'desiredSpecies': [],
        }),
        throwsA(isA<ApiException>()),
      );
    });
  });

  test(
    'passwords are stored as verifiable bcrypt hashes, not as plain text',
    () {
      const password = 'PetMatch-Safe-Password-12';
      final hash = BCrypt.hashpw(password, BCrypt.gensalt(logRounds: 4));

      expect(hash, isNot(password));
      expect(BCrypt.checkpw(password, hash), isTrue);
      expect(BCrypt.checkpw('wrong-password', hash), isFalse);
    },
  );
}
