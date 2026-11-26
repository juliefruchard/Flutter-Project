enum PetKind { dog, cat, rabbit, rodent, other }

class PetProfile {
  const PetProfile({
    required this.id,
    required this.name,
    required this.breed,
    required this.age,
    required this.distanceKm,
    required this.kind,
    required this.photo,
    required this.description,
    required this.traits,
    required this.shelter,
    required this.temperament,
    required this.history,
    required this.healthNotes,
    required this.compatibility,
  });

  final String id;
  final String name;
  final String breed;
  final String age;
  final int distanceKm;
  final PetKind kind;
  final String photo;
  final String description;
  final List<String> traits;
  final AdoptionShelter shelter;
  final String temperament;
  final String history;
  final String healthNotes;
  final List<String> compatibility;

  factory PetProfile.fromJson(Map<String, dynamic> json) {
    final kind = switch (json['kind']) {
      'dog' => PetKind.dog,
      'cat' => PetKind.cat,
      'rabbit' => PetKind.rabbit,
      'rodent' => PetKind.rodent,
      _ => PetKind.other,
    };
    final shelterJson = json['shelter'];
    if (shelterJson is! Map<String, dynamic>) {
      throw const FormatException('Le refuge du profil est invalide.');
    }
    return PetProfile(
      id: _string(json, 'id'),
      name: _string(json, 'name'),
      breed: _string(json, 'breed'),
      age: _string(json, 'age'),
      distanceKm: _integer(json, 'distanceKm'),
      kind: kind,
      photo: _string(json, 'photo'),
      description: _string(json, 'description'),
      traits: _stringList(json['traits']),
      shelter: AdoptionShelter.fromJson(shelterJson),
      temperament: _string(json, 'temperament'),
      history: _string(json, 'history'),
      healthNotes: _string(json, 'healthNotes'),
      compatibility: _stringList(json['compatibility']),
    );
  }

  static String _string(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is String) return value;
    throw FormatException('Le champ "$key" du profil est invalide.');
  }

  static int _integer(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is int) return value;
    throw FormatException('Le champ "$key" du profil est invalide.');
  }

  static List<String> _stringList(Object? value) {
    if (value is! List || value.any((item) => item is! String)) {
      throw const FormatException('Une liste de textes est attendue.');
    }
    return value.cast<String>();
  }
}

class AdoptionShelter {
  const AdoptionShelter({
    required this.id,
    required this.name,
    required this.city,
    required this.rating,
    required this.reviewCount,
    required this.staffNote,
    required this.responseTime,
  });

  final String id;
  final String name;
  final String city;
  final double rating;
  final int reviewCount;
  final String staffNote;
  final String responseTime;

  factory AdoptionShelter.fromJson(Map<String, dynamic> json) {
    final rating = json['rating'];
    final reviewCount = json['reviewCount'];
    if (rating is! num || reviewCount is! int) {
      throw const FormatException('Les informations du refuge sont invalides.');
    }
    return AdoptionShelter(
      id: _string(json, 'id'),
      name: _string(json, 'name'),
      city: _string(json, 'city'),
      rating: rating.toDouble(),
      reviewCount: reviewCount,
      staffNote: _string(json, 'staffNote'),
      responseTime: _string(json, 'responseTime'),
    );
  }

  static String _string(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is String) return value;
    throw FormatException('Le champ "$key" du refuge est invalide.');
  }
}
