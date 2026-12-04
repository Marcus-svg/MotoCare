import 'package:flutter/widgets.dart';

import '../../catalog/popular_motorcycles.dart';
import '../../core/garage_controller.dart';
import '../../core/pro_repository.dart';
import '../../models/motorcycle.dart';
import 'motorcycle_detail_view.dart';
import 'motorcycle_detail_view_model.dart';
import 'motorcycle_form_view.dart';
import 'motorcycle_form_view_model.dart';

/// Factory das cenas de motocicleta (formulário e ficha de detalhes).
abstract final class MotorcycleFactory {
  static Widget makeForm({
    required GarageController garage,
    Motorcycle? bike,
    PopularMotorcycle? preset,
  }) {
    final viewModel = MotorcycleFormViewModel(
      garage: garage,
      bike: bike,
      preset: preset,
    );
    return MotorcycleFormView(viewModel: viewModel, ownsViewModel: true);
  }

  static Widget makeDetail({
    required GarageController garage,
    required String bikeId,
  }) {
    final viewModel = MotorcycleDetailViewModel(
      garage: garage,
      repo: ProRepository(garage.repo.api),
      bikeId: bikeId,
    );
    return MotorcycleDetailView(viewModel: viewModel, ownsViewModel: true);
  }
}
