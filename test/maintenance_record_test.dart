import 'package:flutter_test/flutter_test.dart';
import 'package:motocare/models/maintenance_record.dart';

void main() {
  final r=MaintenanceRecord(id:'1',motorcycleId:'m',category:'Óleo e filtros',title:'Óleo',
    description:'',cost:120,mileage:10000,date:DateTime(2026,1,1),nextDueKm:13000,nextDueDate:null);
  test('Antecipação por quilometragem',(){
    expect(r.dueAt(12000,now:DateTime(2026,2,1)), MaintenanceDue.none);
    expect(r.dueAt(12500,now:DateTime(2026,2,1)), MaintenanceDue.upcoming);
    expect(r.dueAt(13000,now:DateTime(2026,2,1)), MaintenanceDue.overdue);
  });
  test('Serialização mantém data e valor',(){
    final decoded=MaintenanceRecord.fromJson({...r.toJson(),'id':'1'});
    expect(decoded.cost,120);
    expect(decoded.nextDueKm,13000);
  });
}
