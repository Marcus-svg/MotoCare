class Motorcycle {
  const Motorcycle({required this.id, required this.brand, required this.model, required this.year,
    required this.plate, required this.mileage, required this.notes,
    this.variant='', this.usage='urban', this.historyStatus='unknown',
    this.avgKmMonth=0, this.alertKm=500, this.alertDays=15, this.acquiredAt});
  final String id;
  final String brand;
  final String model;
  final int year;
  final String plate;
  final int mileage;
  final String notes;
  final String variant;
  final String usage;
  final String historyStatus;
  final int avgKmMonth;
  final int alertKm;
  final int alertDays;
  final String? acquiredAt;
  String get label => '$brand $model${variant.isEmpty ? '' : ' $variant'}';

  factory Motorcycle.fromJson(Map<String, dynamic> j) => Motorcycle(
    id:j['id'] as String, brand:j['brand'] as String, model:j['model'] as String,
    year:(j['year'] as num).toInt(), plate:(j['plate']??'') as String,
    mileage:(j['mileage'] as num).toInt(), notes:(j['notes']??'') as String,
    variant:(j['variant']??'') as String, usage:(j['usage']??'urban') as String,
    historyStatus:(j['historyStatus']??'unknown') as String,
    avgKmMonth:(j['avgKmMonth'] as num?)?.toInt()??0,
    acquiredAt:j['acquiredAt'] as String?,
    alertKm:(j['alertKm'] as num?)?.toInt()??500,
    alertDays:(j['alertDays'] as num?)?.toInt()??15,
  );
  Map<String, dynamic> toJson() => {
    'brand':brand,'model':model,'year':year,'plate':plate,'mileage':mileage,'notes':notes,
    'variant':variant,'usage':usage,'historyStatus':historyStatus,
    'avgKmMonth':avgKmMonth,'alertKm':alertKm,'alertDays':alertDays,'acquiredAt':acquiredAt,
  };
  Motorcycle copyWith({int? mileage}) => Motorcycle(id:id,brand:brand,model:model,year:year,
    plate:plate,mileage:mileage??this.mileage,notes:notes,variant:variant,
    usage:usage,historyStatus:historyStatus,avgKmMonth:avgKmMonth,alertKm:alertKm,alertDays:alertDays,acquiredAt:acquiredAt);
}
