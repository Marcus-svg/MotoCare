import 'dart:async';

import 'package:carteira_design_system/carteira_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/formatters.dart';
import '../../core/garage_controller.dart';
import '../../core/pro_insights.dart';
import '../../core/pro_repository.dart';
import '../../core/session_controller.dart';
import '../../models/motorcycle.dart';
import '../../ui/tft_ui.dart';
import 'file_view.dart';
import 'inspection_view.dart';
import 'pro_form_view.dart';

class ProHubView extends StatefulWidget {
  const ProHubView({
    required this.session,
    required this.garage,
    this.initialSection = 'home',
    super.key,
  });

  final SessionController session;
  final GarageController garage;
  final String initialSection;

  @override
  State<ProHubView> createState() => _ProHubViewState();
}

class _ProHubViewState extends State<ProHubView> {
  late final ProRepository repo;
  final drafts = const InspectionDraftQueue();
  late String section;
  bool busy = false;
  String? error;
  Map<String, List<RecordMap>> data = {};
  RecordMap guide = {};
  String? currentBikeId;
  final question = TextEditingController();
  RecordMap? lastAnswer;

  @override
  void initState() {
    super.initState();
    repo = ProRepository(widget.session.api);
    section = widget.initialSection;
    _load();
  }

  @override
  void dispose() {
    question.dispose();
    super.dispose();
  }

  Motorcycle? get bike => widget.garage.selectedBike;
  List<RecordMap> _items(String table) => data[table] ?? [];

