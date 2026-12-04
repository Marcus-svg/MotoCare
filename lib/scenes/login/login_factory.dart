import 'package:flutter/widgets.dart';

import '../../core/session_controller.dart';
import 'login_view.dart';
import 'login_view_model.dart';

/// Monta a cena de login injetando o ViewModel.
abstract final class LoginFactory {
  static Widget make({required SessionController session, Key? key}) {
    final viewModel = LoginViewModel(session: session);
    return LoginView(key: key, viewModel: viewModel, ownsViewModel: true);
  }
}
