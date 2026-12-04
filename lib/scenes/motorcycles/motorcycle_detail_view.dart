import 'package:carteira_design_system/carteira_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/formatters.dart';
import '../../core/garage_controller.dart';
import '../../core/pro_repository.dart';
import '../../models/motorcycle.dart';
import '../../ui/tft_ui.dart';
import 'motorcycle_form_view.dart';

/// Página de ficha completa da motocicleta com evolução do odômetro e fontes oficiais.
class MotorcycleDetailView extends StatefulWidget {
  const MotorcycleDetailView({
    required this.garage,
    required this.bikeId,
    super.key,
  });

  final GarageController garage;
  final String bikeId;

  @override
  State<MotorcycleDetailView> createState() => _MotorcycleDetailViewState();
}

class _MotorcycleDetailViewState extends State<MotorcycleDetailView> {
  late final ProRepository repo;
  List<RecordMap> history = [];
  RecordMap guide = {};
  bool loading = true;

  Motorcycle? get bike => widget.garage.motorcycles
      .where((b) => b.id == widget.bikeId)
      .firstOrNull;

  @override
  void initState() {
    super.initState();
    repo = ProRepository(widget.garage.repo.api);
    widget.garage.addListener(_refresh);
    _loadExtras();
  }

  @override
  void dispose() {
    widget.garage.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _loadExtras() async {
    setState(() => loading = true);
    try {
      final results = await Future.wait<dynamic>([
        repo.mileageHistory(widget.bikeId),
        repo.guide(widget.bikeId),
      ]);
      if (!mounted) return;
      setState(() {
        history = results[0] as List<RecordMap>;
        guide = results[1] as RecordMap;
        loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _updateOdometer(Motorcycle current) async {
    final newKm = await showOdometerUpdateSheet(context, current);
    if (newKm == null || !mounted) return;
    try {
      await widget.garage.saveBike(current.copyWith(mileage: newKm));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Odômetro atualizado para ${kmBr(newKm)} km.')),
        );
        await _loadExtras();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erro ao atualizar: $e')));
      }
    }
  }

  Future<void> _editBike(Motorcycle current) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            MotorcycleFormView(garage: widget.garage, bike: current),
      ),
    );
    if (saved == true && mounted) {
      HapticFeedback.mediumImpact();
      await _loadExtras();
    }
  }

