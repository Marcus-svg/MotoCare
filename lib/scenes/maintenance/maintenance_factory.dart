import 'package:flutter/widgets.dart';

import '../../core/garage_controller.dart';
import '../../core/pro_repository.dart';
import '../../models/maintenance_record.dart';
import 'maintenance_form_view.dart';
import 'maintenance_form_view_model.dart';

/// Factory da cena de cadastro/edição de manutenção.
abstract final class MaintenanceFactory {
  static Widget makeForm({
    required GarageController garage,
    MaintenanceRecord? record,
    String? initialPlanId,
  }) {
    final viewModel = MaintenanceFormViewModel(
      garage: garage,
      proRepo: ProRepository(garage.repo.api),
      record: record,
      initialPlanId: initialPlanId,
    );
    return MaintenanceFormView(viewModel: viewModel, ownsViewModel: true);
  }
}
