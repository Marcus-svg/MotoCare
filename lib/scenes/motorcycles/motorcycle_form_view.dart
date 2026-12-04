import 'package:carteira_design_system/carteira_design_system.dart';
import 'package:flutter/material.dart';

import '../../catalog/popular_motorcycles.dart';
import '../../core/result.dart';
import '../../ui/tft_ui.dart';
import '../catalog/catalog_factory.dart';
import '../catalog/popular_motorcycles_view.dart';
import 'motorcycle_form_view_model.dart';

class MotorcycleFormView extends StatefulWidget {
  const MotorcycleFormView({
    required this.viewModel,
    this.ownsViewModel = false,
    super.key,
  });

  final MotorcycleFormViewModel viewModel;
  final bool ownsViewModel;

  @override
  State<MotorcycleFormView> createState() => _MotorcycleFormViewState();
}

class _MotorcycleFormViewState extends State<MotorcycleFormView> {
  late final TextEditingController brand;
  late final TextEditingController model;
  late final TextEditingController year;
  late final TextEditingController plate;
  late final TextEditingController mileage;
  late final TextEditingController notes;
  late final TextEditingController variant;
  late final TextEditingController averageKm;
  late final TextEditingController alertKm, alertDays;

  @override
  void initState() {
    super.initState();
    final vm = widget.viewModel;
    brand = TextEditingController(text: vm.initialBrand);
    model = TextEditingController(text: vm.initialModel);
    year = TextEditingController(text: vm.initialYear);
    plate = TextEditingController(text: vm.initialPlate);
    mileage = TextEditingController(text: vm.initialMileage);
    notes = TextEditingController(text: vm.initialNotes);
    variant = TextEditingController(text: vm.initialVariant);
    averageKm = TextEditingController(text: vm.initialAvgKm);
    alertKm = TextEditingController(text: vm.initialAlertKm);
    alertDays = TextEditingController(text: vm.initialAlertDays);
  }

  @override
  void dispose() {
    for (final controller in [
      brand,
      model,
      year,
      plate,
      mileage,
      notes,
      variant,
      averageKm,
      alertKm,
      alertDays,
    ]) {
      controller.dispose();
    }
    if (widget.ownsViewModel) widget.viewModel.dispose();
    super.dispose();
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickFromCatalog() async {
    final selection = await Navigator.of(context).push<CatalogSelection>(
      MaterialPageRoute(builder: (_) => CatalogFactory.make()),
    );
    if (selection?.model != null && mounted) {
      brand.text = selection!.model!.brand;
      model.text = selection.model!.model;
    }
  }

  Future<void> _save() async {
    final result = await widget.viewModel.save(
      brand: brand.text,
      model: model.text,
      yearText: year.text,
      plate: plate.text,
      mileageText: mileage.text,
      notes: notes.text,
      variant: variant.text,
      avgKmText: averageKm.text,
      alertKmText: alertKm.text,
      alertDaysText: alertDays.text,
    );
    if (!mounted) return;
    switch (result) {
      case Success():
        Navigator.of(context).pop(true);
      case Failure(:final message):
        _message(message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final tft = context.tft;
    return AppScaffold(
      title: vm.isEditing ? 'Editar motocicleta' : 'Adicionar à garagem',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: ListenableBuilder(
            listenable: vm,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.only(top: 12, bottom: 48),
              children: [
                const Text('IDENTIFICAÇÃO DA MOTO', style: MotoCareText.overline),
                const SizedBox(height: 10),
                TftCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      OutlinedButton.icon(
                        key: const Key('open_catalog_button'),
                        onPressed: vm.saving ? null : _pickFromCatalog,
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: tft.accent.withValues(alpha: 0.45),
                          ),
                        ),
                        icon: Icon(Icons.search, color: tft.accent),
                        label: Text(
                          'Escolher no catálogo Brasil (${PopularMotorcycles.items.length} modelos)',
                        ),
                      ),
                      const Gap.md(),
                      AppTextField(
                        key: const Key('bike_brand'),
                        label: 'Marca *',
                        controller: brand,
                        hint: 'Ex.: Honda, Yamaha, Bajaj, Royal Enfield, BMW...',
                        prefixIcon: Icons.factory_outlined,
                      ),
                      const Gap.md(),
                      AppTextField(
                        key: const Key('bike_model'),
                        label: 'Modelo *',
                        controller: model,
                        hint: 'Ex.: CG 160, MT-03, Dominar 400, Meteor 350...',
                        prefixIcon: Icons.two_wheeler,
                      ),
                      const Gap.md(),
                      AppTextField(
                        label: 'Versão (opcional)',
                        controller: variant,
                        hint: 'Ex.: ABS, EX, Titan, Adventure, Standard',
                        prefixIcon: Icons.tune,
                      ),
                      const Gap.md(),
                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              label: 'Ano *',
                              controller: year,
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.calendar_month_outlined,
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
                      AppTextField(
                        label: 'Placa (opcional)',
                        controller: plate,
                        hint: 'ABC1D23',
                        prefixIcon: Icons.badge_outlined,
                      ),
                      const Gap.md(),
                      AppTextField(
                        label: 'Observações (opcional)',
                        controller: notes,
                        hint: 'Cor, apelido ou detalhes',
                        prefixIcon: Icons.notes,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'PERFIL DE USO E ALERTAS',
                  style: MotoCareText.overline,
                ),
                const SizedBox(height: 10),
                TftCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: vm.usage,
                        decoration: const InputDecoration(
                          labelText: 'Tipo de uso',
                        ),
                        items: const [
                          DropdownMenuItem(value: 'urban', child: Text('Urbano')),
                          DropdownMenuItem(
                            value: 'intense',
                            child: Text('Uso intenso / trabalho'),
                          ),
                          DropdownMenuItem(
                            value: 'mixed',
                            child: Text('Cidade e estrada'),
                          ),
                          DropdownMenuItem(
                            value: 'occasional',
                            child: Text('Ocasional'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) vm.setUsage(v);
                        },
                      ),
                      const Gap.md(),
                      DropdownButtonFormField<String>(
                        initialValue: vm.historyStatus,
                        decoration: const InputDecoration(
                          labelText: 'Histórico de manutenção',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'complete',
                            child: Text('Tenho histórico completo'),
                          ),
                          DropdownMenuItem(
                            value: 'partial',
                            child: Text('Conheço parte do histórico'),
                          ),
                          DropdownMenuItem(
                            value: 'unknown',
                            child: Text('Desconheço o histórico'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) vm.setHistoryStatus(v);
                        },
                      ),
                      const Gap.md(),
                      AppTextField(
                        label: 'Rodagem mensal estimada (km)',
                        controller: averageKm,
                        keyboardType: TextInputType.number,
                        hint: '0 para desconhecido',
                        prefixIcon: Icons.route,
                      ),
                      const Gap.md(),
                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              label: 'Avisar antes (km)',
                              controller: alertKm,
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.notifications_active_outlined,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AppTextField(
                              label: 'Avisar antes (dias)',
                              controller: alertDays,
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.event,
                            ),
                          ),
                        ],
                      ),
                      const Gap.sm(),
                      const Text(
                        'Manutenções programadas somente são consideradas em dia após confirmar histórico e intervalos do manual.',
                        style: MotoCareText.tabularCaption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: vm.isEditing
                      ? 'Salvar alterações'
                      : 'Adicionar à garagem',
                  onPressed: vm.saving ? null : _save,
                  isLoading: vm.saving,
                  icon: Icons.check_circle_outline,
                ),
                const Gap.sm(),
                AppButton.text(
                  label: 'Cancelar',
                  onPressed: vm.saving ? null : () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
