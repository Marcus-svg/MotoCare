import 'package:carteira_design_system/carteira_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/pro_repository.dart';
import '../../models/motorcycle.dart';
import '../../ui/tft_ui.dart';

const inspectionPoints = <String, String>{
  'pneus': 'Pneus: pressão, desgaste e danos',
  'freios': 'Freios: acionamento e condição',
  'luzes': 'Farol, lanterna, setas e buzina',
  'fluidos': 'Fluidos e sinais de vazamento',
  'corrente': 'Corrente/transmissão (se aplicável)',
  'comandos': 'Acelerador, embreagem e comandos',
  'descanso': 'Descanso lateral e fixações',
};

class InspectionView extends StatefulWidget {
  const InspectionView({
    required this.repo,
    required this.bike,
    required this.email,
    super.key,
  });

  final ProRepository repo;
  final Motorcycle bike;
  final String email;

  @override
  State<InspectionView> createState() => _InspectionViewState();
}

class _InspectionViewState extends State<InspectionView> {
  final statuses = {for (final k in inspectionPoints.keys) k: 'unknown'};
  final notes = TextEditingController();
  final mileage = TextEditingController();
  final queue = const InspectionDraftQueue();
  bool saving = false;

  @override
  void initState() {
    super.initState();
    mileage.text = widget.bike.mileage.toString();
  }

  @override
  void dispose() {
    mileage.dispose();
    notes.dispose();
    super.dispose();
  }

  void _message(String s) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  }

  RecordMap? _buildRecord() {
    final km = int.tryParse(mileage.text.trim());
    if (km == null || km < 0) {
      _message('Quilometragem inválida.');
      return null;
    }
    final now = DateTime.now();
    final date =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    return {
      'motorcycleId': widget.bike.id,
      'date': date,
      'mileage': km,
      'notes': notes.text.trim(),
      'items': [
        for (final e in statuses.entries) {'key': e.key, 'status': e.value},
      ],
    };
  }

  Future<void> _save({required bool offline}) async {
    final rec = _buildRecord();
    if (rec == null) return;
    setState(() => saving = true);
    try {
      if (offline) {
        await queue.save(widget.email, widget.bike.id, rec);
        _message(
          'Rascunho salvo no dispositivo. Envie quando tiver conexão.',
        );
      } else {
        await widget.repo.save('inspections', rec);
        _message('Inspeção registrada no servidor.');
      }
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) _message('$e. Você pode salvar um rascunho offline.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tft = context.tft;
    return AppScaffold(
      title: 'Checklist pré-pilotagem',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.only(top: 12, bottom: 48),
            children: [
              const Text('VERIFICAÇÃO VISUAL', style: MotoCareText.overline),
              const SizedBox(height: 4),
              Text(
                widget.bike.label,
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
                  accentColor: switch (statuses[item.key]) {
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
                        initialValue: statuses[item.key],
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
                            setState(() => statuses[item.key] = s);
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
                isLoading: saving,
                onPressed: saving ? null : () => _save(offline: false),
              ),
              const SizedBox(height: 10),
              AppButton.secondary(
                label: 'Salvar rascunho offline',
                icon: Icons.save_outlined,
                onPressed: saving ? null : () => _save(offline: true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
