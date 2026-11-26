import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'pet_profile.dart';

class PetMatchApi {
  PetMatchApi({
    http.Client? client,
    FlutterSecureStorage? storage,
    String? baseUrl,
  }) : _client = client ?? http.Client(),
       _storage = storage ?? const FlutterSecureStorage(),
       baseUrl = baseUrl ?? _defaultBaseUrl;

  static const _tokenKey = 'petmatch_session_token';
  static const _configuredBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get _defaultBaseUrl {
    if (_configuredBaseUrl.isNotEmpty) return _configuredBaseUrl;
    return defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:8080'
        : 'http://localhost:8080';
  }

  static String get defaultBaseUrl => _defaultBaseUrl;

  final http.Client _client;
  final FlutterSecureStorage _storage;
  final String baseUrl;
  String? _token;

  Future<PetMatchSession?> restoreSession() async {
    final savedToken = await _storage.read(key: _tokenKey);
    if (savedToken == null) return null;
    _token = savedToken;
    try {
      final user = await currentUser();
      return PetMatchSession(token: savedToken, user: user);
    } on PetMatchApiException catch (error) {
      if (error.statusCode == 401) {
        await clearSession();
      }
      rethrow;
    }
  }

  Future<PetMatchSession> register({
    required String name,
    required String email,
    required String password,
    required AdoptionQuestionnaire questionnaire,
  }) async {
    final response = await _request(
      'POST',
      '/api/auth/register',
      body: {
        'name': name,
        'email': email,
        'password': password,
        'questionnaire': questionnaire.toJson(),
      },
      authenticated: false,
    );
    return _saveSession(response);
  }

  Future<PetMatchSession> login({
    required String email,
    required String password,
  }) async {
    final response = await _request(
      'POST',
      '/api/auth/login',
      body: {'email': email, 'password': password},
      authenticated: false,
    );
    return _saveSession(response);
  }

  Future<AdopterAccount> currentUser() async {
    final response = await _request('GET', '/api/me');
    return AdopterAccount.fromJson(response);
  }

  Future<List<PetProfile>> fetchAnimals() async {
    final response = await _request('GET', '/api/animals?limit=50');
    final results = response['animals'];
    if (results is! List) {
      throw const FormatException('La liste des animaux est invalide.');
    }
    return results
        .whereType<Map<String, dynamic>>()
        .map(PetProfile.fromJson)
        .toList(growable: false);
  }

  Future<Set<String>> fetchFavoriteIds() async {
    final response = await _request('GET', '/api/me/favorites');
    final animalIds = response['animalIds'];
    if (animalIds is! List || animalIds.any((id) => id is! String)) {
      throw const FormatException('La liste des favoris est invalide.');
    }
    return animalIds.cast<String>().toSet();
  }

  Future<void> setFavorite(String animalId, {required bool isFavorite}) async {
    final encodedId = Uri.encodeComponent(animalId);
    if (isFavorite) {
      await _request('POST', '/api/me/favorites', body: {'animalId': animalId});
    } else {
      await _request('DELETE', '/api/me/favorites/$encodedId');
    }
  }

  Future<void> logout() async {
    try {
      await _request('POST', '/api/auth/logout');
    } finally {
      await clearSession();
    }
  }

  Future<void> clearSession() async {
    _token = null;
    await _storage.delete(key: _tokenKey);
  }

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String> queryParameters = const {},
  }) => _request('GET', path, queryParameters: queryParameters);

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, String> queryParameters = const {},
    Map<String, Object?>? body,
    bool authenticated = true,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
    );
    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) headers['Content-Type'] = 'application/json';
    final token = _token;
    if (authenticated && token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    late final http.Response response;
    try {
      response = switch (method) {
        'GET' =>
          await _client
              .get(uri, headers: headers)
              .timeout(const Duration(seconds: 20)),
        'POST' =>
          await _client
              .post(uri, headers: headers, body: jsonEncode(body))
              .timeout(const Duration(seconds: 20)),
        'DELETE' =>
          await _client
              .delete(uri, headers: headers)
              .timeout(const Duration(seconds: 20)),
        _ => throw StateError('Méthode HTTP non prise en charge : $method'),
      };
    } on TimeoutException {
      throw const PetMatchApiException(
        null,
        'Le serveur ne répond pas. Vérifie que le backend est démarré.',
      );
    } on http.ClientException {
      throw const PetMatchApiException(
        null,
        'Impossible de joindre le serveur. Vérifie ta connexion et son adresse.',
      );
    }

    dynamic decoded;
    try {
      decoded = response.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(response.body);
    } on FormatException {
      throw const PetMatchApiException(
        null,
        'Réponse JSON invalide du serveur.',
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map<String, dynamic>
          ? decoded['error']?.toString()
          : null;
      throw PetMatchApiException(
        response.statusCode,
        message ?? 'La requête a échoué (${response.statusCode}).',
      );
    }
    if (decoded is Map<String, dynamic>) return decoded;
    throw const PetMatchApiException(null, 'Réponse inattendue du serveur.');
  }

  Future<PetMatchSession> _saveSession(Map<String, dynamic> response) async {
    final token = response['token'];
    final user = response['user'];
    if (token is! String || user is! Map<String, dynamic>) {
      throw const FormatException('Réponse de connexion invalide.');
    }
    _token = token;
    await _storage.write(key: _tokenKey, value: token);
    return PetMatchSession(token: token, user: AdopterAccount.fromJson(user));
  }

  void close() => _client.close();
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
      throw const FormatException('Questionnaire de profil invalide.');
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
        hasGarden is! bool ||
        childrenAtHome is! bool ||
        otherAnimals is! String ||
        hoursAlone is! int ||
        desiredSpecies is! List ||
        desiredSpecies.any((item) => item is! String) ||
        experience is! String ||
        privacyConsent is! bool) {
      throw const FormatException('Questionnaire de profil incomplet.');
    }
    return AdoptionQuestionnaire(
      housingType: housingType,
      hasGarden: hasGarden,
      childrenAtHome: childrenAtHome,
      otherAnimals: otherAnimals,
      hoursAlone: hoursAlone,
      desiredSpecies: desiredSpecies.cast<String>(),
      experience: experience,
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

class AdopterAccount {
  const AdopterAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.questionnaire,
  });

  final String id;
  final String name;
  final String email;
  final AdoptionQuestionnaire questionnaire;

  factory AdopterAccount.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final email = json['email'];
    if (id is! String || name is! String || email is! String) {
      throw const FormatException('Informations de compte invalides.');
    }
    return AdopterAccount(
      id: id,
      name: name,
      email: email,
      questionnaire: AdoptionQuestionnaire.fromJson(json['questionnaire']),
    );
  }
}

class PetMatchSession {
  const PetMatchSession({required this.token, required this.user});

  final String token;
  final AdopterAccount user;
}

class PetMatchApiException implements Exception {
  const PetMatchApiException(this.statusCode, this.message);

  final int? statusCode;
  final String message;

  @override
  String toString() => message;
}
