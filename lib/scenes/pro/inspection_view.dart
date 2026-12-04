import 'package:carteira_design_system/carteira_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/result.dart';
import '../../ui/tft_ui.dart';
import 'inspection_view_model.dart';

class InspectionView extends StatefulWidget {
  const InspectionView({
    required this.viewModel,
    this.ownsViewModel = false,
    super.key,
  });

  final InspectionViewModel viewModel;
  final bool ownsViewModel;

  @override
  State<InspectionView> createState() => _InspectionViewState();
}

class _InspectionViewState extends State<InspectionView> {
  final notes = TextEditingController();
  late final TextEditingController mileage;

  @override
  void initState() {
    super.initState();
    mileage = TextEditingController(
      text: widget.viewModel.bike.mileage.toString(),
    );
  }

  @override
  void dispose() {
    mileage.dispose();
    notes.dispose();
    if (widget.ownsViewModel) widget.viewModel.dispose();
    super.dispose();
  }

  void _message(String s) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  }

  Future<void> _save({required bool offline}) async {
    final result = await widget.viewModel.save(
      mileageText: mileage.text,
      notes: notes.text,
      offline: offline,
    );
    if (!mounted) return;
    switch (result) {
      case Success(:final value):
        HapticFeedback.mediumImpact();
        _message(value);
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
      title: 'Checklist pré-pilotagem',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListenableBuilder(
            listenable: vm,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.only(top: 12, bottom: 48),
              children: [
                const Text('VERIFICAÇÃO VISUAL', style: MotoCareText.overline),
                const SizedBox(height: 4),
                Text(
                  vm.bike.label,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TftCard(
                  accentColor: tft.statusWarning,
                  child: const Text(
                    'Uma verificação visual não substitui inspeção profissional. Se identificar problema em freios, pneus, comandos ou vazamentos, não pilote até avaliar.',
                    style: MotoCareText.tabularCaption,
                  ),
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'Quilometragem atual',
                  controller: mileage,
                  keyboardType: TextInputType.number,
                  prefixIcon: Icons.speed,
                ),
                const SizedBox(height: 14),
                for (final item in inspectionPoints.entries) ...[
                  TftCard(
                    accentColor: switch (vm.statusFor(item.key)) {
                      'ok' => tft.statusOk,
                      'attention' => tft.statusWarning,
                      _ => tft.statusUnknown,
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.value,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          initialValue: vm.statusFor(item.key),
                          isExpanded: true,
                          items: const [
                            DropdownMenuItem(
                              value: 'unknown',
                              child: Text('Não verificado'),
                            ),
                            DropdownMenuItem(
                              value: 'ok',
                              child: Text('Conferido, sem problema aparente'),
                            ),
                            DropdownMenuItem(
                              value: 'attention',
                              child: Text('Precisa de atenção'),
                            ),
                          ],
                          onChanged: (s) {
                            if (s != null) {
                              HapticFeedback.selectionClick();
                              vm.setStatus(item.key, s);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                AppTextField(
                  label: 'Observações',
                  controller: notes,
                  maxLines: 3,
                  prefixIcon: Icons.notes,
                ),
                const SizedBox(height: 20),
                AppButton(
                  label: 'Registrar inspeção',
                  icon: Icons.cloud_upload,
                  isLoading: vm.saving,
                  onPressed: vm.saving ? null : () => _save(offline: false),
                ),
                const SizedBox(height: 10),
                AppButton.secondary(
                  label: 'Salvar rascunho offline',
                  icon: Icons.save_outlined,
                  onPressed: vm.saving ? null : () => _save(offline: true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
