/// Cálculos de lembretes definidos pelo próprio proprietário.
/// Não presume intervalos de fábrica: consulte o manual da moto.
abstract final class RevisionSchedule {
  static int? nextMileage({
    required int serviceMileage,
    required int? intervalKm,
  }) {
    if (serviceMileage < 0 || intervalKm == null || intervalKm <= 0) {
      return null;
    }
    return serviceMileage + intervalKm;
  }

  static int? remainingKm({required int currentMileage, int? nextDueKm}) =>
      nextDueKm == null ? null : nextDueKm - currentMileage;
}
