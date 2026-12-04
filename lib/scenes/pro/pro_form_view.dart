import 'package:carteira_design_system/carteira_design_system.dart';
import 'package:flutter/material.dart';

import '../../core/result.dart';
import '../../ui/tft_ui.dart';
import 'pro_form_view_model.dart';

/// Formulários reutilizáveis dirigidos por [ProFormViewModel].
class ProFormView extends StatefulWidget {
  const ProFormView({
    required this.viewModel,
    this.ownsViewModel = false,
    super.key,
  });

  final ProFormViewModel viewModel;
  final bool ownsViewModel;

  @override
  State<ProFormView> createState() => _ProFormViewState();
}

class _ProFormViewState extends State<ProFormView> {
  late final Map<String, TextEditingController> inputs;

  @override
  void initState() {
    super.initState();
    final vm = widget.viewModel;
    inputs = {
      for (final f in vm.fields)
        f.key: TextEditingController(text: vm.initialValue(f)),
    };
  }

  @override
  void dispose() {
    for (final c in inputs.values) {
      c.dispose();
    }
    if (widget.ownsViewModel) widget.viewModel.dispose();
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
    if (date != null && mounted) {
      setState(() => input.text = ProFormViewModel.formatDateIso(date));
    }
  }

  Future<void> _save() async {
    final values = {
      for (final e in inputs.entries) e.key: e.value.text,
    };
    final result = await widget.viewModel.save(values);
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
    return AppScaffold(
      title: vm.title,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 660),
          child: ListenableBuilder(
            listenable: vm,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.only(top: 12, bottom: 48),
              children: [
                const Text('MOTOCICLETA', style: MotoCareText.overline),
                const SizedBox(height: 4),
                Text(
                  vm.bike.label,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                if (vm.resource == 'plans') ...[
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
                      for (final f in vm.fields) ...[
                        TextField(
                          controller: inputs[f.key],
                          maxLines: f.kind == FieldKind.multiline ? 3 : 1,
                          keyboardType: switch (f.kind) {
                            FieldKind.number => TextInputType.number,
                            FieldKind.decimal =>
                              const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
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
                      if (vm.resource == 'fuels')
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Enchi o tanque completamente'),
                          subtitle: const Text(
                            'O consumo só é calculado entre abastecimentos completos.',
                          ),
                          value: vm.fullTank,
                          onChanged: vm.setFullTank,
                        ),
                      if (vm.resource == 'parts')
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Compatibilidade confirmada por mim'),
                          subtitle: const Text(
                            'O MotoCare não valida códigos de peças automaticamente.',
                          ),
                          value: vm.confirmed,
                          onChanged: vm.setConfirmed,
                        ),
                      if (vm.resource == 'quotes')
                        DropdownButtonFormField<String>(
                          initialValue: vm.quoteStatus,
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
                          onChanged: vm.setQuoteStatus,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: 'Salvar ${vm.title}',
                  icon: Icons.save_outlined,
                  isLoading: vm.saving,
                  onPressed: vm.saving ? null : _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
