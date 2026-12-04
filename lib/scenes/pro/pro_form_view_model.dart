import 'package:flutter/foundation.dart';

import '../../core/pro_repository.dart';
import '../../core/result.dart';
import '../../models/motorcycle.dart';

enum FieldKind { text, number, decimal, date, multiline }

class FieldSpec {
  const FieldSpec(
    this.key,
    this.label, {
    this.kind = FieldKind.text,
    this.required = false,
  });

  final String key, label;
  final FieldKind kind;
  final bool required;
}

/// Estado, parsing e validação do formulário genérico do módulo Pro.
class ProFormViewModel extends ChangeNotifier {
  ProFormViewModel({
    required this.repo,
    required this.bike,
    required this.resource,
    this.existing,
  }) : fields = _fieldsFor(resource),
       _fullTank = existing?['fullTank'] == true,
       _confirmed = existing?['confirmed'] == true,
       _quoteStatus = existing?['status']?.toString() ?? 'proposed';

  final ProRepository repo;
  final Motorcycle bike;
  final String resource;
  final RecordMap? existing;
  final List<FieldSpec> fields;

  bool _saving = false;
  bool _fullTank;
  bool _confirmed;
  String? _quoteStatus;

  bool get saving => _saving;
  bool get fullTank => _fullTank;
  bool get confirmed => _confirmed;
  String? get quoteStatus => _quoteStatus;

  String get title => switch (resource) {
    'plans' => 'Plano de manutenção',
    'fuels' => 'Abastecimento',
    'quotes' => 'Orçamento de oficina',
    'parts' => 'Peça de referência',
    _ => 'Registro',
  };

  static List<FieldSpec> _fieldsFor(String resource) => switch (resource) {
    'plans' => const [
      FieldSpec('title', 'Serviço *', required: true),
      FieldSpec('category', 'Categoria'),
      FieldSpec('action', 'Ação necessária *', required: true),
      FieldSpec('intervalKm', 'Intervalo (km)', kind: FieldKind.number),
      FieldSpec('intervalDays', 'Intervalo (dias)', kind: FieldKind.number),
      FieldSpec(
        'intervalMonths',
        'Intervalo (meses de calendário)',
        kind: FieldKind.number,
      ),
      FieldSpec('lastKm', 'Última realização (km)', kind: FieldKind.number),
      FieldSpec('lastDate', 'Última realização (data)', kind: FieldKind.date),
      FieldSpec('notes', 'Observações', kind: FieldKind.multiline),
    ],
    'fuels' => const [
      FieldSpec('date', 'Data *', kind: FieldKind.date, required: true),
      FieldSpec(
        'mileage',
        'Odômetro (km) *',
        kind: FieldKind.number,
        required: true,
      ),
      FieldSpec('liters', 'Litros *', kind: FieldKind.decimal, required: true),
      FieldSpec(
        'total',
        'Total pago (R\$) *',
        kind: FieldKind.decimal,
        required: true,
      ),
      FieldSpec('station', 'Posto (opcional)'),
      FieldSpec('notes', 'Observações', kind: FieldKind.multiline),
    ],
    'quotes' => const [
      FieldSpec('date', 'Data *', kind: FieldKind.date, required: true),
      FieldSpec('shop', 'Oficina *', required: true),
      FieldSpec('title', 'Serviço orçado *', required: true),
      FieldSpec(
        'partsCost',
        'Peças (R\$) *',
        kind: FieldKind.decimal,
        required: true,
      ),
      FieldSpec(
        'laborCost',
        'Mão de obra (R\$) *',
        kind: FieldKind.decimal,
        required: true,
      ),
      FieldSpec('warrantyMonths', 'Garantia (meses)', kind: FieldKind.number),
      FieldSpec(
        'notes',
        'Peças, observações e condições',
        kind: FieldKind.multiline,
      ),
    ],
    'parts' => const [
      FieldSpec('name', 'Nome da peça *', required: true),
      FieldSpec('code', 'Código de referência'),
      FieldSpec('brand', 'Marca da peça'),
      FieldSpec('sourceUrl', 'Fonte ou link de compatibilidade'),
      FieldSpec(
        'notes',
        'Anotações sobre compatibilidade',
        kind: FieldKind.multiline,
      ),
    ],
    _ => const [],
  };

  String initialValue(FieldSpec f) {
    final initial = existing?[f.key];
    if (initial != null) return initial.toString();
    if (f.key == 'date') return formatDateIso(DateTime.now());
    if (f.key == 'mileage') return bike.mileage.toString();
    if (f.key == 'intervalKm' ||
        f.key == 'intervalDays' ||
        f.key == 'intervalMonths' ||
        f.key == 'lastKm' ||
        f.key == 'lastDate') {
      return '';
    }
    if (f.kind == FieldKind.decimal) return '0';
    return '';
  }

  static String formatDateIso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void setFullTank(bool value) {
    _fullTank = value;
    notifyListeners();
  }

  void setConfirmed(bool value) {
    _confirmed = value;
    notifyListeners();
  }

  void setQuoteStatus(String? value) {
    _quoteStatus = value;
    notifyListeners();
  }

  Future<Result<void>> save(Map<String, String> values) async {
    if (_saving) return const Failure('Salvamento já em andamento.');
    for (final f in fields) {
      if (f.required && (values[f.key] ?? '').trim().isEmpty) {
        return Failure('Preencha ${f.label}.');
      }
    }
    final data = <String, dynamic>{'motorcycleId': bike.id};
    for (final f in fields) {
      final t = (values[f.key] ?? '').trim();
      switch (f.kind) {
        case FieldKind.number:
          if (t.isNotEmpty && int.tryParse(t) == null) {
            return Failure('Número inválido: ${f.label}');
          }
          data[f.key] = t.isEmpty ? null : int.parse(t);
        case FieldKind.decimal:
          final normalized = t.contains(',')
              ? t.replaceAll('.', '').replaceAll(',', '.')
              : t;
          final d = double.tryParse(normalized);
          if (d == null) {
            return Failure('Valor inválido: ${f.label}');
          }
          data[f.key] = d;
        case FieldKind.date:
          if (t.isNotEmpty && DateTime.tryParse(t) == null) {
            return Failure('Data inválida: ${f.label}');
          }
          data[f.key] = t.isEmpty ? null : t;
        case FieldKind.text:
        case FieldKind.multiline:
          data[f.key] = t;
      }
    }
    if (resource == 'fuels') data['fullTank'] = _fullTank;
    if (resource == 'parts') data['confirmed'] = _confirmed;
    if (resource == 'quotes') data['status'] = _quoteStatus ?? 'proposed';

    _saving = true;
    notifyListeners();
    try {
      await repo.save(resource, data, id: existing?['id']?.toString());
      return const Success(null);
    } catch (e) {
      return Failure('Não foi possível salvar: $e');
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
