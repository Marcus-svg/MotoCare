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
  test('Antecipação personalizada por quilometragem e dias',(){
    final byDate=MaintenanceRecord(id:'2',motorcycleId:'m',category:'Revisão',title:'Revisão',
      description:'',cost:200,mileage:10000,date:DateTime(2026,1,1),nextDueKm:13000,nextDueDate:DateTime(2026,2,25));
    expect(r.dueAt(12000,now:DateTime(2026,2,1),alertKm:1000), MaintenanceDue.upcoming);
    expect(r.dueAt(12600,now:DateTime(2026,2,1),alertKm:300), MaintenanceDue.none);
    expect(byDate.dueAt(10500,now:DateTime(2026,2,1),alertDays:30), MaintenanceDue.upcoming);
    expect(byDate.dueAt(10500,now:DateTime(2026,2,1),alertDays:10), MaintenanceDue.none);
  });
  test('Serialização mantém data e valor',(){
    final decoded=MaintenanceRecord.fromJson({...r.toJson(),'id':'1'});
    expect(decoded.cost,120);
    expect(decoded.nextDueKm,13000);
  });
}
