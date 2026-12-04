import 'package:carteira_design_system/carteira_design_system.dart';
import 'package:flutter/material.dart';

import '../../catalog/popular_motorcycles.dart';
import '../../core/formatters.dart';
import '../../core/garage_controller.dart';
import '../../core/garage_repository.dart';
import '../../core/revision_schedule.dart';
import '../../core/session_controller.dart';
import '../../models/maintenance_record.dart';
import '../../models/motorcycle.dart';
import '../catalog/popular_motorcycles_view.dart';
import '../maintenance/maintenance_form_view.dart';
import '../motorcycles/motorcycle_form_view.dart';
import '../pro/pro_hub_view.dart';
import '../pro/pro_summary.dart';

class HomeView extends StatefulWidget {
  const HomeView({required this.session, super.key});

  final SessionController session;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late final GarageController garage;
  int tab = 0;
  String category = 'Todas';
  int proRefreshCount = 0;

  @override
  void initState() {
    super.initState();
    garage = GarageController(GarageRepository(widget.session.api));
    garage.addListener(_refresh);
    garage.load();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    garage.removeListener(_refresh);
    garage.dispose();
    super.dispose();
  }

  void _snack(String message) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _bikeForm({Motorcycle? bike, PopularMotorcycle? preset}) async {
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => MotorcycleFormView(garage: garage, bike: bike, preset: preset)),
    );
    if (ok == true) _snack(bike == null ? 'Moto adicionada à garagem.' : 'Moto atualizada.');
  }

  Future<void> _chooseModel() async {
    final selected = await Navigator.of(context).push<PopularMotorcycle>(
      MaterialPageRoute(builder: (_) => const PopularMotorcyclesView()),
    );
    if (selected != null && mounted) await _bikeForm(preset: selected);
  }

  Future<void> _recordForm([MaintenanceRecord? record]) async {
    if (garage.selectedBike == null) {
      _snack('Cadastre uma moto antes de registrar manutenção.');
      return;
    }
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => MaintenanceFormView(garage: garage, record: record)),
    );
    if (ok == true) _snack(record == null ? 'Manutenção registrada.' : 'Manutenção atualizada.');
  }

  Future<bool> _confirm(String title, String text) async =>
      await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Excluir')),
          ],
        ),
      ) ?? false;

  Future<void> _deleteBike(Motorcycle bike) async {
    if (!await _confirm('Excluir ${bike.label}?',
        'Isso também excluirá as manutenções dessa moto. Esta ação não pode ser desfeita.')) {
      return;
    }
    try {
      await garage.deleteBike(bike);
      _snack('Moto removida.');
    } catch (e) {
      _snack('Erro ao excluir: $e');
    }
  }

  Future<void> _deleteRecord(MaintenanceRecord record) async {
    if (!await _confirm('Excluir manutenção?', 'O serviço "${record.title}" será apagado.')) return;
    try {
      await garage.deleteRecord(record);
      _snack('Manutenção removida.');
    } catch (e) {
      _snack('Erro ao excluir: $e');
    }
  }

  Future<void> _updateMileage() async {
    final bike = garage.selectedBike;
    if (bike == null) return;
    String enteredMileage = bike.mileage.toString();
    final newMileage = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Atualizar quilometragem'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Atual: ${kmBr(bike.mileage)} km'),
            const Gap.md(),
            TextFormField(
              initialValue: enteredMileage,
              onChanged: (value) => enteredMileage = value,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Odômetro atual (km)', border: OutlineInputBorder()),
            ),
            const Gap.sm(),
            const Text('Os alertas serão recalculados com esse valor.'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () {
              final km = int.tryParse(enteredMileage.trim());
              if (km == null || km < bike.mileage) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(content: Text('Informe um número igual ou maior que a quilometragem atual.')),
                );
                return;
              }
              Navigator.pop(dialogContext, km);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    if (newMileage == null) return;
    try {
      await garage.saveBike(Motorcycle(
        id: bike.id, brand: bike.brand, model: bike.model, year: bike.year,
        plate: bike.plate, mileage: newMileage, notes: bike.notes,variant:bike.variant,usage:bike.usage,
        historyStatus:bike.historyStatus,avgKmMonth:bike.avgKmMonth,
        alertKm:bike.alertKm,alertDays:bike.alertDays,acquiredAt:bike.acquiredAt,
      ));
      _snack('Quilometragem atualizada.');
    } catch (e) {
      _snack('Erro ao atualizar: $e');
    }
  }

  Future<void> _openPro([String section='home']) async {
    await Navigator.of(context).push(MaterialPageRoute(builder:(_)=>ProHubView(
      session:widget.session,garage:garage,initialSection:section)));
    if (mounted) setState(() => proRefreshCount++);
  }

  Future<void> _account() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Minha conta', style: Theme.of(sheetContext).textTheme.titleLarge),
              const Gap.md(),
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(widget.session.name ?? 'Piloto'),
                subtitle: Text(widget.session.email ?? ''),
              ),
              const Gap.md(),
              AppButton.secondary(
                label: 'Sair da conta', icon: Icons.logout,
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  widget.session.logout();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const titles = ['MotoCare', 'Minha garagem', 'Manutenções', 'Relatórios', 'Recursos'];
    return AppScaffold(
      title: titles[tab],
      actions: [
        IconButton(tooltip:'Central de recursos',icon:const Icon(Icons.apps),onPressed:()=>_openPro()),
        IconButton(
          tooltip: 'Atualizar dados',
          icon: const Icon(Icons.refresh_outlined),
          onPressed: garage.loading ? null : garage.load,
        ),
        IconButton(
          tooltip: 'Minha conta', icon: const Icon(Icons.account_circle_outlined),
          onPressed: _account,
        ),
      ],
      floatingActionButton: garage.loading ? null : switch (tab) {
        1 => FloatingActionButton.extended(
            onPressed: _chooseModel, icon: const Icon(Icons.add), label: const Text('Adicionar moto')),
        2 when garage.selectedBike != null => FloatingActionButton.extended(
            onPressed: () => _recordForm(), icon: const Icon(Icons.add), label: const Text('Novo serviço')),
        _ => null,
      },
      bottom: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (value) => setState(() => tab = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Início'),
          NavigationDestination(icon: Icon(Icons.two_wheeler), selectedIcon: Icon(Icons.two_wheeler), label: 'Garagem'),
          NavigationDestination(icon: Icon(Icons.build_outlined), selectedIcon: Icon(Icons.build), label: 'Serviços'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'Relatórios'),
          NavigationDestination(icon: Icon(Icons.apps_outlined), selectedIcon: Icon(Icons.apps), label: 'Recursos'),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 940),
          child: garage.loading
              ? const StateView.loading(message: 'Carregando sua garagem...')
              : garage.error != null
                  ? StateView.error(message: garage.error!, onRetry: garage.load)
                  : switch (tab) {
                      0 => _dashboard(),
                      1 => _garage(),
                      2 => _history(),
                      3 => _reports(),
                      _ => _tools(),
                    },
        ),
      ),
    );
  }

  Widget _tools()=>ListView(children:[
    const Gap.lg(),
    Text('Central MotoCare',style:Theme.of(context).textTheme.headlineMedium),
    const Gap.md(),
    Card(child:ListTile(leading:const Icon(Icons.event_available),title:const Text('Plano de manutenção'),
      subtitle:const Text('Prazos, revisões e histórico conhecido'),onTap:()=>_openPro('plans'))),
    Card(child:ListTile(leading:const Icon(Icons.fact_check_outlined),title:const Text('Inspeção pré-pilotagem'),
      subtitle:const Text('Checklist e rascunhos offline'),onTap:()=>_openPro('inspections'))),
    Card(child:ListTile(leading:const Icon(Icons.local_gas_station),title:const Text('Abastecimento'),
      subtitle:const Text('Consumo e custos'),onTap:()=>_openPro('fuels'))),
    Card(child:ListTile(leading:const Icon(Icons.request_quote),title:const Text('Comparar orçamentos'),
      subtitle:const Text('Oficinas, peças e garantias'),onTap:()=>_openPro('quotes'))),
    Card(child:ListTile(leading:const Icon(Icons.settings_outlined),title:const Text('Referências de peças'),
      subtitle:const Text('Registre códigos e confirme compatibilidade'),onTap:()=>_openPro('parts'))),
    Card(child:ListTile(leading:const Icon(Icons.photo_library_outlined),title:const Text('Comprovantes'),
      subtitle:const Text('Fotos e notas dos serviços'),onTap:()=>_openPro('files'))),
    Card(child:ListTile(leading:const Icon(Icons.shield_outlined),title:const Text('Segurança e manuais'),
      subtitle:const Text('Consulta de recall e manuais oficiais'),onTap:()=>_openPro('safety'))),
    Card(child:ListTile(leading:const Icon(Icons.support_agent),title:const Text('Assistente de manutenção'),
      subtitle:const Text('Respostas orientativas sobre sua moto'),onTap:()=>_openPro('assistant'))),
    Card(child:ListTile(leading:const Icon(Icons.picture_as_pdf),title:const Text('Relatório em PDF'),
      subtitle:const Text('Histórico para impressão ou revenda'),onTap:()=>_openPro('reports'))),
    const SizedBox(height:80),
  ]);

  Widget _selector() {
    if (garage.motorcycles.length < 2) return const SizedBox.shrink();
    return DropdownButtonFormField<String>(
      key: ValueKey(garage.selectedBikeId),
      initialValue: garage.selectedBikeId,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Motocicleta em foco', prefixIcon: Icon(Icons.two_wheeler)),
      items: garage.motorcycles.map((bike) => DropdownMenuItem(
        value: bike.id, child: Text(bike.label, overflow: TextOverflow.ellipsis),
      )).toList(),
      onChanged: garage.chooseBike,
    );
  }

  Widget _dashboard() {
    final bike = garage.selectedBike;
    final theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: garage.load,
      child: ListView(children: [
        const Gap.lg(),
        Text('Olá, ${widget.session.name?.split(' ').first ?? 'piloto'}!', style: theme.textTheme.headlineMedium),
        const Gap.xs(),
        Text('Sua moto em dia, sem surpresas.', style: theme.textTheme.bodyMedium),
        const Gap.xl(),
        if (bike == null) ...[
          const StateView.empty(
            message: 'Sua garagem está vazia. Escolha uma das 10 motos mais vendidas para começar.',
            icon: Icons.two_wheeler,
          ),
          const Gap.lg(),
          AppButton(label: 'Escolher minha moto', icon: Icons.add_circle_outline, onPressed: _chooseModel),
        ] else ...[
          _selector(),
          const Gap.md(),
          _motorcycleHero(bike),
          ProDueSummary(
            bike: bike,
            api: widget.session.api,
            refreshToken: garage.revision + proRefreshCount,
            open: () => _openPro('plans'),
          ),
          Card(child:ListTile(leading:const Icon(Icons.shield_outlined),
            title:const Text('Inspeção e segurança'),
            subtitle:const Text('Checklist de pré-pilotagem, manuais e recalls'),
            trailing:const Icon(Icons.chevron_right),onTap:()=>_openPro('safety'))),
          const Gap.md(),
          LayoutBuilder(builder: (context, constraints) => constraints.maxWidth > 560
              ? Row(children: [
                  Expanded(child: _metric('Total investido', moneyBr(garage.totalSpent), Icons.payments_outlined)),
                  const SizedBox(width: 12),
                  Expanded(child: _metric('Este mês', moneyBr(garage.spentThisMonth), Icons.calendar_today_outlined)),
                  const SizedBox(width: 12),
                  Expanded(child: _metric('Serviços', '${garage.filteredRecords.length}', Icons.build_outlined)),
                ])
              : Column(children: [
                  Row(children: [
                    Expanded(child: _metric('Total investido', moneyBr(garage.totalSpent), Icons.payments_outlined)),
                    const SizedBox(width: 12),
                    Expanded(child: _metric('Este mês', moneyBr(garage.spentThisMonth), Icons.calendar_today_outlined)),
                  ]),
                  _metric('Serviços registrados', '${garage.filteredRecords.length}', Icons.build_outlined),
                ])),
          SectionHeader(title: 'Próximas revisões', actionLabel: 'Novo serviço', onAction: () => _recordForm()),
          if (garage.alerts.isEmpty)
            const Card(child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('Nenhum alerta no momento. Registre serviços e defina os próximos intervalos de revisão.'),
            ))
          else ...garage.alerts.map(_alertCard),
          SectionHeader(title: 'Últimas manutenções', actionLabel: 'Ver histórico', onAction: () => setState(() => tab = 2)),
          if (garage.filteredRecords.isEmpty)
            const Card(child: Padding(
              padding: EdgeInsets.all(20), child: Text('Nenhum serviço registrado para esta moto.'),
            ))
          else ...garage.filteredRecords.take(3).map((record) => _recordCard(record, compact: true)),
          const Gap.md(),
          AppButton.secondary(label: 'Registrar manutenção', icon: Icons.add, onPressed: () => _recordForm()),
        ],
        const SizedBox(height: 100),
      ]),
    );
  }

  Widget _motorcycleHero(Motorcycle bike) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [theme.colorScheme.primary, theme.colorScheme.tertiary],
        ),
      ),
      padding: const EdgeInsets.all(22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.two_wheeler, size: 34, color: Colors.white),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('MINHA MOTO', style: TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: 1.3)),
            Text(bike.label, style: theme.textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
            Text('${bike.year}${bike.plate.isEmpty ? '' : '  •  ${bike.plate}'}',
                style: const TextStyle(color: Colors.white70)),
          ])),
        ]),
        const Gap.xl(),
        Text('${kmBr(bike.mileage)} km', style: theme.textTheme.headlineMedium?.copyWith(
          color: Colors.white, fontWeight: FontWeight.bold,
        )),
        const Text('Quilometragem atual', style: TextStyle(color: Colors.white70)),
        const Gap.md(),
        Align(alignment: Alignment.centerRight, child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white70)),
          onPressed: _updateMileage,
          icon: const Icon(Icons.speed),
          label: const Text('Atualizar km'),
        )),
      ]),
    );
  }

  Widget _metric(String title, String value, IconData icon) => Card(
    child: Padding(padding: const EdgeInsets.all(16), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const Gap.sm(),
        Text(title, style: Theme.of(context).textTheme.bodySmall),
        const Gap.xs(),
        Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
      ],
    )),
  );

  Widget _alertCard(DueAlert alert) {
    final overdue = alert.status == MaintenanceDue.overdue;
    final kmLeft = RevisionSchedule.remainingKm(
      currentMileage: alert.bike.mileage, nextDueKm: alert.record.nextDueKm,
    );
    final details = <String>[
      overdue ? 'Prazo vencido' : 'Revisão próxima',
      if (kmLeft != null) kmLeft <= 0 ? '${kmBr(-kmLeft)} km acima do limite' : 'Faltam ${kmBr(kmLeft)} km',
      if (alert.record.nextDueDate != null) 'Até ${dateBr(alert.record.nextDueDate!)}',
    ];
    return Card(child: ListTile(
      leading: CircleAvatar(
        backgroundColor: overdue ? Theme.of(context).colorScheme.errorContainer : null,
        child: Icon(overdue ? Icons.error_outline : Icons.notifications_active_outlined),
      ),
      title: Text(alert.record.title),
      subtitle: Text(details.join(' • ')),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _recordForm(alert.record),
    ));
  }

  Widget _garage() {
    final theme = Theme.of(context);
    return ListView(children: [
      const Gap.lg(),
      Text('Sua garagem', style: theme.textTheme.headlineMedium),
      const Gap.xs(),
      Text('${garage.motorcycles.length} moto(s) cadastrada(s)'),
      const Gap.lg(),
      Card(child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.add_circle_outline)),
        title: const Text('Adicionar uma moto'),
        subtitle: const Text('Escolha entre as 10 mais vendidas do Brasil'),
        trailing: const Icon(Icons.chevron_right),
        onTap: _chooseModel,
      )),
      const SectionHeader(title: 'Minhas motos'),
      if (garage.motorcycles.isEmpty)
        const StateView.empty(message: 'Nenhuma moto cadastrada. Seu catálogo não vem com dados fictícios.', icon: Icons.two_wheeler)
      else ...garage.motorcycles.map((bike) => Card(child: Column(children: [
        ListTile(
          leading: const CircleAvatar(child: Icon(Icons.two_wheeler)),
          title: Text(bike.label),
          subtitle: Text('${bike.year} • ${kmBr(bike.mileage)} km'),
          trailing: Icon(
            bike.id == garage.selectedBikeId ? Icons.check_circle : Icons.circle_outlined,
            color: theme.colorScheme.primary,
          ),
          onTap: () { garage.chooseBike(bike.id); setState(() => tab = 0); },
        ),
        Padding(padding: const EdgeInsets.fromLTRB(12, 0, 12, 8), child: Row(children: [
          TextButton.icon(onPressed: () => _bikeForm(bike: bike),
              icon: const Icon(Icons.edit_outlined), label: const Text('Editar')),
          const Spacer(),
          TextButton.icon(onPressed: () => _deleteBike(bike),
              icon: const Icon(Icons.delete_outline), label: const Text('Excluir')),
        ])),
      ]))),
      const SizedBox(height: 100),
    ]);
  }

  Widget _history() {
    final bike = garage.selectedBike;
    final records = garage.filteredRecords
        .where((record) => category == 'Todas' || record.category == category)
        .toList();
    return ListView(children: [
      const Gap.lg(),
      Text('Histórico de manutenções', style: Theme.of(context).textTheme.headlineMedium),
      const Gap.md(),
      _selector(),
      const Gap.md(),
      if (bike == null)
        StateView.empty(message: 'Primeiro cadastre sua moto.', actionLabel: 'Escolher modelo', onAction: _chooseModel)
      else ...[
        DropdownButtonFormField<String>(
          key: ValueKey(category), initialValue: category,
          decoration: const InputDecoration(labelText: 'Categoria', prefixIcon: Icon(Icons.filter_list)),
          items: ['Todas', ...MaintenanceRecord.categories]
              .map((value) => DropdownMenuItem(value: value, child: Text(value)))
              .toList(),
          onChanged: (value) => setState(() => category = value ?? 'Todas'),
        ),
        const Gap.md(),
        if (records.isEmpty)
          StateView.empty(message: 'Nenhum serviço nesta categoria.',
              actionLabel: 'Registrar manutenção', onAction: () => _recordForm())
        else ...records.map(_recordCard),
      ],
      const SizedBox(height: 100),
    ]);
  }

  Widget _recordCard(MaintenanceRecord record, {bool compact = false}) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: CircleAvatar(child: Icon(_categoryIcon(record.category))),
      title: Text(record.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text('${record.category}\n${dateBr(record.date)} • ${kmBr(record.mileage)} km'),
      isThreeLine: true,
      trailing: compact
          ? Text(moneyBr(record.cost), style: Theme.of(context).textTheme.labelLarge)
          : PopupMenuButton<String>(
              tooltip: 'Opções do serviço',
              onSelected: (action) => action == 'edit' ? _recordForm(record) : _deleteRecord(record),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Editar')),
                PopupMenuItem(value: 'delete', child: Text('Excluir')),
              ],
            ),
      onTap: () => _recordForm(record),
    ),
  );

  IconData _categoryIcon(String cat) => switch (cat) {
    'Óleo e filtros' => Icons.oil_barrel_outlined,
    'Transmissão' => Icons.settings_outlined,
    'Pneus' => Icons.tire_repair,
    'Freios' => Icons.warning_amber_outlined,
    'Elétrica' => Icons.bolt,
    'Revisão' => Icons.fact_check_outlined,
    _ => Icons.build_outlined,
  };

  Widget _reports() {
    final bike = garage.selectedBike;
    final records = garage.filteredRecords;
    final expenses = <String, double>{};
    for (final record in records) {
      expenses.update(record.category, (total) => total + record.cost,
          ifAbsent: () => record.cost);
    }
    final sorted = expenses.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final maxValue = sorted.isEmpty ? 0.0 : sorted.first.value;
    final average = records.isEmpty ? 0.0 : garage.totalSpent / records.length;
    return ListView(children: [
      const Gap.lg(),
      Text('Relatórios de custos', style: Theme.of(context).textTheme.headlineMedium),
      const Gap.xs(),
      const Text('Somente os serviços que você registrou. Nenhum valor é estimado.'),
      const Gap.md(),
      _selector(),
      const Gap.lg(),
      if (bike == null)
        StateView.empty(message: 'Cadastre uma moto para acompanhar seus custos.',
            actionLabel: 'Escolher modelo', onAction: _chooseModel)
      else ...[
        Row(children: [
          Expanded(child: _metric('Total gasto', moneyBr(garage.totalSpent), Icons.wallet_outlined)),
          const SizedBox(width: 12),
          Expanded(child: _metric('Média por serviço', moneyBr(average), Icons.query_stats_outlined)),
        ]),
        _metric('Serviços realizados', '${records.length}', Icons.build_circle_outlined),
        const SectionHeader(title: 'Gastos por categoria'),
        if (sorted.isEmpty)
          const Card(child: Padding(padding: EdgeInsets.all(20),
              child: Text('Sem manutenções registradas. O relatório aparecerá aqui quando você adicionar serviços.')))
        else ...sorted.map((entry) => Card(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(entry.key, style: Theme.of(context).textTheme.titleSmall)),
              Text(moneyBr(entry.value), style: Theme.of(context).textTheme.labelLarge),
            ]),
            const Gap.sm(),
            LinearProgressIndicator(
              value: maxValue == 0 ? 0 : entry.value / maxValue,
              minHeight: 8, borderRadius: BorderRadius.circular(10),
            ),
          ]),
        ))),
        const Gap.md(),
        AppButton.secondary(label: 'Ver todas as manutenções', onPressed: () => setState(() => tab = 2)),
      ],
      const SizedBox(height: 100),
    ]);
  }
}
