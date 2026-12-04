import 'package:flutter/widgets.dart';

import 'catalog_view_model.dart';
import 'popular_motorcycles_view.dart';

/// Monta a cena de catálogo de motocicletas injetando seu ViewModel.
abstract final class CatalogFactory {
  static Widget make() => PopularMotorcyclesView(
    viewModel: CatalogViewModel(),
    ownsViewModel: true,
  );
}
