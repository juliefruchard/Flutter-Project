import 'package:postgres/postgres.dart';

import 'errors.dart';

class FavoriteRepository {
  FavoriteRepository(this._database);

  final Pool _database;

  Future<List<String>> listForUser(String userId) async {
    final rows = await _database.execute(
      'SELECT animal_id FROM user_favorites '
      'WHERE user_id = \$1::uuid ORDER BY created_at DESC, animal_id',
      parameters: [userId],
    );
    return rows.map((row) => row[0] as String).toList(growable: false);
  }

  Future<void> add({required String userId, required String animalId}) async {
    await _database.runTx((session) async {
      final animal = await session.execute(
        'SELECT id FROM animals '
        'WHERE id = \$1 AND adoption_status = \'à adopter\'',
        parameters: [animalId],
      );
      if (animal.isEmpty) {
        throw const ApiException(404, 'Animal introuvable ou indisponible.');
      }
      await session.execute(
        'INSERT INTO user_favorites (user_id, animal_id) '
        'VALUES (\$1::uuid, \$2) ON CONFLICT (user_id, animal_id) DO NOTHING',
        parameters: [userId, animalId],
      );
    });
  }

  Future<void> remove({
    required String userId,
    required String animalId,
  }) async {
    await _database.execute(
      'DELETE FROM user_favorites WHERE user_id = \$1::uuid AND animal_id = \$2',
      parameters: [userId, animalId],
    );
  }
}
