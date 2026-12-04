import 'package:flutter/material.dart';

import '../../catalog/popular_motorcycles.dart';
import '../../core/garage_controller.dart';
import '../../core/pro_repository.dart';
import '../../core/session_controller.dart';
import '../../models/maintenance_record.dart';
import '../../models/motorcycle.dart';
import '../catalog/catalog_factory.dart';
import '../catalog/popular_motorcycles_view.dart';
import '../maintenance/maintenance_factory.dart';
import '../motorcycles/motorcycle_factory.dart';
import '../pro/pro_factory.dart';

/// Contrato de navegação da cena principal (Coordinator Pattern).
abstract interface class HomeCoordinator {
  Future<CatalogSelection?> openCatalog(BuildContext context);
  Future<bool?> openBikeForm(
    BuildContext context, {
    required GarageController garage,
    Motorcycle? bike,
    PopularMotorcycle? preset,
  });
  Future<void> openBikeDetail(
    BuildContext context, {
    required GarageController garage,
    required String bikeId,
  });
  Future<bool?> openMaintenanceForm(
    BuildContext context, {
    required GarageController garage,
    MaintenanceRecord? record,
    String? initialPlanId,
  });
  Future<bool?> openProForm(
    BuildContext context, {
    required ProRepository repo,
    required Motorcycle bike,
    required String resource,
    RecordMap? existing,
  });
  Future<bool?> openInspection(
    BuildContext context, {
    required ProRepository repo,
    required Motorcycle bike,
    required String email,
  });
  Future<void> openProSection(
    BuildContext context, {
    required SessionController session,
    required GarageController garage,
    required String section,
  });
}

class DefaultHomeCoordinator implements HomeCoordinator {
  const DefaultHomeCoordinator();

  @override
  Future<CatalogSelection?> openCatalog(BuildContext context) {
    return Navigator.of(context).push<CatalogSelection>(
      MaterialPageRoute(builder: (_) => CatalogFactory.make()),
    );
  }

  @override
  Future<bool?> openBikeForm(
    BuildContext context, {
    required GarageController garage,
    Motorcycle? bike,
    PopularMotorcycle? preset,
  }) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => MotorcycleFactory.makeForm(
          garage: garage,
          bike: bike,
          preset: preset,
        ),
      ),
    );
  }

  @override
  Future<void> openBikeDetail(
    BuildContext context, {
    required GarageController garage,
    required String bikeId,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => MotorcycleFactory.makeDetail(
          garage: garage,
          bikeId: bikeId,
        ),
      ),
    );
  }

  @override
  Future<bool?> openMaintenanceForm(
    BuildContext context, {
    required GarageController garage,
    MaintenanceRecord? record,
    String? initialPlanId,
  }) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => MaintenanceFactory.makeForm(
          garage: garage,
          record: record,
          initialPlanId: initialPlanId,
        ),
      ),
    );
  }

  @override
  Future<bool?> openProForm(
    BuildContext context, {
    required ProRepository repo,
    required Motorcycle bike,
    required String resource,
    RecordMap? existing,
  }) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ProFactory.makeForm(
          repo: repo,
          bike: bike,
          resource: resource,
          existing: existing,
        ),
      ),
    );
  }

  @override
  Future<bool?> openInspection(
    BuildContext context, {
    required ProRepository repo,
    required Motorcycle bike,
    required String email,
  }) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ProFactory.makeInspection(
          repo: repo,
          bike: bike,
          email: email,
        ),
      ),
    );
  }

  @override
  Future<void> openProSection(
    BuildContext context, {
    required SessionController session,
    required GarageController garage,
    required String section,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ProFactory.makeHub(
          session: session,
          garage: garage,
          initialSection: section,
        ),
      ),
    );
  }
}