  void _message(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Future<void> _load() async {
    final b = bike;
    if (b == null) {
      if (mounted) setState(() { data = {}; busy = false; });
      return;
    }
    setState(() {
      busy = true;
      error = null;
      currentBikeId = b.id;
    });
    try {
      const names = ['plans', 'inspections', 'fuels', 'quotes', 'parts', 'files'];
      final values = await Future.wait<dynamic>([
        for (final n in names) repo.list(n, b.id),
        repo.guide(b.id),
      ]);
      if (!mounted || currentBikeId != b.id) return;
      setState(() {
        data = {
          for (var i = 0; i < names.length; i++)
            names[i]: values[i] as List<RecordMap>,
        };
        guide = values.last as RecordMap;
      });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _openForm(String resource, [RecordMap? existing]) async {
    final b = bike;
    if (b == null) return;
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ProFormView(
          repo: repo,
          bike: b,
          resource: resource,
          existing: existing,
        ),
      ),
    );
    if (saved == true) {
      HapticFeedback.mediumImpact();
      _message('Registro salvo.');
      await _load();
    }
  }

  Future<void> _inspect() async {
    final b = bike;
    if (b == null) return;
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => InspectionView(
          repo: repo,
          bike: b,
          email: widget.session.email ?? '',
        ),
      ),
    );
    if (saved == true) await _load();
  }

  Future<void> _attach() async {
    final b = bike;
    if (b == null) return;
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => FileCaptureView(repo: repo, bike: b)),
    );
    if (ok == true) await _load();
  }

  Future<void> _remove(String table, RecordMap row) async {
    final agreed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Excluir registro?'),
        content: const Text('Esta ação não poderá ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: c.tft.statusOverdue,
            ),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (agreed != true) return;
    try {
      await repo.remove(table, row['id'].toString());
      await _load();
    } catch (e) {
      _message('Erro: $e');
    }
  }

  Future<void> _external(String value) async {
    final link = Uri.tryParse(value);
    if (link == null || link.scheme != 'https') {
      _message('Link indisponível.');
      return;
    }
    if (!await launchUrl(link, mode: LaunchMode.externalApplication)) {
      _message('Não foi possível abrir o link.');
    }
  }

  void _go(String key) {
    HapticFeedback.selectionClick();
    setState(() => section = key);
  }

  Widget _navCard(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback action, {
    Color? color,
  }) {
    final tft = context.tft;
    final iconColor = color ?? tft.accent;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TftCard(
        onTap: action,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 3),
                  Text(subtitle, style: MotoCareText.tabularCaption),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, color: tft.textSecondary),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tft = context.tft;
    const options = <String, String>{
      'home': 'Central MotoCare',
      'plans': 'Plano de manutenção',
      'inspections': 'Inspeções',
      'fuels': 'Abastecimentos',
      'quotes': 'Orçamentos',
      'parts': 'Peças cadastradas',
      'files': 'Comprovantes',
      'safety': 'Segurança e manuais',
      'assistant': 'Assistente',
      'reports': 'Relatório PDF',
    };
    return AppScaffold(
      title: options[section] ?? 'MotoCare Pro',
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          tooltip: 'Atualizar',
          onPressed: busy ? null : _load,
        ),
      ],
      bottom: section == 'home' || widget.initialSection != 'home'
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFF14171D),
                border: Border(top: BorderSide(color: tft.border)),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: TextButton.icon(
                    onPressed: () => _go('home'),
                    icon: const Icon(Icons.apps),
                    label: const Text('Ver todos os recursos'),
                  ),
                ),
              ),
            ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 940),
          child: bike == null
              ? const StateView.empty(
                  message:
                      'Cadastre uma moto na garagem para utilizar os recursos.',
                  icon: Icons.two_wheeler,
                )
              : busy
                  ? const StateView.loading(message: 'Carregando dados...')
                  : error != null
                      ? StateView.error(message: error!, onRetry: _load)
                      : _sectionBody(),
        ),
      ),
    );
  }

  Widget _sectionBody() => switch (section) {
    'plans' => _plans(),
    'inspections' => _inspections(),
    'fuels' => _fuels(),
    'quotes' => _quotes(),
    'parts' => _parts(),
    'files' => _files(),
    'safety' => _safety(),
    'assistant' => _assistant(),
    'reports' => _reports(),
    _ => _home(),
  };

  Widget _home() {
    final tft = context.tft;
    return ListView(
      padding: const EdgeInsets.only(top: 12, bottom: 32),
      children: [
        const Text('CENTRAL DE RECURSOS', style: MotoCareText.overline),
        const SizedBox(height: 4),
        Text(
          '${bike!.label} • ${bike!.year} • ${kmBr(bike!.mileage)} km',
          style: MotoCareText.tabularCaption.copyWith(
            fontSize: 14,
            color: tft.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        _navCard(
          'Plano de manutenção',
          'Conferir prazos, histórico e fonte de cada intervalo',
          Icons.event_available,
          () => _go('plans'),
        ),
        _navCard(
          'Inspeção pré-pilotagem',
          'Checklist prático de 7 pontos e rascunhos offline',
          Icons.fact_check_outlined,
          () => _go('inspections'),
          color: tft.statusOk,
        ),
        _navCard(
          'Abastecimento',
          'Consumo médio km/L e custo do combustível',
          Icons.local_gas_station_outlined,
          () => _go('fuels'),
        ),
        _navCard(
          'Orçamentos',
          'Compare oficinas, peças, mão de obra e garantias',
          Icons.request_quote_outlined,
          () => _go('quotes'),
          color: tft.statusWarning,
        ),
        _navCard(
          'Peças compatíveis',
          'Suas referências e fontes de conferência',
          Icons.settings_outlined,
          () => _go('parts'),
          color: tft.textSecondary,
        ),
        _navCard(
          'Fotos e comprovantes',
          'Notas fiscais, fotos de serviço e odômetro',
          Icons.photo_library_outlined,
          () => _go('files'),
        ),
        _navCard(
          'Segurança e manuais',
          'Consulta oficial de manuais e recall Senatran',
          Icons.shield_outlined,
          () => _go('safety'),
          color: tft.statusWarning,
        ),
        _navCard(
          'Assistente de manutenção',
          'Perguntas sobre seu histórico com respostas por regras',
          Icons.support_agent,
          () => _go('assistant'),
        ),
        _navCard(
          'Relatório para revenda',
          'Histórico em PDF com dados registrados',
          Icons.picture_as_pdf_outlined,
          () => _go('reports'),
          color: tft.statusOk,
        ),
      ],
    );
  }

  Widget _header(String overline, String title, String subtitle, VoidCallback onAdd) =>
      Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(overline, style: MotoCareText.overline),
            const SizedBox(height: 4),
            Text(title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 6),
            Text(subtitle, style: MotoCareText.tabularCaption),
            const SizedBox(height: 14),
            AppButton(
              label: 'Adicionar registro',
              icon: Icons.add,
              onPressed: onAdd,
            ),
          ],
        ),
      );

  Widget _row(
    String resource,
    RecordMap item, {
    String? title,
    String? subtitle,
    String? detail,
    String? trailingText,
    Color? accentColor,
    VoidCallback? open,
  }) {
    final tft = context.tft;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TftCard(
        accentColor: accentColor,
        onTap: open ?? () => _openForm(resource, item),
        padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title ??
                        item['title']?.toString() ??
                        item['name']?.toString() ??
                        item['shop']?.toString() ??
                        'Registro',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(subtitle, style: MotoCareText.tabularCaption),
                  ],
                  if (detail != null) ...[
                    const SizedBox(height: 2),
                    Text(detail, style: MotoCareText.tabularCaption),
                  ],
                ],
              ),
            ),
            if (trailingText != null) ...[
              const SizedBox(width: 8),
              Text(trailingText, style: MotoCareText.tabularBody),
            ],
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert, color: tft.textSecondary),
              onSelected: (action) {
                if (action == 'delete') {
                  _remove(resource, item);
                } else if (action == 'edit') {
                  _openForm(resource, item);
                }
              },
              itemBuilder: (_) => [
                if (resource != 'files' && resource != 'inspections')
                  const PopupMenuItem(value: 'edit', child: Text('Editar')),
                const PopupMenuItem(value: 'delete', child: Text('Excluir')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _plans() {
    final tft = context.tft;
    final rows = _items('plans');
    int count(String state) =>
        rows.where((x) => (x['due'] as Map?)?['state'] == state).length;

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        _header(
          'PLANO PREVENTIVO',
          'Plano de manutenção',
          'Prazos dependem do manual e do histórico. Inspeções não significam troca automática.',
          () => _openForm('plans'),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            StatusBadge(
              label: '${count('overdue')} vencidos',
              color: tft.statusOverdue,
            ),
            StatusBadge(
              label: '${count('upcoming')} próximos',
              color: tft.statusWarning,
            ),
            StatusBadge(
              label: '${count('unknown')} sem histórico',
              color: tft.statusUnknown,
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (bike!.historyStatus == 'unknown' ||
            bike!.historyStatus == 'partial') ...[
          TftCard(
            accentColor: tft.statusWarning,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('HISTÓRICO NÃO CONFIRMADO', style: MotoCareText.overline),
                SizedBox(height: 4),
                Text(
                  'O app não considera itens em dia quando faltam datas, quilometragem ou intervalos confiáveis.',
                  style: MotoCareText.tabularCaption,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        for (final item in rows) ...[
          TftCard(
            accentColor: tft.colorForStatus(
              (item['due'] as Map?)?['state']?.toString() ?? 'unknown',
            ),
            padding: EdgeInsets.zero,
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.fromLTRB(14, 6, 12, 6),
                childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                title: Text(
                  item['title']?.toString() ?? '',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: StatusBadge.fromPlanState(
                    context,
                    (item['due'] as Map?)?['state']?.toString() ?? 'unknown',
                  ),
                ),
                children: [
                  Divider(color: tft.border),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Ação: ${item['action']}'),
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      ProInsights.planDescription(item, bike!),
                      style: MotoCareText.tabularCaption,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Fonte: ${item['sourceLabel'] ?? 'Informação do usuário'}',
                      style: MotoCareText.tabularCaption,
                    ),
                  ),
                  if ((item['sourceUrl']?.toString() ?? '').startsWith(
                    'https://',
                  ))
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        icon: const Icon(Icons.menu_book, size: 18),
                        onPressed: () =>
                            _external(item['sourceUrl'].toString()),
                        label: const Text('Consultar fonte'),
                      ),
                    ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _openForm('plans', item),
                          icon: const Icon(Icons.edit, size: 18),
                          label: const Text('Informar histórico / prazo'),
                        ),
                      ),
                      if (item['sourceStatus'] != 'official' &&
                          item['sourceStatus'] != 'general') ...[
                        const SizedBox(width: 8),
                        IconButton(
                          icon: Icon(
                            Icons.delete_outline,
                            color: tft.statusOverdue,
                          ),
                          onPressed: () => _remove('plans', item),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _inspections() {
    final tft = context.tft;
    final items = _items('inspections')
      ..sort((a, b) => b['date'].toString().compareTo(a['date'].toString()));
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        _header(
          'CHECKLIST PRÉ-PILOTAGEM',
          'Inspeção antes de pilotar',
          'Registre condições aparentes. Atenção: não substitui avaliação técnica.',
          _inspect,
        ),
        AppButton.secondary(
          label: 'Enviar rascunhos offline',
          icon: Icons.sync,
          onPressed: () async {
            try {
              final sent = await drafts.synchronize(
                widget.session.email ?? '',
                bike!.id,
                repo,
              );
              _message('$sent rascunho(s) enviados.');
              await _load();
            } catch (e) {
              _message('Não foi possível sincronizar: $e');
            }
          },
        ),
        const SizedBox(height: 16),
        if (items.isEmpty)
          const StateView.empty(
            message: 'Nenhuma inspeção registrada.',
            icon: Icons.fact_check_outlined,
          )
        else
          for (final item in items) ...[
            Builder(
              builder: (_) {
                final att = (item['items'] as List)
                    .where((x) => x['status'] == 'attention')
                    .length;
                return TftCard(
                  accentColor: att > 0 ? tft.statusWarning : tft.statusOk,
                  padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Inspeção em ${item['date']}',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                const Spacer(),
                                StatusBadge(
                                  label: att > 0 ? '$att atenção' : 'OK',
                                  color: att > 0
                                      ? tft.statusWarning
                                      : tft.statusOk,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${kmBr((item['mileage'] as num).toInt())} km'
                              '${(item['notes']?.toString() ?? '').isEmpty ? '' : ' • ${item['notes']}'}',
                              style: MotoCareText.tabularCaption,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.delete_outline,
                          color: tft.statusOverdue,
                        ),
                        onPressed: () => _remove('inspections', item),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }

  Widget _fuels() {
    final tft = context.tft;
    final items = _items('fuels')
      ..sort((a, b) => (b['mileage'] as num).compareTo(a['mileage'] as num));
    final avg = ProInsights.fuelAverage(items);
    final total = ProInsights.sumCosts(items, 'total');
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        _header(
          'COMBUSTÍVEL',
          'Abastecimentos',
          'Consumo calculado apenas entre registros marcados como tanque cheio.',
          () => _openForm('fuels'),
        ),
        Row(
          children: [
            Expanded(
              child: MetricTile(
                label: 'Consumo médio',
                value: avg == null ? '-- km/L' : '${avg.toStringAsFixed(1)} km/L',
                icon: Icons.local_gas_station_outlined,
                subtitle: avg == null ? '2+ tanques cheios' : 'Tanque cheio',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MetricTile(
                label: 'Total gasto',
                value: moneyBr(total),
                icon: Icons.payments_outlined,
                iconColor: tft.statusOk,
                subtitle: '${items.length} registro(s)',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (items.isEmpty)
          const StateView.empty(
            message: 'Nenhum abastecimento registrado.',
            icon: Icons.local_gas_station_outlined,
          )
        else
          for (final item in items)
            _row(
              'fuels',
              item,
              title: '${item['liters']} L',
              trailingText: moneyBr((item['total'] as num).toDouble()),
              subtitle:
                  '${item['date']} • ${kmBr((item['mileage'] as num).toInt())} km',
              detail: item['fullTank'] == true
                  ? 'Tanque cheio'
                  : 'Abastecimento parcial',
              accentColor: item['fullTank'] == true
                  ? tft.statusOk
                  : tft.statusUnknown,
            ),
      ],
    );
  }

  Widget _quotes() {
    final tft = context.tft;
    final items = _items('quotes')
      ..sort(
        (a, b) => ((a['partsCost'] as num) + (a['laborCost'] as num)).compareTo(
          (b['partsCost'] as num) + (b['laborCost'] as num),
        ),
      );
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        _header(
          'OFICINAS',
          'Comparar orçamentos',
          'Ordenados automaticamente do menor para o maior custo total.',
          () => _openForm('quotes'),
        ),
        if (items.isEmpty)
          const StateView.empty(
            message: 'Registre orçamentos para comparar oficinas.',
            icon: Icons.request_quote_outlined,
          )
        else
          for (var i = 0; i < items.length; i++)
            _row(
              'quotes',
              items[i],
              title: items[i]['shop']?.toString() ?? 'Oficina',
              trailingText: moneyBr(
                (items[i]['partsCost'] as num) + (items[i]['laborCost'] as num),
              ),
              subtitle: items[i]['title']?.toString(),
              detail:
                  'Peças: ${moneyBr(items[i]['partsCost'] as num)} | Mão de obra: ${moneyBr(items[i]['laborCost'] as num)} | Garantia: ${items[i]['warrantyMonths'] ?? '?'} meses',
              accentColor: i == 0 ? tft.statusOk : null,
            ),
      ],
    );
  }

  Widget _parts() {
    final tft = context.tft;
    final items = _items('parts');
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        _header(
          'CATÁLOGO PESSOAL',
          'Peças de referência',
          'Cadastre códigos e fornecedores. A compatibilidade precisa ser confirmada documentalmente.',
          () => _openForm('parts'),
        ),
        if (items.isEmpty)
          const StateView.empty(
            message: 'Nenhuma peça cadastrada.',
            icon: Icons.settings_outlined,
          )
        else
          for (final item in items)
            _row(
              'parts',
              item,
              title: item['name']?.toString(),
              subtitle:
                  'Código: ${item['code'] == '' ? 'Não informado' : item['code']}',
              detail: item['confirmed'] == true
                  ? 'Compatibilidade confirmada pelo usuário'
                  : 'Compatibilidade não verificada',
              accentColor: item['confirmed'] == true
                  ? tft.statusOk
                  : tft.statusUnknown,
            ),
      ],
    );
  }

  Widget _files() {
    final items = _items('files');
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        _header(
          'DOCUMENTOS',
          'Comprovantes e fotos',
          'Fotos em JPG/PNG/WebP (até ~540 KB), guardadas apenas na API local. Não há OCR automático.',
          _attach,
        ),
        if (items.isEmpty)
          const StateView.empty(
            message: 'Nenhuma imagem enviada.',
            icon: Icons.photo_library_outlined,
          )
        else
          for (final item in items)
            _row(
              'files',
              item,
              title: item['title']?.toString(),
              subtitle: '${item['date']} • ${item['kind']}',
              open: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      StoredImageView(repo: repo, id: item['id'].toString()),
                ),
              ),
            ),
      ],
    );
  }

  Widget _safety() {
    final tft = context.tft;
    final link = guide['officialManualUrl']?.toString() ?? '';
    return ListView(
      padding: const EdgeInsets.only(top: 12, bottom: 32),
      children: [
        const Text('SEGURANÇA E FONTES OFICIAIS', style: MotoCareText.overline),
        const SizedBox(height: 4),
        Text(
          'Informação e segurança',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 14),
        TftCard(
          accentColor: tft.statusOverdue,
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('SINTOMAS DE RISCO', style: MotoCareText.overline),
              SizedBox(height: 4),
              Text(
                'Falha nos freios, instabilidade, pneus danificados ou vazamento de combustível: não pilote até avaliação profissional.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _navCard(
          'Manual oficial do fabricante',
          link.isEmpty
              ? 'Consulte o fabricante do seu modelo'
              : 'Localize a versão e o ano exatos',
          Icons.menu_book,
          () => _external(link),
        ),
        _navCard(
          'Consultar recall na Senatran',
          'Consulta oficial com autenticação gov.br',
          Icons.shield_outlined,
          () => _external(guide['recallUrl']?.toString() ?? ''),
          color: tft.statusWarning,
        ),
        _navCard(
          'Fazer inspeção rápida',
          'Verifique pneus, freios, luzes e vazamentos',
          Icons.fact_check_outlined,
          _inspect,
          color: tft.statusOk,
        ),
        const SizedBox(height: 12),
        const Text('ITENS INFORMATIVOS', style: MotoCareText.overline),
        const SizedBox(height: 10),
        for (final item in (guide['checklist'] as List? ?? [])) ...[
          TftCard(
            padding: EdgeInsets.zero,
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                title: Text(item['title'].toString()),
                subtitle: Text(
                  item['action'].toString(),
                  style: MotoCareText.tabularCaption,
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(item['note'].toString()),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Future<void> _ask() async {
    if (question.text.trim().length < 3) {
      _message('Escreva uma pergunta.');
      return;
    }
    setState(() => busy = true);
    try {
      final response = await repo.answer(bike!.id, question.text.trim());
      if (mounted) setState(() => lastAnswer = response);
    } catch (e) {
      _message('Falha na consulta: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget _assistant() {
    final tft = context.tft;
    return ListView(
      padding: const EdgeInsets.only(top: 12, bottom: 32),
      children: [
        const Text('REGRAS LOCAIS', style: MotoCareText.overline),
        const SizedBox(height: 4),
        Text(
          'Assistente de manutenção',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 12),
        TftCard(
          child: Text(
            'Respostas por regras locais e histórico registrado. Não é uma IA generativa nem um diagnóstico mecânico.',
            style: MotoCareText.tabularCaption,
          ),
        ),
        const SizedBox(height: 14),
        AppTextField(
          label: 'Sua dúvida',
          hint: 'Ex.: O que devo verificar com 25 mil km?',
          controller: question,
          maxLines: 3,
        ),
        const SizedBox(height: 12),
        AppButton(label: 'Consultar', icon: Icons.send, onPressed: _ask),
        if (lastAnswer != null) ...[
          const SizedBox(height: 16),
          TftCard(
            accentColor: tft.accent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ORIENTAÇÃO', style: MotoCareText.overline),
                const SizedBox(height: 8),
                SelectableText(lastAnswer!['answer']?.toString() ?? ''),
                const SizedBox(height: 12),
                Text(
                  lastAnswer!['safety']?.toString() ?? '',
                  style: TextStyle(color: tft.statusWarning, fontSize: 13),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => Clipboard.setData(
                    ClipboardData(text: lastAnswer!['answer']?.toString() ?? ''),
                  ),
                  icon: const Icon(Icons.copy, size: 18),
                  label: const Text('Copiar explicação'),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _exportPdf() async {
    final b = bike!;
    final pdf = pw.Document();
    final maint = widget.garage.maintenance
        .where((r) => r.motorcycleId == b.id)
        .toList();
    final fuels = _items('fuels');
    final quotes = _items('quotes');
    final inspections = _items('inspections');
    final plans = _items('plans');
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (ctx) => [
          pw.Header(level: 0, text: 'MotoCare - Historico de manutencao'),
          pw.Text('${b.brand} ${b.model} ${b.variant} - ${b.year}'),
          pw.Text('Quilometragem informada: ${b.mileage} km'),
          pw.Text(
            'Gerado em: ${DateTime.now().toIso8601String().split('T').first}',
          ),
          pw.SizedBox(height: 14),
          pw.Text('Manutencoes registradas: ${maint.length}'),
          pw.TableHelper.fromTextArray(
            headers: ['Data', 'Servico', 'Km', 'Custo'],
            data: [
              for (final r in maint)
                [
                  r.date.toIso8601String().split('T').first,
                  r.title,
                  r.mileage.toString(),
                  moneyBr(r.cost),
                ],
            ],
          ),
          pw.SizedBox(height: 12),
          pw.Text('Abastecimentos: ${fuels.length}'),
          pw.Text(
            'Total em combustivel: ${moneyBr(ProInsights.sumCosts(fuels, 'total'))}',
          ),
          pw.Text('Orcamentos cadastrados: ${quotes.length}'),
          pw.Text('Inspecoes cadastradas: ${inspections.length}'),
          pw.Text(
            'Itens do plano: ${plans.length}; com historico desconhecido: '
            '${plans.where((p) => (p['due'] as Map?)?['state'] == 'unknown').length}',
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Informacoes fornecidas pelo proprietario; nao certificam o estado mecanico do veiculo.',
            style: const pw.TextStyle(fontSize: 9),
          ),
        ],
      ),
    );
    try {
      await Printing.layoutPdf(
        onLayout: (format) async => pdf.save(),
        name: 'motocare_${b.year}_historico.pdf',
      );
    } catch (e) {
      _message('Não foi possível gerar PDF: $e');
    }
  }

  Widget _reports() {
    final tft = context.tft;
    return ListView(
      padding: const EdgeInsets.only(top: 12, bottom: 32),
      children: [
        const Text('COMPARTILHAMENTO E REVENDA', style: MotoCareText.overline),
        const SizedBox(height: 4),
        Text(
          'Relatório digital da moto',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Somente dados registrados por você. Fotos e placas não são incluídas na versão compartilhável.',
          style: MotoCareText.tabularCaption,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: MetricTile(
                label: 'Manutenções',
                value: '${widget.garage.filteredRecords.length}',
                icon: Icons.build_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MetricTile(
                label: 'Abastecimentos',
                value: '${_items('fuels').length}',
                icon: Icons.local_gas_station_outlined,
                iconColor: tft.statusOk,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: MetricTile(
                label: 'Inspeções',
                value: '${_items('inspections').length}',
                icon: Icons.fact_check_outlined,
                iconColor: tft.statusWarning,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MetricTile(
                label: 'Orçamentos',
                value: '${_items('quotes').length}',
                icon: Icons.request_quote_outlined,
                iconColor: tft.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        AppButton(
          label: 'Gerar / imprimir PDF',
          icon: Icons.picture_as_pdf,
          onPressed: _exportPdf,
        ),
      ],
    );
  }
}
