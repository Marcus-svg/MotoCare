import 'package:carteira_design_system/carteira_design_system.dart';
import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/result.dart';
import '../../models/maintenance_record.dart';
import '../../ui/tft_ui.dart';
import 'maintenance_form_view_model.dart';

class MaintenanceFormView extends StatefulWidget {
  const MaintenanceFormView({
    required this.viewModel,
    this.ownsViewModel = false,
    super.key,
  });

  final MaintenanceFormViewModel viewModel;
  final bool ownsViewModel;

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

  @override
  void initState() {
    super.initState();
    final vm = widget.viewModel;
    title = TextEditingController(text: vm.initialTitle);
    description = TextEditingController(text: vm.initialDescription);
    cost = TextEditingController(text: vm.initialCost);
    mileage = TextEditingController(text: vm.initialMileage);
    nextKm = TextEditingController(text: vm.initialNextKm);
    intervalKm = TextEditingController();
    _loadInitialPlans();
  }

  Future<void> _loadInitialPlans() async {
    final suggestedTitle = await widget.viewModel.loadPlans();
    if (mounted &&
        suggestedTitle != null &&
        title.text.trim().isEmpty) {
      title.text = suggestedTitle;
    }
  }

  @override
  void dispose() {
    for (final c in [title, description, cost, mileage, nextKm, intervalKm]) {
      c.dispose();
    }
    if (widget.ownsViewModel) widget.viewModel.dispose();
    super.dispose();
  }

  void _show(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _pickDate({required bool future}) async {
    final vm = widget.viewModel;
    final initial = future
        ? (vm.nextDate ?? DateTime.now().add(const Duration(days: 30)))
        : vm.date;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      if (future) {
        vm.setNextDate(picked);
      } else {
        vm.setDate(picked);
      }
    }
  }

  void _calculateNextMileage() {
    final result = widget.viewModel.calculateNextMileage(
      mileageText: mileage.text,
      intervalText: intervalKm.text,
    );
    switch (result) {
      case Success(:final value):
        nextKm.text = value.toString();
        _show('Próxima revisão calculada: ${kmBr(value)} km.');
      case Failure(:final message):
        _show(message);
    }
  }

  Future<void> _save() async {
    final result = await widget.viewModel.save(
      title: title.text,
      description: description.text,
      costText: cost.text,
      mileageText: mileage.text,
      nextKmText: nextKm.text,
    );
    if (!mounted) return;
    switch (result) {
      case Success():
        Navigator.of(context).pop(true);
      case Failure(:final message):
        _show(message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final tft = context.tft;
    return AppScaffold(
      title: vm.isEditing ? 'Editar manutenção' : 'Nova manutenção',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: ListenableBuilder(
            listenable: vm,
            builder: (context, _) {
              final selectedBike = vm.selectedBike;
              return ListView(
                padding: const EdgeInsets.only(top: 12, bottom: 48),
                children: [
                  const Text('DADOS DO SERVIÇO', style: MotoCareText.overline),
                  const SizedBox(height: 10),
                  TftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (vm.motorcycles.length > 1) ...[
                          DropdownButtonFormField<String>(
                            initialValue: vm.bikeId,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Motocicleta',
                            ),
                            items: vm.motorcycles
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
                              if (v != null) vm.selectBike(v);
                            },
                          ),
                          const Gap.md(),
                        ] else if (selectedBike != null) ...[
                          Row(
                            children: [
                              Icon(
                                Icons.two_wheeler,
                                size: 18,
                                color: tft.accent,
                              ),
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
                          initialValue: vm.category,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Categoria',
                          ),
                          items: MaintenanceRecord.categories
                              .map(
                                (c) =>
                                    DropdownMenuItem(value: c, child: Text(c)),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) vm.setCategory(v);
                          },
                        ),
                        const Gap.md(),
                        if (vm.plansLoading)
                          const LinearProgressIndicator()
                        else
                          DropdownButtonFormField<String>(
                            key: ValueKey('plan_${vm.bikeId}'),
                            initialValue:
                                vm.plans.any((p) => p['id'] == vm.planId)
                                    ? vm.planId
                                    : '',
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Vincular ao plano preventivo',
                            ),
                            items: [
                              const DropdownMenuItem(
                                value: '',
                                child: Text('Nenhum item (serviço avulso)'),
                              ),
                              ...vm.plans.map(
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
                              final suggested = vm.selectPlan(value);
                              if (suggested != null &&
                                  title.text.trim().isEmpty) {
                                title.text = suggested;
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
                                keyboardType:
                                    const TextInputType.numberWithOptions(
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
                                      dateBr(vm.date),
                                      style: MotoCareText.tabularBody,
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.edit_calendar,
                                color: tft.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'PRÓXIMA REVISÃO (OPCIONAL)',
                    style: MotoCareText.overline,
                  ),
                  const SizedBox(height: 10),
                  TftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (vm.planId != null) ...[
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
                                      vm.nextDate == null
                                          ? 'Não definida'
                                          : dateBr(vm.nextDate!),
                                      style: MotoCareText.tabularBody,
                                    ),
                                  ],
                                ),
                              ),
                              if (vm.nextDate != null)
                                IconButton(
                                  tooltip: 'Limpar data',
                                  icon: const Icon(Icons.close),
                                  onPressed: () => vm.setNextDate(null),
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
                    label: vm.isEditing
                        ? 'Salvar alterações'
                        : 'Salvar manutenção',
                    onPressed: vm.saving ? null : _save,
                    isLoading: vm.saving,
                    icon: Icons.save_outlined,
                  ),
                  const Gap.sm(),
                  AppButton.text(
                    label: 'Cancelar',
                    onPressed: vm.saving ? null : () => Navigator.pop(context),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
