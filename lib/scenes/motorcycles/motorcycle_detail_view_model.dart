import 'package:flutter/foundation.dart';

import '../../core/formatters.dart';
import '../../core/garage_controller.dart';
import '../../core/pro_repository.dart';
import '../../core/result.dart';
import '../../models/motorcycle.dart';

/// Estado e carregamento da ficha completa da motocicleta e evolução de odômetro.
class MotorcycleDetailViewModel extends ChangeNotifier {
  MotorcycleDetailViewModel({
    required this.garage,
    required this.repo,
    required this.bikeId,
  }) {
    garage.addListener(_onGarageChanged);
  }

  final GarageController garage;
  final ProRepository repo;
  final String bikeId;

  List<RecordMap> _history = [];
  RecordMap _guide = {};
  bool _loading = true;

  Motorcycle? get bike =>
      garage.motorcycles.where((b) => b.id == bikeId).firstOrNull;
  List<RecordMap> get history => _history;
  RecordMap get guide => _guide;
  bool get loading => _loading;

  String get manualUrl => _guide['officialManualUrl']?.toString() ?? '';
  String get recallUrl => _guide['recallUrl']?.toString() ?? '';

  int get totalDelta => _history.length >= 2
      ? ((_history.last['mileage'] as num).toInt() -
            (_history.first['mileage'] as num).toInt())
      : 0;

  void _onGarageChanged() => notifyListeners();

  Future<void> loadExtras() async {
    _loading = true;
    notifyListeners();
    try {
      final results = await Future.wait<dynamic>([
        repo.mileageHistory(bikeId),
        repo.guide(bikeId),
      ]);
      _history = results[0] as List<RecordMap>;
      _guide = results[1] as RecordMap;
    } catch (_) {
      // Mantém dados existentes em caso de falha transitória.
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Result<String>> updateOdometer(int newKm) async {
    final current = bike;
    if (current == null) return const Failure('Motocicleta não encontrada.');
    try {
      await garage.saveBike(current.copyWith(mileage: newKm));
      await loadExtras();
      return Success('Odômetro atualizado para ${kmBr(newKm)} km.');
    } catch (e) {
      return Failure('Erro ao atualizar: $e');
    }
  }

  @override
  void dispose() {
    garage.removeListener(_onGarageChanged);
    super.dispose();
  }
}
