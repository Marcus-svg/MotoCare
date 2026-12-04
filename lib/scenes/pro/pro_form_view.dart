import 'package:carteira_design_system/carteira_design_system.dart';
import 'package:flutter/material.dart';

import '../../core/pro_repository.dart';
import '../../models/motorcycle.dart';
import '../../ui/tft_ui.dart';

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

/// Formulários reutilizáveis com validação definitiva no servidor.
class ProFormView extends StatefulWidget {
  const ProFormView({
    required this.repo,
    required this.bike,
    required this.resource,
    this.existing,
    super.key,
  });

  final ProRepository repo;
  final Motorcycle bike;
  final String resource;
  final RecordMap? existing;

  @override
  State<ProFormView> createState() => _ProFormViewState();
}

class _ProFormViewState extends State<ProFormView> {
  late final Map<String, TextEditingController> inputs;
  late final List<FieldSpec> fields;
  bool saving = false;
  bool fullTank = false, confirmed = false;
  String? quoteStatus;

  @override
  void initState() {
    super.initState();
    fields = switch (widget.resource) {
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
        FieldSpec(
          'liters',
          'Litros *',
          kind: FieldKind.decimal,
          required: true,
        ),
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
        FieldSpec(
          'warrantyMonths',
          'Garantia (meses)',
          kind: FieldKind.number,
        ),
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
    inputs = {
      for (final f in fields) f.key: TextEditingController(text: _initial(f)),
    };
    fullTank = widget.existing?['fullTank'] == true;
    confirmed = widget.existing?['confirmed'] == true;
    quoteStatus = widget.existing?['status']?.toString() ?? 'proposed';
  }

  String _initial(FieldSpec f) {
    final initial = widget.existing?[f.key];
    if (initial != null) return initial.toString();
    if (f.key == 'date') return _day(DateTime.now());
    if (f.key == 'mileage') return widget.bike.mileage.toString();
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

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  void dispose() {
    for (final c in inputs.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _chooseDate(FieldSpec spec) async {
    final input = inputs[spec.key]!;
    final initial = DateTime.tryParse(input.text) ?? DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) setState(() => input.text = _day(date));
  }

  Future<void> _save() async {
    for (final f in fields) {
      if (f.required && inputs[f.key]!.text.trim().isEmpty) {
        _message('Preencha ${f.label}.');
        return;
      }
    }
    final data = <String, dynamic>{'motorcycleId': widget.bike.id};
    for (final f in fields) {
      final t = inputs[f.key]!.text.trim();
      switch (f.kind) {
        case FieldKind.number:
          if (t.isNotEmpty && int.tryParse(t) == null) {
            _message('Número inválido: ${f.label}');
            return;
          }
          data[f.key] = t.isEmpty ? null : int.parse(t);
        case FieldKind.decimal:
          final normalized = t.contains(',')
              ? t.replaceAll('.', '').replaceAll(',', '.')
              : t;
          final d = double.tryParse(normalized);
          if (d == null) {
            _message('Valor inválido: ${f.label}');
            return;
          }
          data[f.key] = d;
        case FieldKind.date:
          if (t.isNotEmpty && DateTime.tryParse(t) == null) {
            _message('Data inválida: ${f.label}');
            return;
          }
          data[f.key] = t.isEmpty ? null : t;
        case FieldKind.text:
        case FieldKind.multiline:
          data[f.key] = t;
      }
    }
    if (widget.resource == 'fuels') data['fullTank'] = fullTank;
    if (widget.resource == 'parts') data['confirmed'] = confirmed;
    if (widget.resource == 'quotes') data['status'] = quoteStatus ?? 'proposed';
    setState(() => saving = true);
    try {
      await widget.repo.save(
        widget.resource,
        data,
        id: widget.existing?['id']?.toString(),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) _message('Não foi possível salvar: $e');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = switch (widget.resource) {
      'plans' => 'Plano de manutenção',
      'fuels' => 'Abastecimento',
      'quotes' => 'Orçamento de oficina',
      'parts' => 'Peça de referência',
      _ => 'Registro',
    };
    return AppScaffold(
      title: title,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 660),
          child: ListView(
            padding: const EdgeInsets.only(top: 12, bottom: 48),
            children: [
              const Text('MOTOCICLETA', style: MotoCareText.overline),
              const SizedBox(height: 4),
              Text(
                widget.bike.label,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 14),
              if (widget.resource == 'plans') ...[
                TftCard(
                  accentColor: context.tft.statusWarning,
                  child: const Text(
                    'Sem datas ou quilômetros da última realização, o serviço fica com histórico desconhecido. Confira o manual do seu ano e versão.',
                    style: MotoCareText.tabularCaption,
                  ),
                ),
                const SizedBox(height: 14),
              ],
              TftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final f in fields) ...[
                      TextField(
                        controller: inputs[f.key],
                        maxLines: f.kind == FieldKind.multiline ? 3 : 1,
                        keyboardType: switch (f.kind) {
                          FieldKind.number => TextInputType.number,
                          FieldKind.decimal =>
                            const TextInputType.numberWithOptions(decimal: true),
                          _ => TextInputType.text,
                        },
                        readOnly: f.kind == FieldKind.date,
                        onTap: f.kind == FieldKind.date
                            ? () => _chooseDate(f)
                            : null,
                        decoration: InputDecoration(
                          labelText: f.label,
                          suffixIcon: f.kind == FieldKind.date
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (!f.required &&
                                        inputs[f.key]!.text.isNotEmpty)
                                      IconButton(
                                        tooltip: 'Limpar data',
                                        icon: const Icon(Icons.close),
                                        onPressed: () => setState(
                                          () => inputs[f.key]!.clear(),
                                        ),
                                      ),
                                    IconButton(
                                      icon: const Icon(Icons.event),
                                      onPressed: () => _chooseDate(f),
                                    ),
                                  ],
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (widget.resource == 'fuels')
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Enchi o tanque completamente'),
                        subtitle: const Text(
                          'O consumo só é calculado entre abastecimentos completos.',
                        ),
                        value: fullTank,
                        onChanged: (v) => setState(() => fullTank = v),
                      ),
                    if (widget.resource == 'parts')
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Compatibilidade confirmada por mim'),
                        subtitle: const Text(
                          'O MotoCare não valida códigos de peças automaticamente.',
                        ),
                        value: confirmed,
                        onChanged: (v) => setState(() => confirmed = v),
                      ),
                    if (widget.resource == 'quotes')
                      DropdownButtonFormField<String>(
                        initialValue: quoteStatus,
                        decoration: const InputDecoration(
                          labelText: 'Situação',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'proposed',
                            child: Text('Em análise'),
                          ),
                          DropdownMenuItem(
                            value: 'accepted',
                            child: Text('Aceito'),
                          ),
                          DropdownMenuItem(
                            value: 'rejected',
                            child: Text('Recusado'),
                          ),
                        ],
                        onChanged: (v) => setState(() => quoteStatus = v),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              AppButton(
                label: 'Salvar $title',
                icon: Icons.save_outlined,
                isLoading: saving,
                onPressed: saving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
