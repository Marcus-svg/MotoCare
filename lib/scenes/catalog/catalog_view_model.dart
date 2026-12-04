import 'package:flutter/foundation.dart';

import '../../catalog/popular_motorcycles.dart';

/// Estado e regras de busca/filtro do catálogo de motocicletas do Brasil.
class CatalogViewModel extends ChangeNotifier {
  String _query = '';
  String _selectedBrand = 'Todas';

  String get query => _query;
  String get selectedBrand => _selectedBrand;

  int get totalModels => PopularMotorcycles.items.length;
  int get totalBrands => PopularMotorcycles.brands.length;

  List<String> get brands => PopularMotorcycles.brands;

  int countForBrand(String brand) =>
      PopularMotorcycles.items.where((item) => item.brand == brand).length;

  List<PopularMotorcycle> get matching =>
      PopularMotorcycles.search(query: _query, brand: _selectedBrand);

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void selectBrand(String brand) {
    if (_selectedBrand == brand) return;
    _selectedBrand = brand;
    notifyListeners();
  }
}
