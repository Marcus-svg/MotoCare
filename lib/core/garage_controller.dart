import 'package:flutter/foundation.dart';
import '../models/maintenance_record.dart';
import '../models/motorcycle.dart';
import 'api_client.dart';
import 'garage_repository.dart';

class DueAlert {
  const DueAlert(this.record,this.bike,this.status);
  final MaintenanceRecord record;
  final Motorcycle bike;
  final MaintenanceDue status;
}
class GarageController extends ChangeNotifier {
  GarageController(this.repo);
  final GarageRepository repo;
  bool loading = true;
  String? error;
  List<Motorcycle> motorcycles=[];
  List<MaintenanceRecord> maintenance=[];
  String? selectedBikeId;
  int revision=0;
  Motorcycle? get selectedBike {
    for (final b in motorcycles) { if (b.id == selectedBikeId) return b; }
    return motorcycles.isEmpty ? null : motorcycles.first;
  }
  List<MaintenanceRecord> get filteredRecords {
    final bike=selectedBike;
    if (bike==null) return [];
    return maintenance.where((r)=>r.motorcycleId==bike.id).toList()..sort((a,b)=>b.date.compareTo(a.date));
  }
  double get totalSpent => filteredRecords.fold(0,(sum,r)=>sum+r.cost);
  double get spentThisMonth {
    final now=DateTime.now();
    return filteredRecords.where((r)=>r.date.year==now.year && r.date.month==now.month).fold(0,(sum,r)=>sum+r.cost);
  }
  List<DueAlert> get alerts {
    final latestByService=<String,MaintenanceRecord>{};
    for (final r in filteredRecords) {
      latestByService.putIfAbsent('${r.category}|${r.title.trim().toLowerCase()}', () => r);
    }
    final bike=selectedBike;
    if (bike==null) return [];
    final result=<DueAlert>[];
    for(final r in latestByService.values) {
      final status=r.dueAt(bike.mileage,alertKm:bike.alertKm,alertDays:bike.alertDays);
      if(status!=MaintenanceDue.none) result.add(DueAlert(r,bike,status));
    }
    result.sort((a,b)=>b.status.index.compareTo(a.status.index));
    return result;
  }
  void chooseBike(String? id){selectedBikeId=id;notifyListeners();}

  Future<void> load() async {
    loading=true;error=null;notifyListeners();
    try {
      final bikes=await repo.bikes();
      final records=await repo.records();
      motorcycles=bikes;
      maintenance=records;
      if (selectedBikeId==null || !bikes.any((b)=>b.id==selectedBikeId)) {
        selectedBikeId=bikes.isEmpty?null:bikes.first.id;
      }
      revision++;
    } catch(e) {error=e is ApiException?e.message:'Falha ao carregar informações';}
    finally {loading=false;notifyListeners();}
  }
  Future<void> saveBike(Motorcycle b) async {await repo.saveBike(b);await load();}
  Future<void> deleteBike(Motorcycle b) async {await repo.deleteBike(b.id);await load();}
  Future<void> saveRecord(MaintenanceRecord r) async {await repo.saveRecord(r);await load();}
  Future<void> deleteRecord(MaintenanceRecord r) async {await repo.deleteRecord(r.id);await load();}
}
