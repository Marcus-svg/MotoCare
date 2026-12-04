import 'package:flutter/widgets.dart';

import '../../core/garage_controller.dart';
import '../../core/pro_repository.dart';
import '../../core/session_controller.dart';
import '../../models/motorcycle.dart';
import 'file_capture_view_model.dart';
import 'file_view.dart';
import 'inspection_view.dart';
import 'inspection_view_model.dart';
import 'pro_form_view.dart';
import 'pro_form_view_model.dart';
import 'pro_hub_view.dart';
import 'pro_hub_view_model.dart';

/// Factory das cenas do módulo Pro.
abstract final class ProFactory {
  static Widget makeHub({
    required SessionController session,
    required GarageController garage,
    String initialSection = 'home',
  }) {
    final viewModel = ProHubViewModel(
      session: session,
      garage: garage,
      repo: ProRepository(session.api),
      initialSection: initialSection,
    );
    return ProHubView(viewModel: viewModel, ownsViewModel: true);
  }

  static Widget makeForm({
    required ProRepository repo,
    required Motorcycle bike,
    required String resource,
    RecordMap? existing,
  }) {
    final viewModel = ProFormViewModel(
      repo: repo,
      bike: bike,
      resource: resource,
      existing: existing,
    );
    return ProFormView(viewModel: viewModel, ownsViewModel: true);
  }

  static Widget makeInspection({
    required ProRepository repo,
    required Motorcycle bike,
    required String email,
  }) {
    final viewModel = InspectionViewModel(
      repo: repo,
      bike: bike,
      email: email,
    );
    return InspectionView(viewModel: viewModel, ownsViewModel: true);
  }

  static Widget makeFileCapture({
    required ProRepository repo,
    required Motorcycle bike,
  }) {
    final viewModel = FileCaptureViewModel(repo: repo, bike: bike);
    return FileCaptureView(viewModel: viewModel, ownsViewModel: true);
  }

  static Widget makeStoredImage({
    required ProRepository repo,
    required String id,
  }) {
    return StoredImageView(repo: repo, id: id);
  }
}
