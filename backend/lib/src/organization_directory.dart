import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:postgres/postgres.dart';

import 'errors.dart';

class OrganizationDirectory {
  OrganizationDirectory(this._database, {http.Client? client})
    : _client = client ?? http.Client();

  static const _defaultQueries = [
    'refuge animal',
    'protection animale',
    'association animaux',
    'chenil',
  ];

  final Pool _database;
  final http.Client _client;

  Future<Map<String, Object?>> search({
    String query = '',
    required int page,
  }) async {
    final cleanQuery = query.trim();
    if (cleanQuery.length > 100) {
      throw const ApiException(400, 'La recherche est trop longue.');
    }
    final queries = cleanQuery.isEmpty ? _defaultQueries : [cleanQuery];
    final responses = await Future.wait(
      queries.map((term) => _searchTerm(term, page)),
    );
    final unique = <String, Map<String, Object?>>{};
    var hasMore = false;
    for (final response in responses) {
      hasMore = hasMore || response.hasMore;
      for (final organization in response.organizations) {
        unique.putIfAbsent(
          organization['siren']! as String,
          () => organization,
        );
      }
    }

    final organizations = unique.values.toList(growable: false);
    await _cache(organizations);
    return {
      'organizations': organizations,
      'hasMore': hasMore,
      'source': 'API Recherche d’entreprises (data.gouv.fr)',
    };
  }

  Future<({List<Map<String, Object?>> organizations, bool hasMore})>
  _searchTerm(String query, int page) async {
    final uri = Uri.https('recherche-entreprises.api.gouv.fr', '/search', {
      'q': query,
      'per_page': '25',
      'page': '$page',
    });
    late final http.Response response;
    try {
      response = await _client.get(uri).timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const ApiException(
        504,
        'L’annuaire public met trop de temps à répondre.',
      );
    } on http.ClientException {
      throw const ApiException(
        502,
        'L’annuaire public est momentanément inaccessible.',
      );
    }
    if (response.statusCode != 200) {
      throw ApiException(
        502,
        'L’annuaire public a répondu avec le statut ${response.statusCode}.',
      );
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const ApiException(502, 'Réponse invalide de l’annuaire public.');
    }
    if (decoded is! Map<String, dynamic> ||
        decoded['results'] is! List<dynamic>) {
      throw const ApiException(502, 'Réponse invalide de l’annuaire public.');
    }
    final organizations = <Map<String, Object?>>[];
    for (final item in decoded['results'] as List<dynamic>) {
      if (item is! Map<String, dynamic> || item['etat_administratif'] != 'A') {
        continue;
      }
      final siren = item['siren']?.toString() ?? '';
      if (!RegExp(r'^\d{9}$').hasMatch(siren)) continue;
      final headquarters = item['siege'] is Map<String, dynamic>
          ? item['siege'] as Map<String, dynamic>
          : const <String, dynamic>{};
      final complements = item['complements'] is Map<String, dynamic>
          ? item['complements'] as Map<String, dynamic>
          : const <String, dynamic>{};
      organizations.add({
        'siren': siren,
        'name': item['nom_complet']?.toString() ?? 'Structure sans nom',
        'address': headquarters['adresse']?.toString() ?? '',
        'city': headquarters['libelle_commune']?.toString() ?? '',
        'postalCode': headquarters['code_postal']?.toString() ?? '',
        'isAssociation': complements['est_association'] == true,
        'officialRecordUrl':
            'https://annuaire-entreprises.data.gouv.fr/entreprise/$siren',
      });
    }
    final totalPages = decoded['total_pages'];
    return (
      organizations: organizations,
      hasMore: totalPages is num && totalPages > page,
    );
  }

  Future<void> _cache(List<Map<String, Object?>> organizations) async {
    if (organizations.isEmpty) return;
    await _database.runTx((session) async {
      for (final organization in organizations) {
        await session.execute(
          'INSERT INTO organizations '
          '(siren, name, address, city, postal_code, is_association, source_url, last_seen_at) '
          'VALUES (\$1, \$2, \$3, \$4, \$5, \$6, \$7, NOW()) '
          'ON CONFLICT (siren) DO UPDATE SET '
          'name = EXCLUDED.name, address = EXCLUDED.address, city = EXCLUDED.city, '
          'postal_code = EXCLUDED.postal_code, is_association = EXCLUDED.is_association, '
          'source_url = EXCLUDED.source_url, last_seen_at = NOW()',
          parameters: [
            organization['siren'],
            organization['name'],
            organization['address'],
            organization['city'],
            organization['postalCode'],
            organization['isAssociation'],
            organization['officialRecordUrl'],
          ],
        );
      }
    });
  }

  void close() => _client.close();
}
