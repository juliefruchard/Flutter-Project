import 'dart:convert';

import 'package:postgres/postgres.dart';

class AnimalRepository {
  AnimalRepository(this._database);

  final Pool _database;

  Future<Map<String, Object?>> list({
    String? species,
    String? search,
    required int limit,
    required int offset,
  }) async {
    final normalizedSpecies = species?.trim().toLowerCase();
    final normalizedSearch = search?.trim().toLowerCase();
    final searchTerm = normalizedSearch == null || normalizedSearch.isEmpty
        ? null
        : '%$normalizedSearch%';
    final count = await _database.execute(
      'SELECT COUNT(*)::int AS total FROM animals '
      'WHERE adoption_status = \'à adopter\' '
      'AND (\$1::text IS NULL OR species = \$1) '
      'AND (\$2::text IS NULL OR LOWER(name || \' \' || breed || \' \' || temperament) LIKE \$2)',
      parameters: [normalizedSpecies, searchTerm],
    );
    final rows = await _database.execute(
      'SELECT a.*, s.id AS shelter_id, s.name AS shelter_name, '
      's.city AS shelter_city, s.rating AS shelter_rating, '
      's.review_count AS shelter_review_count, s.staff_note AS shelter_staff_note, '
      's.response_time AS shelter_response_time '
      'FROM animals a JOIN shelters s ON s.id = a.shelter_id '
      'WHERE a.adoption_status = \'à adopter\' '
      'AND (\$1::text IS NULL OR a.species = \$1) '
      'AND (\$2::text IS NULL OR LOWER(a.name || \' \' || a.breed || \' \' || a.temperament) LIKE \$2) '
      'ORDER BY a.arrival_date DESC, a.name '
      'LIMIT \$3 OFFSET \$4',
      parameters: [normalizedSpecies, searchTerm, limit, offset],
    );
    return {
      'total': count.first[0],
      'limit': limit,
      'offset': offset,
      'animals': rows.map((row) => _toJson(row.toColumnMap())).toList(),
    };
  }

  Map<String, Object?> _toJson(Map<String, dynamic> row) {
    final ageMonths = row['age_months'] as int;
    return {
      'id': row['id'],
      'name': row['name'],
      'species': row['species'],
      'kind': switch (row['species']) {
        'chien' => 'dog',
        'chat' => 'cat',
        'lapin' => 'rabbit',
        'rongeur' => 'rodent',
        _ => 'other',
      },
      'breed': row['breed'],
      'age': _ageLabel(ageMonths),
      'ageMonths': ageMonths,
      'sex': row['sex'],
      'size': row['size_category'],
      'color': row['color'],
      'weightKg': row['weight_kg'] == null
          ? null
          : _number(row['weight_kg']).toDouble(),
      'distanceKm': row['distance_km'],
      'arrivalDate': (row['arrival_date'] as DateTime).toIso8601String(),
      'status': row['adoption_status'],
      'sterilized': row['sterilized'],
      'vaccinated': row['vaccinated'],
      'identified': row['identified'],
      'description': row['history'],
      'traits': _jsonList(row['traits']),
      'temperament': row['temperament'],
      'history': row['history'],
      'healthNotes': row['health_notes'],
      'specialNeeds': row['special_needs'],
      'goodWithChildren': row['good_with_children'],
      'goodWithDogs': row['good_with_dogs'],
      'goodWithCats': row['good_with_cats'],
      'compatibility': _jsonList(row['compatibility']),
      'photo': row['photo_asset'],
      'shelter': {
        'id': row['shelter_id'],
        'name': row['shelter_name'],
        'city': row['shelter_city'],
        'rating': _number(row['shelter_rating']).toDouble(),
        'reviewCount': row['shelter_review_count'],
        'staffNote': row['shelter_staff_note'],
        'responseTime': row['shelter_response_time'],
      },
    };
  }

  static String _ageLabel(int months) {
    final years = months ~/ 12;
    final remainingMonths = months % 12;
    if (years == 0) return '$months mois';
    if (remainingMonths == 0) return '$years ${years == 1 ? 'an' : 'ans'}';
    return '$years ${years == 1 ? 'an' : 'ans'} et $remainingMonths mois';
  }

  static List<Object?> _jsonList(Object? value) {
    final decoded = value is String ? jsonDecode(value) : value;
    return decoded is List ? decoded.cast<Object?>() : const [];
  }

  static num _number(Object? value) {
    if (value is num) return value;
    if (value is String) return num.parse(value);
    throw const FormatException('Valeur numérique invalide dans la base.');
  }
}
