import 'package:carteira_design_system/carteira_design_system.dart';
import 'package:flutter/material.dart';

import '../../catalog/popular_motorcycles.dart';
import '../../core/garage_controller.dart';
import '../../models/motorcycle.dart';
import '../../ui/tft_ui.dart';
import '../catalog/popular_motorcycles_view.dart';

class MotorcycleFormView extends StatefulWidget {
  const MotorcycleFormView({
    required this.garage,
    this.bike,
    this.preset,
    super.key,
  });

  final GarageController garage;
  final Motorcycle? bike;
  final PopularMotorcycle? preset;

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
  late String usage, historyStatus;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final bike = widget.bike;
    brand = TextEditingController(
      text: widget.preset?.brand ?? bike?.brand ?? '',
    );
    model = TextEditingController(
      text: widget.preset?.model ?? bike?.model ?? '',
    );
    year = TextEditingController(
      text: (bike?.year ?? DateTime.now().year).toString(),
    );
    plate = TextEditingController(text: bike?.plate ?? '');
    mileage = TextEditingController(text: (bike?.mileage ?? 0).toString());
    notes = TextEditingController(text: bike?.notes ?? '');
    variant = TextEditingController(text: bike?.variant ?? '');
    averageKm = TextEditingController(text: (bike?.avgKmMonth ?? 0).toString());
    alertKm = TextEditingController(text: (bike?.alertKm ?? 500).toString());
    alertDays = TextEditingController(text: (bike?.alertDays ?? 15).toString());
    usage = bike?.usage ?? 'urban';
    historyStatus = bike?.historyStatus ?? 'unknown';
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
    super.dispose();
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickFromCatalog() async {
    final selection = await Navigator.of(context).push<CatalogSelection>(
      MaterialPageRoute(builder: (_) => const PopularMotorcyclesView()),
    );
    if (selection?.model != null && mounted) {
      setState(() {
        brand.text = selection!.model!.brand;
        model.text = selection.model!.model;
      });
    }
  }

  Future<void> _save() async {
    final bike = widget.bike;
    final brandText = brand.text.trim();
    final modelText = model.text.trim();
    if (brandText.length < 2) {
      _message('Informe a marca da motocicleta.');
      return;
    }
    if (modelText.isEmpty) {
      _message('Informe o modelo da motocicleta.');
      return;
    }
    final yearValue = int.tryParse(year.text.trim());
    final mileageValue = int.tryParse(mileage.text.trim());
    if (yearValue == null ||
        yearValue < 1900 ||
        yearValue > DateTime.now().year + 1) {
      _message('Informe um ano válido.');
      return;
    }
    if (mileageValue == null || mileageValue < 0) {
      _message('Informe a quilometragem atual.');
      return;
    }
    final avg = int.tryParse(averageKm.text.trim());
    if (avg == null || avg < 0 || avg > 20000) {
      _message('Informe rodagem mensal válida (0 se desconhecida).');
      return;
    }
    final kmAlert = int.tryParse(alertKm.text.trim());
    final dayAlert = int.tryParse(alertDays.text.trim());
    if (kmAlert == null ||
        kmAlert < 0 ||
        kmAlert > 10000 ||
        dayAlert == null ||
        dayAlert < 0 ||
        dayAlert > 365) {
      _message('Antecedência de alertas inválida.');
      return;
    }
    final saved = Motorcycle(
      id: bike?.id ?? '',
      brand: brandText,
      model: modelText,
      year: yearValue,
      plate: plate.text.trim().toUpperCase(),
      mileage: mileageValue,
      notes: notes.text.trim(),
      variant: variant.text.trim(),
      usage: usage,
      historyStatus: historyStatus,
      avgKmMonth: avg,
      alertKm: kmAlert,
      alertDays: dayAlert,
      acquiredAt: bike?.acquiredAt,
    );
    setState(() => saving = true);
    try {
      await widget.garage.saveBike(saved);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) _message('Não foi possível salvar: $e');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tft = context.tft;
    return AppScaffold(
      title: widget.bike == null ? 'Adicionar à garagem' : 'Editar motocicleta',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: ListView(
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
                      onPressed: saving ? null : _pickFromCatalog,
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
              const Text('PERFIL DE USO E ALERTAS', style: MotoCareText.overline),
              const SizedBox(height: 10),
              TftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: usage,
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
                        if (v != null) setState(() => usage = v);
                      },
                    ),
                    const Gap.md(),
                    DropdownButtonFormField<String>(
                      initialValue: historyStatus,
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
                        if (v != null) setState(() => historyStatus = v);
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
                label: widget.bike == null
                    ? 'Adicionar à garagem'
                    : 'Salvar alterações',
                onPressed: saving ? null : _save,
                isLoading: saving,
                icon: Icons.check_circle_outline,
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
