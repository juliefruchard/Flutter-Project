import 'dart:convert';
import 'dart:math';

import 'package:bcrypt/bcrypt.dart';
import 'package:crypto/crypto.dart';
import 'package:postgres/postgres.dart';

import 'errors.dart';

class AuthService {
  AuthService(this._database);

  final Pool _database;
  static const _sessionDuration = Duration(days: 30);

  Future<Map<String, Object?>> register(Map<String, dynamic> body) async {
    final name = _string(body, 'name', minLength: 2, maxLength: 100);
    final email = _string(body, 'email', maxLength: 254).toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      throw const ApiException(400, 'Adresse e-mail invalide.');
    }

    final password = _string(body, 'password', minLength: 10, maxLength: 72);
    if (utf8.encode(password).length > 72) {
      throw const ApiException(400, 'Le mot de passe est trop long.');
    }
    final questionnaire = AdoptionQuestionnaire.fromJson(body['questionnaire']);
    final passwordHash = BCrypt.hashpw(
      password,
      BCrypt.gensalt(logRounds: 12, secureRandom: Random.secure()),
    );

    return _database.runTx((session) async {
      final users = await session.execute(
        'INSERT INTO app_users (full_name, email, password_hash) '
        'VALUES (\$1, \$2, \$3) '
        'ON CONFLICT (email) DO NOTHING '
        'RETURNING id::text, full_name, email',
        parameters: [name, email, passwordHash],
      );
      if (users.isEmpty) {
        throw const ApiException(
          409,
          'Cette adresse e-mail est déjà utilisée.',
        );
      }
      final user = users.first.toColumnMap();
      await session.execute(
        'INSERT INTO adoption_questionnaires '
        '(user_id, housing_type, has_garden, children_at_home, other_animals, '
        'hours_alone, desired_species, experience, privacy_consent_at) '
        'VALUES (\$1::uuid, \$2, \$3, \$4, \$5, \$6, \$7::jsonb, \$8, NOW())',
        parameters: [
          user['id'],
          questionnaire.housingType,
          questionnaire.hasGarden,
          questionnaire.childrenAtHome,
          questionnaire.otherAnimals,
          questionnaire.hoursAlone,
          jsonEncode(questionnaire.desiredSpecies),
          questionnaire.experience,
        ],
      );
      final token = _newToken();
      final expiresAt = DateTime.now().toUtc().add(_sessionDuration);
      await session.execute(
        'INSERT INTO auth_sessions (token_hash, user_id, expires_at) '
        'VALUES (\$1, \$2::uuid, \$3)',
        parameters: [_tokenHash(token), user['id'], expiresAt],
      );
      return {
        'token': token,
        'expiresAt': expiresAt.toIso8601String(),
        'user': {
          'id': user['id'],
          'name': user['full_name'],
          'email': user['email'],
          'questionnaire': questionnaire.toJson(),
        },
      };
    });
  }

  Future<Map<String, Object?>> login(Map<String, dynamic> body) async {
    final email = _string(body, 'email', maxLength: 254).toLowerCase();
    final password = _string(body, 'password', maxLength: 72);
    final result = await _database.execute(
      'SELECT id::text, password_hash FROM app_users WHERE email = \$1',
      parameters: [email],
    );
    if (result.isEmpty ||
        !BCrypt.checkpw(password, result.first[1] as String)) {
      throw const ApiException(401, 'E-mail ou mot de passe incorrect.');
    }

    final userId = result.first[0] as String;
    final token = _newToken();
    final expiresAt = DateTime.now().toUtc().add(_sessionDuration);
    await _database.execute(
      'INSERT INTO auth_sessions (token_hash, user_id, expires_at) '
      'VALUES (\$1, \$2::uuid, \$3)',
      parameters: [_tokenHash(token), userId, expiresAt],
    );
    return {
      'token': token,
      'expiresAt': expiresAt.toIso8601String(),
      'user': await currentUser(token),
    };
  }

  Future<Map<String, Object?>> currentUser(String token) async {
    final result = await _database.execute(
      'SELECT u.id::text, u.full_name, u.email, q.housing_type, q.has_garden, '
      'q.children_at_home, q.other_animals, q.hours_alone, q.desired_species, '
      'q.experience, q.privacy_consent_at IS NOT NULL AS privacy_consent '
      'FROM auth_sessions s '
      'JOIN app_users u ON u.id = s.user_id '
      'JOIN adoption_questionnaires q ON q.user_id = u.id '
      'WHERE s.token_hash = \$1 AND s.expires_at > NOW()',
      parameters: [_tokenHash(token)],
    );
    if (result.isEmpty) {
      throw const ApiException(401, 'Session invalide ou expirée.');
    }
    final user = result.first.toColumnMap();
    return {
      'id': user['id'],
      'name': user['full_name'],
      'email': user['email'],
      'questionnaire': {
        'housingType': user['housing_type'],
        'hasGarden': user['has_garden'],
        'childrenAtHome': user['children_at_home'],
        'otherAnimals': user['other_animals'],
        'hoursAlone': user['hours_alone'],
        'desiredSpecies': _jsonList(user['desired_species']),
        'experience': user['experience'],
        'privacyConsent': user['privacy_consent'],
      },
    };
  }

  Future<void> logout(String token) async {
    await _database.execute(
      'DELETE FROM auth_sessions WHERE token_hash = \$1',
      parameters: [_tokenHash(token)],
    );
  }

  static String? bearerToken(Map<String, String> headers) {
    final header = headers['authorization'];
    if (header == null || !header.startsWith('Bearer ')) return null;
    final token = header.substring(7).trim();
    return token.isEmpty ? null : token;
  }

  static String _newToken() {
    final random = Random.secure();
    return base64Url
        .encode(List<int>.generate(32, (_) => random.nextInt(256)))
        .replaceAll('=', '');
  }

  static String _tokenHash(String token) =>
      sha256.convert(utf8.encode(token)).toString();

  static String _string(
    Map<String, dynamic> body,
    String key, {
    int minLength = 1,
    required int maxLength,
  }) {
    final value = body[key];
    if (value is! String) {
      throw ApiException(400, 'Le champ "$key" est obligatoire.');
    }
    final clean = value.trim();
    if (clean.length < minLength || clean.length > maxLength) {
      throw ApiException(400, 'Le champ "$key" est invalide.');
    }
    return clean;
  }

  static List<String> _jsonList(Object? value) {
    final decoded = value is String ? jsonDecode(value) : value;
    if (decoded is! List) return const [];
    return decoded.whereType<String>().toList(growable: false);
  }
}

