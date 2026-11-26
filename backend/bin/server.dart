import 'dart:io';

import 'package:petmatch_backend/src/organization_directory.dart';
import 'package:petmatch_backend/src/app.dart';
import 'package:postgres/postgres.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

Future<void> main() async {
  final databaseUrl =
      Platform.environment['DATABASE_URL'] ??
      'postgresql://petmatch:petmatch_dev@localhost:5432/petmatch?sslmode=disable';
  final host = Platform.environment['API_HOST'] ?? '0.0.0.0';
  final port = int.tryParse(Platform.environment['API_PORT'] ?? '8080');
  if (port == null || port < 1 || port > 65535) {
    throw StateError('API_PORT doit être compris entre 1 et 65535.');
  }
  final allowedOrigins = (Platform.environment['ALLOWED_ORIGINS'] ?? '*')
      .split(',')
      .map((origin) => origin.trim())
      .where((origin) => origin.isNotEmpty)
      .toList(growable: false);

  final database = Pool.withUrl(databaseUrl);
  await database.execute('SELECT 1');
  final directory = OrganizationDirectory(database);
  final api = PetMatchApi(
    database,
    allowedOrigins: allowedOrigins,
    directory: directory,
  );
  final server = await shelf_io.serve(api.handler, host, port);
  // ignore: avoid_print
  print(
    'Pet’Match API disponible sur http://${server.address.host}:${server.port}',
  );

  await Future.any([
    ProcessSignal.sigint.watch().first,
    ProcessSignal.sigterm.watch().first,
  ]);
  await server.close(force: true);
  directory.close();
  await database.close();
}
