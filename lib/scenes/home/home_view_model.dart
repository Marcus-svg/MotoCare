import 'package:flutter/foundation.dart';

import '../../core/formatters.dart';
import '../../core/garage_controller.dart';
import '../../core/pro_insights.dart';
import '../../core/pro_repository.dart';
import '../../core/result.dart';
import '../../core/session_controller.dart';
import '../../models/maintenance_record.dart';
import '../../models/motorcycle.dart';

/// Dados consolidados para o painel principal TFT da moto em foco.
class ClusterStatus {
  const ClusterStatus({
    required this.state,
    required this.label,
    this.nextLabel,
    this.nextDetail,
    this.progress,
  });

  final String state;
  final String label;
  final String? nextLabel;
  final String? nextDetail;
  final double? progress;
}

/// ViewModel completo da cena principal (4 abas TFT: Início, Manutenções, Histórico e Gastos).
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required this.session,
    required this.garage,
    required this.proRepo,
  }) {
    garage.addListener(_onGarageChanged);
  }

  final SessionController session;
  final GarageController garage;
  final ProRepository proRepo;

  int _tab = 0;
  String _category = 'Todas';
  String _historyQuery = '';
  String _planFilter = 'all';

  List<RecordMap> _plans = [];
  List<RecordMap> _fuels = [];
  bool _plansLoading = false;
  String? _loadedPlansBikeId;
  int _loadedRevision = -1;
  bool _disposed = false;

  int get tab => _tab;
  String get category => _category;
  String get historyQuery => _historyQuery;
  String get planFilter => _planFilter;
  List<RecordMap> get plans => _plans;
  List<RecordMap> get fuels => _fuels;
  bool get plansLoading => _plansLoading;

  bool get loading => garage.loading;
  String? get error => garage.error;
  Motorcycle? get selectedBike => garage.selectedBike;
  List<Motorcycle> get motorcycles => garage.motorcycles;
  List<MaintenanceRecord> get filteredRecords => garage.filteredRecords;
  List<DueAlert> get alerts => garage.alerts;

  double get maintTotal => garage.totalSpent;
  double get spentThisMonth => garage.spentThisMonth;
  double get fuelTotal => ProInsights.sumCosts(_fuels, 'total');
  double get combinedTotal => maintTotal + fuelTotal;
  double? get avgConsumption => ProInsights.fuelAverage(_fuels);
  double get averageServiceCost =>
      filteredRecords.isEmpty ? 0.0 : maintTotal / filteredRecords.length;

  List<MapEntry<String, double>> get expensesByCategory {
    final expenses = <String, double>{};
    for (final record in filteredRecords) {
      expenses.update(
        record.category,
        (total) => total + record.cost,
        ifAbsent: () => record.cost,
      );
    }
    return expenses.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
  }

  List<MaintenanceRecord> get filteredHistory {
    final q = _historyQuery.trim().toLowerCase();
    return filteredRecords.where((r) {
      if (_category != 'Todas' && r.category != _category) return false;
      if (q.isEmpty) return true;
      return r.title.toLowerCase().contains(q) ||
          r.category.toLowerCase().contains(q) ||
          r.description.toLowerCase().contains(q);
    }).toList();
  }

  int countPlanState(String state) =>
      _plans.where((x) => (x['due'] as Map?)?['state'] == state).length;

  int _planOrder(RecordMap item) => switch ((item['due'] as Map?)?['state']) {
    'overdue' => 0,
    'upcoming' => 1,
    'ok' => 2,
    _ => 3,
  };

  List<RecordMap> get sortedFilteredPlans {
    final list = _planFilter == 'all'
        ? [..._plans]
        : _plans
              .where(
                (x) =>
                    ((x['due'] as Map?)?['state']?.toString() ?? 'unknown') ==
                    _planFilter,
              )
              .toList();
    list.sort((a, b) => _planOrder(a).compareTo(_planOrder(b)));
    return list;
  }

  ClusterStatus clusterStatusFor(Motorcycle bike) {
    final overduePlans = countPlanState('overdue');
    final upcomingPlans = countPlanState('upcoming');
    final okPlans = countPlanState('ok');

    final linkedPlanIds = {
      for (final p in _plans)
        if ((p['due'] as Map?)?['state'] == 'overdue' ||
            (p['due'] as Map?)?['state'] == 'upcoming')
          p['id']?.toString(),
    };

    final overdueAlerts = alerts
        .where(
          (a) =>
              a.status == MaintenanceDue.overdue &&
              !linkedPlanIds.contains(a.record.planId),
        )
        .length;
    final upcomingAlerts = alerts
        .where(
          (a) =>
              a.status == MaintenanceDue.upcoming &&
              !linkedPlanIds.contains(a.record.planId),
        )
        .length;

    final totalOverdue = overduePlans + overdueAlerts;
    final totalUpcoming = upcomingPlans + upcomingAlerts;

    String state = 'unknown';
    String label = 'Sem histórico confirmado';
    if (totalOverdue > 0) {
      state = 'overdue';
      label = '$totalOverdue prazo(s) vencido(s)';
    } else if (totalUpcoming > 0) {
      state = 'upcoming';
      label = '$totalUpcoming revisão(ões) próxima(s)';
    } else if (okPlans > 0) {
      state = 'ok';
      label = 'Manutenção em dia';
    }

    int? nearestDueKm;
    int? intervalBase;
    String? nearestTitle;

    for (final p in _plans) {
      final due = p['due'];
      if (due is Map && due['nextKm'] is num) {
        final target = (due['nextKm'] as num).toInt();
        if (nearestDueKm == null || target < nearestDueKm) {
          nearestDueKm = target;
          intervalBase = (p['intervalKm'] as num?)?.toInt();
          nearestTitle = p['title']?.toString();
        }
      }
    }
    for (final a in alerts) {
      final target = a.record.nextDueKm;
      if (target != null && (nearestDueKm == null || target < nearestDueKm)) {
        nearestDueKm = target;
        intervalBase = target - a.record.mileage;
        nearestTitle = a.record.title;
      }
    }

    if (nearestDueKm == null) {
      return ClusterStatus(state: state, label: label);
    }

    final remaining = nearestDueKm - bike.mileage;
    final span = (intervalBase != null && intervalBase > 0)
        ? intervalBase
        : (bike.alertKm > 0 ? bike.alertKm * 4 : 3000);
    final pct = remaining <= 0
        ? 1.0
        : (1.0 - (remaining / span)).clamp(0.08, 1.0);

    return ClusterStatus(
      state: state,
      label: label,
      nextLabel: nearestTitle ?? 'Próxima revisão aos ${kmBr(nearestDueKm)} km',
      nextDetail: remaining <= 0
          ? '+${kmBr(-remaining)} km vencido'
          : 'Faltam ${kmBr(remaining)} km',
      progress: pct,
    );
  }

  Future<void> initialize() => garage.load();

  void selectTab(int value) {
    if (_tab == value) return;
    _tab = value;
    notifyListeners();
  }

  void setCategory(String value) {
    if (_category == value) return;
    _category = value;
    notifyListeners();
  }

  void setHistoryQuery(String value) {
    if (_historyQuery == value) return;
    _historyQuery = value;
    notifyListeners();
  }

  void setPlanFilter(String value) {
    if (_planFilter == value) return;
    _planFilter = value;
    notifyListeners();
  }

  void chooseBike(String id) => garage.chooseBike(id);

  void _onGarageChanged() {
    if (_disposed) return;
    final bike = garage.selectedBike;
    if (bike == null) {
      _loadedPlansBikeId = null;
      _plans = [];
      _fuels = [];
      _plansLoading = false;
    } else if (bike.id != _loadedPlansBikeId ||
        garage.revision != _loadedRevision) {
      _loadSideData(bike.id, garage.revision);
    }
    notifyListeners();
  }

  Future<void> _loadSideData(String bikeId, int revision) async {
    _loadedPlansBikeId = bikeId;
    _loadedRevision = revision;
    _plansLoading = true;
    try {
      final results = await Future.wait<List<RecordMap>>([
        proRepo.list('plans', bikeId),
        proRepo.list('fuels', bikeId).catchError((_) => <RecordMap>[]),
      ]);
      if (_disposed || garage.selectedBike?.id != bikeId) return;
      _plans = results[0];
      _fuels = results[1];
      _plansLoading = false;
      notifyListeners();
    } catch (_) {
      if (!_disposed && garage.selectedBike?.id == bikeId) {
        _plansLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> reloadSideData() async {
    final bike = selectedBike;
    if (bike != null) {
      await _loadSideData(bike.id, garage.revision);
    }
  }

  Future<void> refreshAll() async {
    await garage.load();
    await reloadSideData();
  }

  Future<Result<String>> updateMileage(int newMileage) async {
    final bike = selectedBike;
    if (bike == null) return const Failure('Nenhuma moto selecionada.');
    try {
      await garage.saveBike(bike.copyWith(mileage: newMileage));
      return Success('Odômetro atualizado para ${kmBr(newMileage)} km.');
    } catch (e) {
      return Failure('Erro ao atualizar: $e');
    }
  }

  Future<Result<String>> deleteBike(Motorcycle bike) async {
    try {
      await garage.deleteBike(bike);
      return const Success('Moto removida.');
    } catch (e) {
      return Failure('Erro ao excluir: $e');
    }
  }

  Future<Result<String>> deleteRecord(MaintenanceRecord record) async {
    try {
      await garage.deleteRecord(record);
      return const Success('Manutenção removida.');
    } catch (e) {
      return Failure('Erro ao excluir: $e');
    }
  }

  Future<Result<String>> deletePlanItem(RecordMap item) async {
    try {
      await proRepo.remove('plans', item['id'].toString());
      await reloadSideData();
      return const Success('Item removido.');
    } catch (e) {
      return Failure('Erro ao excluir: $e');
    }
  }

  Future<void> logout() => session.logout();

  @override
  void dispose() {
    _disposed = true;
    garage.removeListener(_onGarageChanged);
    garage.dispose();
    super.dispose();
  }
}
