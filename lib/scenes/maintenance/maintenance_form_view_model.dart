import 'package:flutter/foundation.dart';

import '../../core/garage_controller.dart';
import '../../core/pro_repository.dart';
import '../../core/result.dart';
import '../../core/revision_schedule.dart';
import '../../models/maintenance_record.dart';
import '../../models/motorcycle.dart';

/// Estado e lógica do formulário de cadastro/edição de manutenção.
class MaintenanceFormViewModel extends ChangeNotifier {
  MaintenanceFormViewModel({
    required this.garage,
    required this.proRepo,
    this.record,
    String? initialPlanId,
  }) : _bikeId =
           record?.motorcycleId ??
           garage.selectedBikeId ??
           garage.motorcycles.first.id,
       _category = record?.category ?? MaintenanceRecord.categories.first,
       _date = record?.date ?? DateTime.now(),
       _nextDate = record?.nextDueDate,
       _planId = record?.planId ?? initialPlanId;

  final GarageController garage;
  final ProRepository proRepo;
  final MaintenanceRecord? record;

  String _bikeId;
  String _category;
  DateTime _date;
  DateTime? _nextDate;
  String? _planId;
  List<RecordMap> _plans = [];
  bool _plansLoading = true;
  bool _saving = false;

  bool get isEditing => record != null;
  String get bikeId => _bikeId;
  String get category => _category;
  DateTime get date => _date;
  DateTime? get nextDate => _nextDate;
  String? get planId => _planId;
  List<RecordMap> get plans => _plans;
  bool get plansLoading => _plansLoading;
  bool get saving => _saving;

  List<Motorcycle> get motorcycles => garage.motorcycles;
  Motorcycle? get selectedBike =>
      garage.motorcycles.where((b) => b.id == _bikeId).firstOrNull;

  String get initialTitle => record?.title ?? '';
  String get initialDescription => record?.description ?? '';
  String get initialCost =>
      record == null ? '' : record!.cost.toStringAsFixed(2).replaceAll('.', ',');
  String get initialMileage =>
      (record?.mileage ?? garage.selectedBike?.mileage ?? 0).toString();
  String get initialNextKm => record?.nextDueKm?.toString() ?? '';

  Future<String?> loadPlans() async {
    _plansLoading = true;
    notifyListeners();
    try {
      final rows = await proRepo.list('plans', _bikeId);
      _plans = rows;
      _plansLoading = false;
      notifyListeners();
      if (_planId != null) {
        final match = rows.where((p) => p['id'] == _planId).firstOrNull;
        return match?['title']?.toString();
      }
      return null;
    } catch (_) {
      _plansLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<void> selectBike(String id) async {
    if (_bikeId == id) return;
    _bikeId = id;
    _planId = null;
    await loadPlans();
  }

  void setCategory(String value) {
    if (_category == value) return;
    _category = value;
    notifyListeners();
  }

  String? selectPlan(String? value) {
    _planId = value == null || value.isEmpty ? null : value;
    notifyListeners();
    if (_planId == null) return null;
    final match = _plans.where((p) => p['id'] == _planId).firstOrNull;
    return match?['title']?.toString();
  }

  void setDate(DateTime value) {
    _date = value;
    notifyListeners();
  }

  void setNextDate(DateTime? value) {
    _nextDate = value;
    notifyListeners();
  }

  Result<int> calculateNextMileage({
    required String mileageText,
    required String intervalText,
  }) {
    final km = int.tryParse(mileageText.trim());
    final interval = int.tryParse(intervalText.trim());
    final next = km == null
        ? null
        : RevisionSchedule.nextMileage(
            serviceMileage: km,
            intervalKm: interval,
          );
    if (next == null) {
      return const Failure(
        'Informe a quilometragem do serviço e um intervalo maior que zero.',
      );
    }
    return Success(next);
  }

  Future<Result<void>> save({
    required String title,
    required String description,
    required String costText,
    required String mileageText,
    required String nextKmText,
  }) async {
    if (_saving) return const Failure('Salvamento já em andamento.');
    final rawCost = costText.trim();
    final normalizedCost = rawCost.isEmpty
        ? '0'
        : rawCost.contains(',')
        ? rawCost.replaceAll('.', '').replaceAll(',', '.')
        : rawCost;
    final amount = double.tryParse(normalizedCost);
    final km = int.tryParse(mileageText.trim());
    final next =
        nextKmText.trim().isEmpty ? null : int.tryParse(nextKmText.trim());

    if (title.trim().isEmpty) {
      return const Failure('Informe o serviço realizado.');
    }
    if (amount == null || amount < 0) {
      return const Failure('Informe um custo válido.');
    }
    if (km == null || km < 0) {
      return const Failure('Informe a quilometragem.');
    }
    if (nextKmText.trim().isNotEmpty && (next == null || next < 0)) {
      return const Failure('Próxima quilometragem inválida.');
    }

    final saved = MaintenanceRecord(
      id: record?.id ?? '',
      motorcycleId: _bikeId,
      category: _category,
      title: title.trim(),
      description: description.trim(),
      cost: amount,
      mileage: km,
      date: _date,
      nextDueKm: next,
      nextDueDate: _nextDate,
      planId: _planId,
    );

    _saving = true;
    notifyListeners();
    try {
      await garage.saveRecord(saved);
      return const Success(null);
    } catch (e) {
      return Failure('Não foi possível salvar: $e');
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
