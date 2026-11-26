import 'package:petmatch_backend/src/errors.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  test('CORS preflight permits deleting a favorite', () async {
    final handler = Pipeline()
        .addMiddleware(corsMiddleware(['https://example.test']))
        .addHandler((_) async => Response.ok('ok'));

    final response = await handler(
      Request(
        'OPTIONS',
        Uri.parse('https://api.example.test/api/me/favorites/vic'),
        headers: {'origin': 'https://example.test'},
      ),
    );

    expect(response.statusCode, 204);
    expect(
      response.headers['access-control-allow-origin'],
      'https://example.test',
    );
    expect(
      response.headers['access-control-allow-methods'],
      contains('DELETE'),
    );
  });
}
