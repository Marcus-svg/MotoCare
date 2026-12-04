import 'package:flutter/foundation.dart';
import 'api_client.dart';
import 'auth_storage.dart';

class SessionController extends ChangeNotifier {
  SessionController(this.api, {AuthStorage? storage}) : _storage = storage ?? const AuthStorage() {
    api.onUnauthorized = () {
      if (!initializing) {
        expired();
      }
    };
  }
  final ApiClient api;
  final AuthStorage _storage;

  bool initializing = true;
  bool busy = false;
  String? name;
  String? email;
  String? error;
  bool get authenticated => api.token != null && name != null;

  Future<void> initialize() async {
    try {
      final existing = await _storage.readToken();
      if (existing != null && existing.isNotEmpty) {
        api.token = existing;
        final me = await api.get('/me') as Map;
        name = me['name'] as String;
        email = me['email'] as String;
      }
    } catch (_) {
      api.token = null;
      name = null;
      email = null;
      await _storage.clear().catchError((Object _) {});
    } finally {
      initializing = false;
      notifyListeners();
    }
  }

  Future<bool> login({required String emailValue, required String password, String? registrationName}) async {
    if (busy) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      final register = registrationName != null;
      final result = await api.post(register ? '/auth/register' : '/auth/login', {
        'email': emailValue.trim(), 'password': password,
        if (register) 'name': registrationName.trim(),
      }) as Map;
      final newToken = result['token'] as String;
      await _storage.saveToken(newToken);
      api.token = newToken;
      final user = result['user'] as Map;
      name = user['name'] as String;
      email = user['email'] as String;
      return true;
    } catch (e) {
      error = e is ApiException ? e.message : 'Não foi possível salvar a autenticação. Verifique o dispositivo.';
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      await api.post('/auth/logout');
    } catch (_) {
      // Mesmo sem conexão, o dispositivo deve encerrar a sessão local.
    }
    api.token = null;
    name = null;
    email = null;
    error = null;
    await _storage.clear();
    notifyListeners();
  }

  Future<void> expired() async {
    api.token = null;
    name = null;
    email = null;
    error = 'Sessão expirada. Faça login novamente.';
    await _storage.clear().catchError((Object _) {});
    notifyListeners();
  }
}
