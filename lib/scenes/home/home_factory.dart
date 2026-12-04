import 'package:flutter/widgets.dart';

import '../../core/garage_controller.dart';
import '../../core/garage_repository.dart';
import '../../core/pro_repository.dart';
import '../../core/session_controller.dart';
import 'home_coordinator.dart';
import 'home_view.dart';
import 'home_view_model.dart';

/// Monta a cena principal (Home) injetando ViewModel e Coordinator.
abstract final class HomeFactory {
  static Widget make({required SessionController session, Key? key}) {
    final garage = GarageController(GarageRepository(session.api));
    final proRepo = ProRepository(session.api);
    final viewModel = HomeViewModel(
      session: session,
      garage: garage,
      proRepo: proRepo,
    );
    return HomeView(
      key: key,
      viewModel: viewModel,
      coordinator: const DefaultHomeCoordinator(),
      ownsViewModel: true,
    );
  }
}