  Future<void> _openExternal(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Link oficial indisponível para esta marca.'),
          ),
        );
      }
      return;
    }
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o link.')),
      );
    }
  }

  String _usageLabel(String usage) => switch (usage) {
    'intense' => 'Uso intenso / trabalho',
    'mixed' => 'Cidade e estrada',
    'occasional' => 'Ocasional',
    _ => 'Urbano',
  };

  String _historyLabel(String status) => switch (status) {
    'complete' => 'Histórico completo',
    'partial' => 'Histórico parcial',
    _ => 'Histórico desconhecido',
  };

  String _formatDate(String raw) {
    final parsed = DateTime.tryParse(raw);
    return parsed == null ? raw : dateBr(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final current = bike;
    final tft = context.tft;

    if (current == null) {
      return const AppScaffold(
        title: 'Ficha da moto',
        body: StateView.empty(
          message: 'Motocicleta não encontrada.',
          icon: Icons.two_wheeler,
        ),
      );
    }

    final manualUrl = guide['officialManualUrl']?.toString() ?? '';
    final recallUrl = guide['recallUrl']?.toString() ?? '';
    final totalDelta = history.length >= 2
        ? ((history.last['mileage'] as num).toInt() -
              (history.first['mileage'] as num).toInt())
        : 0;

    return AppScaffold(
      title: 'Ficha da moto',
      actions: [
        IconButton(
          tooltip: 'Editar motocicleta',
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => _editBike(current),
        ),
      ],
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: RefreshIndicator(
            onRefresh: _loadExtras,
            child: ListView(
              padding: const EdgeInsets.only(top: 12, bottom: 48),
              children: [
                TftOdometerCluster(
                  bike: current,
                  statusState: current.historyStatus == 'complete'
                      ? 'ok'
                      : 'unknown',
                  statusLabel: _historyLabel(current.historyStatus),
                  onUpdateMileage: () => _updateOdometer(current),
                ),
                const SizedBox(height: 16),
                const Text('PERFIL CADASTRADO', style: MotoCareText.overline),
                const SizedBox(height: 10),
                TftCard(
                  child: Column(
                    children: [
                      _specRow('Marca / Modelo', current.label),
                      Divider(color: tft.border, height: 22),
                      _specRow('Ano', '${current.year}'),
                      if (current.plate.isNotEmpty) ...[
                        Divider(color: tft.border, height: 22),
                        _specRow('Placa', current.plate),
                      ],
                      Divider(color: tft.border, height: 22),
                      _specRow('Tipo de uso', _usageLabel(current.usage)),
                      Divider(color: tft.border, height: 22),
                      _specRow(
                        'Rodagem estimada',
                        current.avgKmMonth > 0
                            ? '${kmBr(current.avgKmMonth)} km/mês'
                            : 'Não informada',
                      ),
                      Divider(color: tft.border, height: 22),
                      _specRow(
                        'Antecedência de alertas',
                        '${kmBr(current.alertKm)} km ou ${current.alertDays} dias',
                      ),
                      if (current.notes.isNotEmpty) ...[
                        Divider(color: tft.border, height: 22),
                        _specRow('Observações', current.notes),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'EVOLUÇÃO DO ODÔMETRO',
                  style: MotoCareText.overline,
                ),
                const SizedBox(height: 10),
                if (loading)
                  const TftCard(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  )
                else if (history.isEmpty)
                  const TftCard(
                    child: Text(
                      'Nenhuma leitura registrada ainda.',
                      style: MotoCareText.tabularCaption,
                    ),
                  )
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: MetricTile(
                          label: 'Leituras',
                          value: '${history.length}',
                          icon: Icons.timeline,
                          subtitle: 'Registros salvos',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: MetricTile(
                          label: 'Rodado no app',
                          value: '+${kmBr(totalDelta)} km',
                          icon: Icons.route,
                          iconColor: tft.statusOk,
                          subtitle: history.length >= 2
                              ? 'Desde ${_formatDate(history.first['date'].toString())}'
                              : 'Atualize o km para acompanhar',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TftCard(
                    child: Column(
                      children: [
                        for (var i = history.length - 1; i >= 0; i--) ...[
                          Builder(
                            builder: (_) {
                              final row = history[i];
                              final km = (row['mileage'] as num).toInt();
                              final prevKm = i > 0
                                  ? (history[i - 1]['mileage'] as num).toInt()
                                  : null;
                              final delta = prevKm == null ? null : km - prevKm;
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: i == history.length - 1
                                            ? tft.accent
                                            : tft.textMuted,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        _formatDate(row['date'].toString()),
                                        style: MotoCareText.tabularCaption
                                            .copyWith(color: tft.textPrimary),
                                      ),
                                    ),
                                    if (delta != null && delta > 0) ...[
                                      StatusBadge(
                                        label: '+${kmBr(delta)} km',
                                        color: tft.statusOk,
                                        showDot: false,
                                      ),
                                      const SizedBox(width: 10),
                                    ],
                                    Text(
                                      '${kmBr(km)} km',
                                      style: MotoCareText.tabularBody,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          if (i > 0) Divider(color: tft.border, height: 14),
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                const Text(
                  'MANUAIS E CONSULTA OFICIAL',
                  style: MotoCareText.overline,
                ),
                const SizedBox(height: 10),
                TftCard(
                  onTap: manualUrl.isEmpty
                      ? null
                      : () => _openExternal(manualUrl),
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: tft.accentSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.menu_book_outlined, color: tft.accent),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Manual oficial ${current.brand}',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              manualUrl.isEmpty
                                  ? 'Consulte diretamente o site oficial da fabricante'
                                  : 'Abrir portal oficial da fabricante',
                              style: MotoCareText.tabularCaption,
                            ),
                          ],
                        ),
                      ),
                      if (manualUrl.isNotEmpty)
                        Icon(Icons.open_in_new, color: tft.textSecondary),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TftCard(
                  onTap: recallUrl.isEmpty
                      ? null
                      : () => _openExternal(recallUrl),
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: tft.statusWarning.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.shield_outlined,
                          color: tft.statusWarning,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Consultar recall (Senatran)',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Portal oficial gov.br para verificação por chassi/placa',
                              style: MotoCareText.tabularCaption,
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.open_in_new, color: tft.textSecondary),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                AppButton.secondary(
                  label: 'Editar dados da motocicleta',
                  icon: Icons.edit_outlined,
                  onPressed: () => _editBike(current),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _specRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(label, style: MotoCareText.tabularCaption),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: MotoCareText.tabularBody.copyWith(fontSize: 14),
          ),
        ),
      ],
    );
  }
}
