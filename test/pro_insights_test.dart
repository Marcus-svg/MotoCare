import 'package:flutter_test/flutter_test.dart';
import 'package:motocare/core/pro_insights.dart';
import 'package:motocare/models/motorcycle.dart';

void main(){
  test('consumo exige dois registros tanque cheio',(){
    expect(ProInsights.fuelAverage([
      {'mileage':1000,'liters':10,'fullTank':true},
      {'mileage':1100,'liters':5,'fullTank':false}
    ]),isNull);
    final kmL=ProInsights.fuelAverage([
      {'mileage':1000,'liters':10,'fullTank':true},
      {'mileage':1100,'liters':5,'fullTank':false},
      {'mileage':1300,'liters':10,'fullTank':true},
    ]);
    expect(kmL,closeTo(20,0.0001));
  });
  test('converte fonte e perfil da moto sem campos novos',(){
    final b=Motorcycle.fromJson({'id':'moto1','brand':'Honda','model':'Biz',
      'year':2025,'plate':'','mileage':12000,'notes':''});
    expect(b.historyStatus,'unknown');
    expect(b.alertKm,500);
    expect(b.avgKmMonth,0);
    expect(b.copyWith(mileage:13000).mileage,13000);
    expect(b.copyWith(mileage:13000).alertDays,15);
  });
}
