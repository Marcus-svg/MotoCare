import '../models/motorcycle.dart';
import 'formatters.dart';

class ProInsights {
  static String planState(String s) => switch(s){
    'ok'=>'Em dia pelo histórico','upcoming'=>'Próximo prazo','overdue'=>'Prazo ultrapassado',_=>'Histórico desconhecido'
  };
  static String planDescription(Map<String,dynamic> item,Motorcycle bike){
    final due=item['due'];if(due is! Map)return 'Intervalo não confirmado';
    final parts=<String>[];
    if(due['nextKm'] is num)parts.add('Previsão aos ${kmBr((due['nextKm'] as num).toInt())} km');
    if(due['nextDate']!=null){
      final raw=due['nextDate'].toString();
      final parsed=DateTime.tryParse(raw);
      parts.add('Até ${parsed==null?raw:dateBr(parsed)}');
    }
    if(parts.isEmpty)return 'Informe histórico e intervalos; confira o manual.';
    final next=due['nextKm'];
    if(next is num&&bike.avgKmMonth>0&&next>bike.mileage){
      final approxMonths=(next-bike.mileage)/bike.avgKmMonth;
      parts.add('Estimativa ~${approxMonths.toStringAsFixed(1)} meses (pela rodagem declarada)');
    }
    return parts.join(' • ');
  }
  /// Apenas consumo entre abastecimentos marcados como tanque cheio.
  static double? fuelAverage(List<Map<String,dynamic>> fuels){
    final sorted=fuels.where((x)=>x['mileage'] is num && x['liters'] is num).toList()
      ..sort((a,b)=>(a['mileage'] as num).compareTo(b['mileage'] as num));
    double totalLiters=0,totalKm=0;
    int? lastFullKm;
    var accumulatedLiters=0.0;
    for(final row in sorted){
      accumulatedLiters+=(row['liters'] as num).toDouble();
      if(row['fullTank']!=true)continue;
      final km=(row['mileage'] as num).toInt();
      if(lastFullKm!=null&&km>lastFullKm){totalKm+=km-lastFullKm;totalLiters+=accumulatedLiters;}
      lastFullKm=km;accumulatedLiters=0;
    }
    return totalLiters>0?totalKm/totalLiters:null;
  }
  static double sumCosts(List<Map<String,dynamic>> items,String field)=>
    items.fold<double>(0,(total,row)=>total+((row[field] as num?)?.toDouble()??0));
}
