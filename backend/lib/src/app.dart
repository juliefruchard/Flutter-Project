import 'package:postgres/postgres.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'animals.dart';
import 'auth.dart';
import 'errors.dart';
import 'favorites.dart';
import 'organization_directory.dart';

class PetMatchApi {
  PetMatchApi(
    this._database, {
    required this._allowedOrigins,
    required this._directory,
  }) : _auth = AuthService(_database),
       _animals = AnimalRepository(_database),
       _favorites = FavoriteRepository(_database);

  final Pool _database;
  final AuthService _auth;
  final AnimalRepository _animals;
  final FavoriteRepository _favorites;
  final OrganizationDirectory _directory;
  final List<String> _allowedOrigins;

  Handler get handler {
    final router = Router(
      notFoundHandler: (_) =>
          jsonResponse({'error': 'Route introuvable.'}, statusCode: 404),
    );
    router.get('/api/health', _health);
    router.post('/api/auth/register', _register);
    router.post('/api/auth/login', _login);
    router.get('/api/me', _currentUser);
    router.post('/api/auth/logout', _logout);
    router.get('/api/me/favorites', _listFavorites);
    router.post('/api/me/favorites', _addFavorite);
    router.delete('/api/me/favorites/<animalId>', _removeFavorite);
    router.get('/api/animals', _listAnimals);
    router.get('/api/organizations/search', _searchOrganizations);

    return Pipeline()
        .addMiddleware(errorMiddleware())
        .addMiddleware(corsMiddleware(_allowedOrigins))
        .addHandler(router.call);
  }

  Future<Response> _health(Request request) async {
    await _database.execute('SELECT 1');
    return jsonResponse({'status': 'ok'});
  }

  Future<Response> _register(Request request) async {
    final result = await _auth.register(await readJsonObject(request));
    return jsonResponse(result, statusCode: 201);
  }

  Future<Response> _login(Request request) async {
    final result = await _auth.login(await readJsonObject(request));
    return jsonResponse(result);
  }

  Future<Response> _currentUser(Request request) async {
    final token = _requireToken(request);
    return jsonResponse(await _auth.currentUser(token));
  }

  Future<Response> _logout(Request request) async {
    final token = _requireToken(request);
    await _auth.logout(token);
    return Response(204);
  }

  Future<Response> _listFavorites(Request request) async {
    final userId = await _authenticatedUserId(request);
    return jsonResponse({'animalIds': await _favorites.listForUser(userId)});
  }

  Future<Response> _addFavorite(Request request) async {
    final userId = await _authenticatedUserId(request);
    final body = await readJsonObject(request);
    final animalId = body['animalId'];
    if (animalId is! String ||
        animalId.trim().isEmpty ||
        animalId.length > 100) {
      throw const ApiException(400, 'Identifiant d’animal invalide.');
    }
    await _favorites.add(userId: userId, animalId: animalId.trim());
    return Response(204);
  }

  Future<Response> _removeFavorite(Request request) async {
    final userId = await _authenticatedUserId(request);
    final animalId = request.params['animalId'];
    if (animalId == null || animalId.isEmpty || animalId.length > 100) {
      throw const ApiException(400, 'Identifiant d’animal invalide.');
    }
    await _favorites.remove(userId: userId, animalId: animalId);
    return Response(204);
  }

  Future<Response> _listAnimals(Request request) async {
    final query = request.url.queryParameters;
    final species = query['species'];
    const speciesOptions = {'chien', 'chat', 'lapin', 'rongeur', 'autre'};
    if (species != null && !speciesOptions.contains(species)) {
      throw const ApiException(400, 'Espèce invalide.');
    }
    final search = query['q']?.trim();
    if (search != null && search.length > 100) {
      throw const ApiException(400, 'La recherche est trop longue.');
    }
    final limit = int.tryParse(query['limit'] ?? '50');
    final offset = int.tryParse(query['offset'] ?? '0');
    if (limit == null ||
        limit < 1 ||
        limit > 50 ||
        offset == null ||
        offset < 0) {
      throw const ApiException(400, 'Pagination invalide.');
    }
    return jsonResponse(
      await _animals.list(
        species: species,
        search: search,
        limit: limit,
        offset: offset,
      ),
    );
  }

  Future<Response> _searchOrganizations(Request request) async {
    final query = request.url.queryParameters['q'] ?? '';
    final page = int.tryParse(request.url.queryParameters['page'] ?? '1');
    if (page == null || page < 1 || page > 1000) {
      throw const ApiException(400, 'Numéro de page invalide.');
    }
    return jsonResponse(await _directory.search(query: query, page: page));
  }

  static String _requireToken(Request request) {
    final token = AuthService.bearerToken(request.headers);
    if (token == null) {
      throw const ApiException(401, 'Authentification requise.');
    }
    return token;
  }

  Future<String> _authenticatedUserId(Request request) async {
    final account = await _auth.currentUser(_requireToken(request));
    final userId = account['id'];
    if (userId is! String) {
      throw StateError('Le compte authentifié ne contient pas d’identifiant.');
    }
    return userId;
  }
}
