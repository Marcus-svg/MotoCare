import 'package:flutter/foundation.dart';

import '../../core/result.dart';
import '../../core/session_controller.dart';

/// Estado e regras da cena de Login/Cadastro (sem dependência de BuildContext).
class LoginViewModel extends ChangeNotifier {
  LoginViewModel({required this.session}) {
    session.addListener(_onSessionChanged);
  }

  final SessionController session;
  bool _register = false;
  String? _validationError;

  bool get isRegister => _register;
  bool get isBusy => session.busy;
  String? get errorMessage => _validationError ?? session.error;

  void _onSessionChanged() => notifyListeners();

  void toggleMode() {
    _register = !_register;
    _validationError = null;
    session.error = null;
    notifyListeners();
  }

  void prepareDemoMode() {
    _register = false;
    _validationError = null;
    session.error = null;
    notifyListeners();
  }

  Future<Result<void>> submit({
    required String email,
    required String password,
    String name = '',
  }) async {
    _validationError = null;
    if (_register && name.trim().length < 2) {
      _validationError = 'Informe seu nome.';
      notifyListeners();
      return Failure(_validationError!);
    }
    if (!email.contains('@')) {
      _validationError = 'Informe um e-mail válido.';
      notifyListeners();
      return Failure(_validationError!);
    }
    if (password.length < 6) {
      _validationError = 'A senha precisa de pelo menos 6 caracteres.';
      notifyListeners();
      return Failure(_validationError!);
    }
    notifyListeners();

    final ok = await session.login(
      emailValue: email,
      password: password,
      registrationName: _register ? name : null,
    );
    if (ok) return const Success(null);
    return Failure(session.error ?? 'Falha na autenticação.');
  }

  @override
  void dispose() {
    session.removeListener(_onSessionChanged);
    super.dispose();
  }
}
