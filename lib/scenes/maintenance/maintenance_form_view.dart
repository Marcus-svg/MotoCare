import 'package:carteira_design_system/carteira_design_system.dart';
import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/garage_controller.dart';
import '../../core/pro_repository.dart';
import '../../core/revision_schedule.dart';
import '../../models/maintenance_record.dart';
import '../../ui/tft_ui.dart';

class MaintenanceFormView extends StatefulWidget {
  const MaintenanceFormView({
    required this.garage,
    this.record,
    this.initialPlanId,
    super.key,
  });

  final GarageController garage;
  final MaintenanceRecord? record;
  final String? initialPlanId;

  @override
  State<MaintenanceFormView> createState() => _MaintenanceFormViewState();
}

class _MaintenanceFormViewState extends State<MaintenanceFormView> {
  late final TextEditingController title,
      description,
      cost,
      mileage,
      nextKm,
      intervalKm;
  late String category, bikeId;
  late DateTime date;
  DateTime? nextDate;
  String? planId;
  List<RecordMap> plans = [];
  bool plansLoading = true;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final r = widget.record;
    bikeId = r?.motorcycleId ??
        widget.garage.selectedBikeId ??
        widget.garage.motorcycles.first.id;
    category = r?.category ?? MaintenanceRecord.categories.first;
    title = TextEditingController(text: r?.title ?? '');
    description = TextEditingController(text: r?.description ?? '');
    cost = TextEditingController(
      text: r == null ? '' : r.cost.toStringAsFixed(2).replaceAll('.', ','),
    );
    mileage = TextEditingController(
      text: (r?.mileage ?? widget.garage.selectedBike?.mileage ?? 0).toString(),
    );
    nextKm = TextEditingController(text: r?.nextDueKm?.toString() ?? '');
    intervalKm = TextEditingController();
    date = r?.date ?? DateTime.now();
    nextDate = r?.nextDueDate;
    planId = r?.planId ?? widget.initialPlanId;
    _loadPlans();
  }

  Future<void> _loadPlans() async {
    try {
      final rows = await ProRepository(
        widget.garage.repo.api,
      ).list('plans', bikeId);
      if (mounted) {
        setState(() {
          plans = rows;
          plansLoading = false;
          if (planId != null && title.text.trim().isEmpty) {
            final match = rows.where((p) => p['id'] == planId).firstOrNull;
            if (match != null) title.text = match['title'].toString();
          }
        });
      }
    } catch (_) {
      if (mounted) setState(() => plansLoading = false);
    }
  }

  @override
  void dispose() {
    for (final c in [title, description, cost, mileage, nextKm, intervalKm]) {
      c.dispose();
    }
    super.dispose();
  }

  void _show(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _pickDate({required bool future}) async {
    final initial = future
        ? (nextDate ?? DateTime.now().add(const Duration(days: 30)))
        : date;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() {
        if (future) {
          nextDate = picked;
        } else {
          date = picked;
        }
      });
    }
  }

  void _calculateNextMileage() {
    final km = int.tryParse(mileage.text.trim());
    final interval = int.tryParse(intervalKm.text.trim());
    final next = km == null
        ? null
        : RevisionSchedule.nextMileage(
            serviceMileage: km,
            intervalKm: interval,
          );
    if (next == null) {
      _show('Informe a quilometragem do serviço e um intervalo maior que zero.');
      return;
    }
    setState(() => nextKm.text = next.toString());
    _show('Próxima revisão calculada: ${kmBr(next)} km.');
  }

  Future<void> _save() async {
    final rawCost = cost.text.trim();
    final normalizedCost = rawCost.isEmpty
        ? '0'
        : rawCost.contains(',')
        ? rawCost.replaceAll('.', '').replaceAll(',', '.')
        : rawCost;
    final amount = double.tryParse(normalizedCost);
    final km = int.tryParse(mileage.text.trim());
    final next =
        nextKm.text.trim().isEmpty ? null : int.tryParse(nextKm.text.trim());
    if (title.text.trim().isEmpty) {
      _show('Informe o serviço realizado.');
      return;
    }
    if (amount == null || amount < 0) {
      _show('Informe um custo válido.');
      return;
    }
    if (km == null || km < 0) {
      _show('Informe a quilometragem.');
      return;
    }
    if (nextKm.text.trim().isNotEmpty && (next == null || next < 0)) {
      _show('Próxima quilometragem inválida.');
      return;
    }
    final record = MaintenanceRecord(
      id: widget.record?.id ?? '',
      motorcycleId: bikeId,
      category: category,
      title: title.text.trim(),
      description: description.text.trim(),
      cost: amount,
      mileage: km,
      date: date,
      nextDueKm: next,
      nextDueDate: nextDate,
      planId: planId,
    );
    setState(() => saving = true);
    try {
      await widget.garage.saveRecord(record);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) _show('Não foi possível salvar: $e');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedBike =
        widget.garage.motorcycles.where((b) => b.id == bikeId).firstOrNull;
    final tft = context.tft;
    return AppScaffold(
      title: widget.record == null ? 'Nova manutenção' : 'Editar manutenção',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: ListView(
            padding: const EdgeInsets.only(top: 12, bottom: 48),
            children: [
              const Text('DADOS DO SERVIÇO', style: MotoCareText.overline),
              const SizedBox(height: 10),
              TftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.garage.motorcycles.length > 1) ...[
                      DropdownButtonFormField<String>(
                        initialValue: bikeId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Motocicleta',
                        ),
                        items: widget.garage.motorcycles
                            .map(
                              (b) => DropdownMenuItem(
                                value: b.id,
                                child: Text(
                                  '${b.label}${b.plate.isEmpty ? '' : ' • ${b.plate}'}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            setState(() {
                              bikeId = v;
                              planId = null;
                              plansLoading = true;
                            });
                            _loadPlans();
                          }
                        },
                      ),
                      const Gap.md(),
                    ] else if (selectedBike != null) ...[
                      Row(
                        children: [
                          Icon(Icons.two_wheeler, size: 18, color: tft.accent),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${selectedBike.label}${selectedBike.plate.isEmpty ? '' : ' • ${selectedBike.plate}'}',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                        ],
                      ),
                      const Gap.md(),
                    ],
                    DropdownButtonFormField<String>(
                      initialValue: category,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Categoria'),
                      items: MaintenanceRecord.categories
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => category = v);
                      },
                    ),
                    const Gap.md(),
                    if (plansLoading)
                      const LinearProgressIndicator()
                    else
                      DropdownButtonFormField<String>(
                        key: ValueKey('plan_$bikeId'),
                        initialValue:
                            plans.any((p) => p['id'] == planId) ? planId : '',
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Vincular ao plano preventivo',
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: '',
                            child: Text('Nenhum item (serviço avulso)'),
                          ),
                          ...plans.map(
                            (p) => DropdownMenuItem<String>(
                              value: p['id'].toString(),
                              child: Text(
                                p['title'].toString(),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          final item =
                              plans.where((p) => p['id'] == value).toList();
                          setState(
                            () => planId =
                                value == null || value.isEmpty ? null : value,
                          );
                          if (item.isNotEmpty && title.text.trim().isEmpty) {
                            title.text = item.first['title'].toString();
                          }
                        },
                      ),
                    const Gap.sm(),
                    const Text(
                      'Ao vincular um item do plano, o MotoCare atualiza automaticamente a última realização e recalcula o próximo prazo.',
                      style: MotoCareText.tabularCaption,
                    ),
                    const Gap.md(),
                    AppTextField(
                      label: 'Serviço realizado *',
                      controller: title,
                      hint: 'Ex.: Troca de óleo',
                      prefixIcon: Icons.build_outlined,
                    ),
                    const Gap.md(),
                    AppTextField(
                      label: 'Descrição',
                      controller: description,
                      hint: 'Peças, oficina, observações',
                      prefixIcon: Icons.notes,
                    ),
                    const Gap.md(),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'Custo (R\$)',
                            hint: '0,00',
                            controller: cost,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            prefixIcon: Icons.payments_outlined,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppTextField(
                            label: 'Odômetro (km) *',
                            controller: mileage,
                            keyboardType: TextInputType.number,
                            prefixIcon: Icons.speed,
                          ),
                        ),
                      ],
                    ),
                    const Gap.md(),
                    TftCard(
                      backgroundColor: tft.surfaceElevated,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      onTap: () => _pickDate(future: false),
                      child: Row(
                        children: [
                          Icon(Icons.event, color: tft.accent, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'DATA DA MANUTENÇÃO',
                                  style: MotoCareText.overline,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  dateBr(date),
                                  style: MotoCareText.tabularBody,
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.edit_calendar, color: tft.textSecondary),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text('PRÓXIMA REVISÃO (OPCIONAL)', style: MotoCareText.overline),
              const SizedBox(height: 10),
              TftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (planId != null) ...[
                      Text(
                        'Este serviço está vinculado ao plano preventivo. O próximo prazo do item do plano será recalculado automaticamente; preencha abaixo apenas se quiser também um lembrete manual extra.',
                        style: MotoCareText.tabularCaption.copyWith(
                          color: tft.statusOk,
                        ),
                      ),
                      const Gap.md(),
                    ],
                    AppTextField(
                      label: 'Intervalo até a próxima (km)',
                      controller: intervalKm,
                      hint: 'Ex.: 3000',
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.repeat,
                    ),
                    const Gap.sm(),
                    AppButton.secondary(
                      label: 'Calcular próxima quilometragem',
                      onPressed: _calculateNextMileage,
                      icon: Icons.calculate_outlined,
                    ),
                    const Gap.md(),
                    AppTextField(
                      label: 'Odômetro da próxima revisão (km)',
                      controller: nextKm,
                      hint: 'Ex.: 28000',
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.speed,
                    ),
                    const Gap.md(),
                    TftCard(
                      backgroundColor: tft.surfaceElevated,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      onTap: () => _pickDate(future: true),
                      child: Row(
                        children: [
                          Icon(
                            Icons.event_available,
                            color: tft.accent,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'PRÓXIMA DATA',
                                  style: MotoCareText.overline,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  nextDate == null
                                      ? 'Não definida'
                                      : dateBr(nextDate!),
                                  style: MotoCareText.tabularBody,
                                ),
                              ],
                            ),
                          ),
                          if (nextDate != null)
                            IconButton(
                              tooltip: 'Limpar data',
                              icon: const Icon(Icons.close),
                              onPressed: () => setState(() => nextDate = null),
                            )
                          else
                            Icon(Icons.add, color: tft.textSecondary),
                        ],
                      ),
                    ),
                    const Gap.sm(),
                    Text(
                      'O aplicativo avisa quando faltar até ${selectedBike?.alertKm ?? 500} km ou ${selectedBike?.alertDays ?? 15} dias, ou se o prazo estiver vencido.',
                      style: MotoCareText.tabularCaption,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              AppButton(
                label: widget.record == null
                    ? 'Salvar manutenção'
                    : 'Salvar alterações',
                onPressed: saving ? null : _save,
                isLoading: saving,
                icon: Icons.save_outlined,
              ),
              const Gap.sm(),
              AppButton.text(
                label: 'Cancelar',
                onPressed: saving ? null : () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
