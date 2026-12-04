enum MaintenanceDue { none, upcoming, overdue }

class MaintenanceRecord {
  const MaintenanceRecord({required this.id, required this.motorcycleId, required this.category,
    required this.title, required this.description, required this.cost, required this.mileage,
    required this.date, required this.nextDueKm, required this.nextDueDate,this.planId});

  static const categories = ['Óleo e filtros','Transmissão','Pneus','Freios','Elétrica','Revisão','Outros'];
  final String id;
  final String motorcycleId;
  final String category;
  final String title;
  final String description;
  final double cost;
  final int mileage;
  final DateTime date;
  final int? nextDueKm;
  final DateTime? nextDueDate;
  final String? planId;

  static DateTime? _date(Object? value) => value == null ? null : DateTime.parse(value as String);
  static String _dateOnly(DateTime d) => '${d.year.toString().padLeft(4,'0')}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';
  static String dateOnly(DateTime d) => _dateOnly(d);

  factory MaintenanceRecord.fromJson(Map<String, dynamic> j) => MaintenanceRecord(
    id:j['id'] as String, motorcycleId:j['motorcycleId'] as String,
    category:j['category'] as String, title:j['title'] as String,
    description:(j['description'] ?? '') as String,
    cost:(j['cost'] as num).toDouble(), mileage:(j['mileage'] as num).toInt(),
    date:DateTime.parse(j['date'] as String),
    nextDueKm:(j['nextDueKm'] as num?)?.toInt(), nextDueDate:_date(j['nextDueDate']),planId:j['planId'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'motorcycleId':motorcycleId,'category':category,'title':title,
    'description':description,'cost':cost,'mileage':mileage,'date':_dateOnly(date),
    'nextDueKm':nextDueKm,'nextDueDate':nextDueDate==null?null:_dateOnly(nextDueDate!),
    'planId':planId,
  };

  MaintenanceDue dueAt(int currentMileage, {DateTime? now, int alertKm = 500, int alertDays = 15}) {
    final today = now ?? DateTime.now();
    final calendarDay = DateTime(today.year,today.month,today.day);
    final overdueKm = nextDueKm != null && currentMileage >= nextDueKm!;
    final overdueDate = nextDueDate != null && !DateTime(nextDueDate!.year,nextDueDate!.month,nextDueDate!.day).isAfter(calendarDay);
    if (overdueKm || overdueDate) return MaintenanceDue.overdue;
    final nearKm = nextDueKm != null && nextDueKm! - currentMileage <= alertKm;
    final nearDate = nextDueDate != null && nextDueDate!.difference(calendarDay).inDays <= alertDays;
    return (nearKm || nearDate) ? MaintenanceDue.upcoming : MaintenanceDue.none;
  }
}
