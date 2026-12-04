import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:motocare/core/api_client.dart';
import 'package:motocare/core/auth_storage.dart';
import 'package:motocare/core/session_controller.dart';

class _MemoryAuthStorage extends AuthStorage {
  _MemoryAuthStorage([this._token]);
  String? _token;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> saveToken(String token) async => _token = token;

  @override
  Future<void> clear() async => _token = null;
}

void main() {
  test('sessão é encerrada automaticamente ao receber HTTP 401', () async {
    var calls = 0;
    final mock = MockClient((request) async {
      calls++;
      if (request.url.path == '/me' && calls == 1) {
        return http.Response(
          jsonEncode({'id': 'u1', 'name': 'Piloto', 'email': 'p@teste.com'}),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response(
        jsonEncode({
          'error': {'code': 'unauthorized', 'message': 'Sessão inválida'},
        }),
        401,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final storage = _MemoryAuthStorage('tok_valido');
    final api = ApiClient(client: mock);
    final session = SessionController(api, storage: storage);

    await session.initialize();
    expect(session.authenticated, isTrue);

    await expectLater(api.get('/motorcycles'), throwsA(isA<ApiException>()));
    await Future<void>.delayed(Duration.zero);

    expect(session.authenticated, isFalse);
    expect(api.token, isNull);
    expect(await storage.readToken(), isNull);
    expect(session.error, isNotNull);

    session.dispose();
    api.dispose();
  });
}
