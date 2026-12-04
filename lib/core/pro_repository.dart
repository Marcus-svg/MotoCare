import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_client.dart';

typedef RecordMap = Map<String,dynamic>;

class ProRepository {
  const ProRepository(this.api);
  final ApiClient api;
  Future<List<RecordMap>> list(String resource,String bikeId) async {
    final response=await api.get('/$resource?motorcycleId=${Uri.encodeComponent(bikeId)}') as Map;
    return (response['items'] as List).map((x)=>Map<String,dynamic>.from(x as Map)).toList();
  }
  Future<void> save(String resource,RecordMap data,{String? id}) async {
    if(id==null||id.isEmpty) {await api.post('/$resource',data);}
    else {await api.put('/$resource/${Uri.encodeComponent(id)}',data);}
  }
  Future<void> remove(String resource,String id) async {
    await api.delete('/$resource/${Uri.encodeComponent(id)}');
  }
  Future<RecordMap> guide(String bikeId) async=>Map<String,dynamic>.from(await api.get('/maintenance-guide?motorcycleId=${Uri.encodeComponent(bikeId)}') as Map);
  Future<List<RecordMap>> mileageHistory(String bikeId) async {
    final response=await api.get('/mileage-history?motorcycleId=${Uri.encodeComponent(bikeId)}') as Map;
    return (response['items'] as List).map((x)=>Map<String,dynamic>.from(x as Map)).toList();
  }
  Future<RecordMap> answer(String bikeId,String question) async=>Map<String,dynamic>.from(await api.post('/assistant',{'motorcycleId':bikeId,'question':question}) as Map);
  Future<RecordMap> file(String id) async=>Map<String,dynamic>.from(await api.get('/files/${Uri.encodeComponent(id)}') as Map);
}

/// Rascunhos de inspeção offline. Permanecem no dispositivo até o envio manual.
/// Não equivale a sincronização offline de todo o aplicativo.
class InspectionDraftQueue {
  const InspectionDraftQueue();
  static const FlutterSecureStorage _storage=FlutterSecureStorage();
  String _key(String email,String bikeId)=>'motocare.drafts.${Uri.encodeComponent(email)}.${Uri.encodeComponent(bikeId)}';
  Future<List<RecordMap>> read(String email,String bikeId) async {
    final raw=await _storage.read(key:_key(email,bikeId));
    if(raw==null||raw.isEmpty)return [];
    try{return (jsonDecode(raw) as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList();}
    catch(_){return [];}
  }
  Future<void> save(String email,String bikeId,RecordMap draft) async {
    final items=await read(email,bikeId);
    items.add(draft);
    await _storage.write(key:_key(email,bikeId),value:jsonEncode(items));
  }
  Future<int> synchronize(String email,String bikeId,ProRepository repo) async {
    final items=await read(email,bikeId);
    var success=0;
    for(final item in items){
      try {await repo.save('inspections',item);success++;}
      catch(_){break;}
    }
    await _storage.write(key:_key(email,bikeId),value:jsonEncode(items.skip(success).toList()));
    return success;
  }
}