class AdoptionQuestionnaire {
  const AdoptionQuestionnaire({
    required this.housingType,
    required this.hasGarden,
    required this.childrenAtHome,
    required this.otherAnimals,
    required this.hoursAlone,
    required this.desiredSpecies,
    required this.experience,
    required this.privacyConsent,
  });

  final String housingType;
  final bool hasGarden;
  final bool childrenAtHome;
  final String otherAnimals;
  final int hoursAlone;
  final List<String> desiredSpecies;
  final String experience;
  final bool privacyConsent;

  factory AdoptionQuestionnaire.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const ApiException(400, 'Le questionnaire est obligatoire.');
    }
    final housingType = value['housingType'];
    final hasGarden = value['hasGarden'];
    final childrenAtHome = value['childrenAtHome'];
    final otherAnimals = value['otherAnimals'];
    final hoursAlone = value['hoursAlone'];
    final desiredSpecies = value['desiredSpecies'];
    final experience = value['experience'];
    final privacyConsent = value['privacyConsent'];

    if (housingType is! String ||
        !const {'appartement', 'maison', 'autre'}.contains(housingType)) {
      throw const ApiException(400, 'Type de logement invalide.');
    }
    if (hasGarden is! bool || childrenAtHome is! bool) {
      throw const ApiException(400, 'Réponse de questionnaire invalide.');
    }
    if (otherAnimals is! String || otherAnimals.length > 500) {
      throw const ApiException(
        400,
        'La réponse sur les autres animaux est invalide.',
      );
    }
    if (hoursAlone is! int || hoursAlone < 0 || hoursAlone > 16) {
      throw const ApiException(400, 'Le nombre d’heures seul est invalide.');
    }
    if (desiredSpecies is! List ||
        desiredSpecies.isEmpty ||
        desiredSpecies.any(
          (item) =>
              item is! String ||
              !const {
                'chien',
                'chat',
                'lapin',
                'rongeur',
                'peu importe',
              }.contains(item),
        )) {
      throw const ApiException(400, 'Choisis au moins une espèce.');
    }
    if (experience is! String || experience.length > 1000) {
      throw const ApiException(
        400,
        'La réponse sur l’expérience est invalide.',
      );
    }
    if (privacyConsent != true) {
      throw const ApiException(
        400,
        'Le consentement à l’enregistrement est requis.',
      );
    }
    return AdoptionQuestionnaire(
      housingType: housingType,
      hasGarden: hasGarden,
      childrenAtHome: childrenAtHome,
      otherAnimals: otherAnimals.trim(),
      hoursAlone: hoursAlone,
      desiredSpecies: desiredSpecies.cast<String>().toSet().toList(),
      experience: experience.trim(),
      privacyConsent: privacyConsent,
    );
  }

  Map<String, Object> toJson() => {
    'housingType': housingType,
    'hasGarden': hasGarden,
    'childrenAtHome': childrenAtHome,
    'otherAnimals': otherAnimals,
    'hoursAlone': hoursAlone,
    'desiredSpecies': desiredSpecies,
    'experience': experience,
    'privacyConsent': privacyConsent,
  };
}
