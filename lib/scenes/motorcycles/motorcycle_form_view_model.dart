import 'package:flutter/foundation.dart';

import '../../catalog/popular_motorcycles.dart';
import '../../core/garage_controller.dart';
import '../../core/result.dart';
import '../../models/motorcycle.dart';

/// Estado e validação do formulário de cadastro/edição de motocicleta.
class MotorcycleFormViewModel extends ChangeNotifier {
  MotorcycleFormViewModel({
    required this.garage,
    this.bike,
    this.preset,
  }) : _usage = bike?.usage ?? 'urban',
       _historyStatus = bike?.historyStatus ?? 'unknown';

  final GarageController garage;
  final Motorcycle? bike;
  final PopularMotorcycle? preset;

  String _usage;
  String _historyStatus;
  bool _saving = false;

  bool get isEditing => bike != null;
  String get usage => _usage;
  String get historyStatus => _historyStatus;
  bool get saving => _saving;

  String get initialBrand => preset?.brand ?? bike?.brand ?? '';
  String get initialModel => preset?.model ?? bike?.model ?? '';
  String get initialYear => (bike?.year ?? DateTime.now().year).toString();
  String get initialPlate => bike?.plate ?? '';
  String get initialMileage => (bike?.mileage ?? 0).toString();
  String get initialNotes => bike?.notes ?? '';
  String get initialVariant => bike?.variant ?? '';
  String get initialAvgKm => (bike?.avgKmMonth ?? 0).toString();
  String get initialAlertKm => (bike?.alertKm ?? 500).toString();
  String get initialAlertDays => (bike?.alertDays ?? 15).toString();

  void setUsage(String value) {
    if (_usage == value) return;
    _usage = value;
    notifyListeners();
  }

  void setHistoryStatus(String value) {
    if (_historyStatus == value) return;
    _historyStatus = value;
    notifyListeners();
  }

  Future<Result<void>> save({
    required String brand,
    required String model,
    required String yearText,
    required String plate,
    required String mileageText,
    required String notes,
    required String variant,
    required String avgKmText,
    required String alertKmText,
    required String alertDaysText,
  }) async {
    if (_saving) return const Failure('Salvamento já em andamento.');
    final brandText = brand.trim();
    final modelText = model.trim();
    if (brandText.length < 2) {
      return const Failure('Informe a marca da motocicleta.');
    }
    if (modelText.isEmpty) {
      return const Failure('Informe o modelo da motocicleta.');
    }
    final yearValue = int.tryParse(yearText.trim());
    final mileageValue = int.tryParse(mileageText.trim());
    if (yearValue == null ||
        yearValue < 1900 ||
        yearValue > DateTime.now().year + 1) {
      return const Failure('Informe um ano válido.');
    }
    if (mileageValue == null || mileageValue < 0) {
      return const Failure('Informe a quilometragem atual.');
    }
    final avg = int.tryParse(avgKmText.trim());
    if (avg == null || avg < 0 || avg > 20000) {
      return const Failure('Informe rodagem mensal válida (0 se desconhecida).');
    }
    final kmAlert = int.tryParse(alertKmText.trim());
    final dayAlert = int.tryParse(alertDaysText.trim());
    if (kmAlert == null ||
        kmAlert < 0 ||
        kmAlert > 10000 ||
        dayAlert == null ||
        dayAlert < 0 ||
        dayAlert > 365) {
      return const Failure('Antecedência de alertas inválida.');
    }

    final saved = Motorcycle(
      id: bike?.id ?? '',
      brand: brandText,
      model: modelText,
      year: yearValue,
      plate: plate.trim().toUpperCase(),
      mileage: mileageValue,
      notes: notes.trim(),
      variant: variant.trim(),
      usage: _usage,
      historyStatus: _historyStatus,
      avgKmMonth: avg,
      alertKm: kmAlert,
      alertDays: dayAlert,
      acquiredAt: bike?.acquiredAt,
    );

    _saving = true;
    notifyListeners();
    try {
      await garage.saveBike(saved);
      return const Success(null);
    } catch (e) {
      return Failure('Não foi possível salvar: $e');
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
