import '../models/maintenance_record.dart';
import '../models/motorcycle.dart';
import 'api_client.dart';

class GarageRepository {
  const GarageRepository(this.api);
  final ApiClient api;
  Future<List<Motorcycle>> bikes() async {
    final response = await api.get('/motorcycles') as Map;
    return (response['items'] as List).map((e)=>Motorcycle.fromJson(Map<String,dynamic>.from(e as Map))).toList();
  }
  Future<List<MaintenanceRecord>> records() async {
    final response=await api.get('/maintenances') as Map;
    return (response['items'] as List).map((e)=>MaintenanceRecord.fromJson(Map<String,dynamic>.from(e as Map))).toList();
  }
  Future<void> saveBike(Motorcycle bike) async {
    if (bike.id.isEmpty) {await api.post('/motorcycles',bike.toJson());}
    else {await api.put('/motorcycles/${Uri.encodeComponent(bike.id)}',bike.toJson());}
  }
  Future<void> deleteBike(String id) async { await api.delete('/motorcycles/${Uri.encodeComponent(id)}'); }
  Future<void> saveRecord(MaintenanceRecord record) async {
    if(record.id.isEmpty) {await api.post('/maintenances',record.toJson());}
    else {await api.put('/maintenances/${Uri.encodeComponent(record.id)}',record.toJson());}
  }
  Future<void> deleteRecord(String id) async { await api.delete('/maintenances/${Uri.encodeComponent(id)}'); }
}
