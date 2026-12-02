import 'package:flutter_test/flutter_test.dart';
import 'package:motocare/core/revision_schedule.dart';

void main() {
  test('calcula próxima revisão pelo intervalo informado pelo usuário', () {
    expect(RevisionSchedule.nextMileage(serviceMileage: 12500, intervalKm: 3000), 15500);
    expect(RevisionSchedule.remainingKm(currentMileage: 15100, nextDueKm: 15500), 400);
    expect(RevisionSchedule.remainingKm(currentMileage: 16000, nextDueKm: 15500), -500);
  });

  test('não inventa intervalo se ele não foi fornecido', () {
    expect(RevisionSchedule.nextMileage(serviceMileage: 10000, intervalKm: null), isNull);
    expect(RevisionSchedule.nextMileage(serviceMileage: 10000, intervalKm: 0), isNull);
    expect(RevisionSchedule.nextMileage(serviceMileage: -1, intervalKm: 3000), isNull);
  });
}
