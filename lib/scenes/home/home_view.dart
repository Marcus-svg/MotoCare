import 'package:carteira_design_system/carteira_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../catalog/popular_motorcycles.dart';
import '../../core/formatters.dart';
import '../../core/pro_insights.dart';
import '../../core/pro_repository.dart';
import '../../core/result.dart';
import '../../models/maintenance_record.dart';
import '../../models/motorcycle.dart';
import '../../ui/tft_ui.dart';
import 'home_coordinator.dart';
import 'home_view_model.dart';

class HomeView extends StatefulWidget {
  const HomeView({
    required this.viewModel,
    required this.coordinator,
    this.ownsViewModel = false,
    super.key,
  });

  final HomeViewModel viewModel;
  final HomeCoordinator coordinator;
  final bool ownsViewModel;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  HomeViewModel get vm => widget.viewModel;
  HomeCoordinator get coordinator => widget.coordinator;

  @override
  void initState() {
    super.initState();
    vm.initialize();
  }

  @override
  void dispose() {
    if (widget.ownsViewModel) vm.dispose();
    super.dispose();
  }

  void _snack(String message) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  void _showResult(Result<String> result) {
    switch (result) {
      case Success(:final value):
        _snack(value);
      case Failure(:final message):
        _snack(message);
    }
  }

  Future<void> _bikeForm({Motorcycle? bike, PopularMotorcycle? preset}) async {
    final ok = await coordinator.openBikeForm(
      context,
      garage: vm.garage,
      bike: bike,
      preset: preset,
    );
    if (ok == true) {
      HapticFeedback.mediumImpact();
      _snack(bike == null ? 'Moto adicionada à garagem.' : 'Moto atualizada.');
    }
  }

  Future<void> _chooseModel() async {
    final selection = await coordinator.openCatalog(context);
    if (selection == null || !mounted) return;
    if (selection.isCustom) {
      await _bikeForm();
    } else if (selection.model != null) {
      await _bikeForm(preset: selection.model);
    }
  }

  Future<void> _recordForm([
    MaintenanceRecord? record,
    String? initialPlanId,
  ]) async {
    if (vm.selectedBike == null) {
      _snack('Cadastre uma moto antes de registrar manutenção.');
      return;
    }
    final ok = await coordinator.openMaintenanceForm(
      context,
      garage: vm.garage,
      record: record,
      initialPlanId: initialPlanId,
    );
    if (ok == true) {
      HapticFeedback.mediumImpact();
      _snack(
        record == null ? 'Manutenção registrada.' : 'Manutenção atualizada.',
      );
    }
  }

  Future<void> _openExternalUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') {
      _snack('Link oficial indisponível para esta marca.');
      return;
    }
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      _snack('Não foi possível abrir o link externo.');
    }
  }

  Future<bool> _confirm(String title, String text) async =>
      await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: dialogContext.tft.statusOverdue,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Excluir'),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _deleteBike(Motorcycle bike) async {
    if (!await _confirm(
      'Excluir ${bike.label}?',
      'Isso também excluirá as manutenções e planos dessa moto. Esta ação não pode ser desfeita.',
    )) {
      return;
    }
    _showResult(await vm.deleteBike(bike));
  }

  Future<void> _deleteRecord(MaintenanceRecord record) async {
    if (!await _confirm(
      'Excluir manutenção?',
      'O serviço "${record.title}" será apagado.',
    )) {
      return;
    }
    _showResult(await vm.deleteRecord(record));
  }

  Future<void> _updateMileage() async {
    final bike = vm.selectedBike;
    if (bike == null) return;
    final newMileage = await showOdometerUpdateSheet(context, bike);
    if (newMileage == null || !mounted) return;
    _showResult(await vm.updateMileage(newMileage));
  }

  Future<void> _openPro([String section = 'home']) async {
    await coordinator.openProSection(
      context,
      session: vm.session,
      garage: vm.garage,
      section: section,
    );
    if (mounted) await vm.reloadSideData();
  }

  Future<void> _editPlanItem([RecordMap? item]) async {
    final bike = vm.selectedBike;
    if (bike == null) return;
    final saved = await coordinator.openProForm(
      context,
      repo: vm.proRepo,
      bike: bike,
      resource: 'plans',
      existing: item,
    );
    if (saved == true && mounted) {
      HapticFeedback.mediumImpact();
      _snack('Plano atualizado.');
      await vm.reloadSideData();
    }
  }

  Future<void> _deletePlanItem(RecordMap item) async {
    if (!await _confirm(
      'Excluir item do plano?',
      'O item "${item['title']}" será removido permanentemente.',
    )) {
      return;
    }
    _showResult(await vm.deletePlanItem(item));
  }

  Future<void> _openQuickActions() async {
    final bike = vm.selectedBike;
    if (bike == null) {
      await _chooseModel();
      return;
    }
    final choice = await showQuickActionSheet(context, bikeLabel: bike.label);
    if (choice == null || !mounted) return;
    switch (choice) {
      case QuickActionChoice.service:
        await _recordForm();
      case QuickActionChoice.odometer:
        await _updateMileage();
      case QuickActionChoice.fuel:
        final saved = await coordinator.openProForm(
          context,
          repo: vm.proRepo,
          bike: bike,
          resource: 'fuels',
        );
        if (saved == true && mounted) {
          HapticFeedback.mediumImpact();
          _snack('Abastecimento registrado.');
          await vm.reloadSideData();
        }
      case QuickActionChoice.inspection:
        await coordinator.openInspection(
          context,
          repo: vm.proRepo,
          bike: bike,
          email: vm.session.email ?? '',
        );
    }
  }

  Future<void> _openBikeDetail(Motorcycle bike) async {
    await coordinator.openBikeDetail(
      context,
      garage: vm.garage,
      bikeId: bike.id,
    );
    if (mounted) await vm.reloadSideData();
  }

  Future<void> _openGarageSheet() async {
    await showGarageSwitcherSheet(
      context,
      motorcycles: vm.motorcycles,
      selectedBikeId: vm.selectedBike?.id,
      onSelect: vm.chooseBike,
      onDetails: _openBikeDetail,
      onEdit: (bike) => _bikeForm(bike: bike),
      onDelete: _deleteBike,
      onAdd: _chooseModel,
    );
  }

  Future<void> _showServiceDetail(MaintenanceRecord record) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final tft = sheetContext.tft;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  record.category.toUpperCase(),
                  style: MotoCareText.overline,
                ),
                const SizedBox(height: 4),
                Text(
                  record.title,
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                TftCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Text('Valor', style: MotoCareText.tabularCaption),
                          const Spacer(),
                          Text(moneyBr(record.cost), style: MotoCareText.kpi),
                        ],
                      ),
                      Divider(color: tft.border, height: 20),
                      Row(
                        children: [
                          const Text('Data', style: MotoCareText.tabularCaption),
                          const Spacer(),
                          Text(
                            dateBr(record.date),
                            style: MotoCareText.tabularBody,
                          ),
                        ],
                      ),
                      Divider(color: tft.border, height: 20),
                      Row(
                        children: [
                          const Text(
                            'Odômetro',
                            style: MotoCareText.tabularCaption,
                          ),
                          const Spacer(),
                          Text(
                            '${kmBr(record.mileage)} km',
                            style: MotoCareText.tabularBody,
                          ),
                        ],
                      ),
                      if (record.nextDueKm != null ||
                          record.nextDueDate != null) ...[
                        Divider(color: tft.border, height: 20),
                        Row(
                          children: [
                            const Text(
                              'Próxima revisão',
                              style: MotoCareText.tabularCaption,
                            ),
                            const Spacer(),
                            Text(
                              [
                                if (record.nextDueKm != null)
                                  '${kmBr(record.nextDueKm!)} km',
                                if (record.nextDueDate != null)
                                  dateBr(record.nextDueDate!),
                              ].join(' • '),
                              style: MotoCareText.tabularBody,
                            ),
                          ],
                        ),
                      ],
                      if (record.description.trim().isNotEmpty) ...[
                        Divider(color: tft.border, height: 20),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            record.description,
                            style: MotoCareText.tabularCaption.copyWith(
                              color: tft.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          _recordForm(record);
                        },
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Editar'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: tft.statusOverdue,
                          side: BorderSide(
                            color: tft.statusOverdue.withValues(alpha: 0.45),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          _deleteRecord(record);
                        },
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Excluir'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _account() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final tft = sheetContext.tft;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('MINHA CONTA', style: MotoCareText.overline),
                const SizedBox(height: 12),
                TftCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: tft.accentSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.person_outline, color: tft.accent),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              vm.session.name ?? 'Piloto',
                              style: Theme.of(
                                sheetContext,
                              ).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              vm.session.email ?? '',
                              style: MotoCareText.tabularCaption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppButton.secondary(
                  label: 'Gerenciar garagem',
                  icon: Icons.two_wheeler,
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    _openGarageSheet();
                  },
                ),
                const SizedBox(height: 10),
                AppButton.secondary(
                  label: 'Sair da conta',
                  icon: Icons.logout,
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    vm.logout();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tft = context.tft;
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final bike = vm.selectedBike;
        return Scaffold(
          appBar: AppBar(
            titleSpacing: 16,
            title: bike == null
                ? const Text('MotoCare')
                : InkWell(
                    key: const Key('garage_switcher_pill'),
                    onTap: _openGarageSheet,
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: tft.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: tft.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.two_wheeler, size: 18, color: tft.accent),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              bike.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.keyboard_arrow_down,
                            size: 18,
                            color: tft.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
            actions: [
              IconButton(
                tooltip: 'Atualizar dados',
                icon: const Icon(Icons.refresh_outlined),
                onPressed: vm.loading ? null : vm.refreshAll,
              ),
              IconButton(
                tooltip: 'Minha conta',
                icon: const Icon(Icons.account_circle_outlined),
                onPressed: _account,
              ),
              const SizedBox(width: 4),
            ],
          ),
          floatingActionButton: vm.loading
              ? null
              : bike == null
                  ? FloatingActionButton.extended(
                      key: const Key('add_first_bike_fab'),
                      onPressed: _chooseModel,
                      icon: const Icon(Icons.add),
                      label: const Text('Adicionar moto'),
                    )
                  : FloatingActionButton.extended(
                      key: const Key('quick_action_fab'),
                      onPressed: _openQuickActions,
                      icon: const Icon(Icons.add),
                      label: const Text('Ação rápida'),
                    ),
          bottomNavigationBar: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: tft.border)),
            ),
            child: NavigationBar(
              key: const Key('bottom_nav'),
              selectedIndex: vm.tab,
              onDestinationSelected: (value) {
                if (value == vm.tab) return;
                HapticFeedback.selectionClick();
                vm.selectTab(value);
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.speed_outlined),
                  selectedIcon: Icon(Icons.speed),
                  label: 'Início',
                ),
                NavigationDestination(
                  icon: Icon(Icons.build_circle_outlined),
                  selectedIcon: Icon(Icons.build_circle),
                  label: 'Manutenções',
                ),
                NavigationDestination(
                  icon: Icon(Icons.history),
                  selectedIcon: Icon(Icons.history),
                  label: 'Histórico',
                ),
                NavigationDestination(
                  icon: Icon(Icons.payments_outlined),
                  selectedIcon: Icon(Icons.payments),
                  label: 'Gastos',
                ),
              ],
            ),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 940),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: vm.loading
                      ? const StateView.loading(
                          message: 'Carregando painel da sua moto...',
                        )
                      : vm.error != null
                          ? StateView.error(
                              message: vm.error!,
                              onRetry: vm.refreshAll,
                            )
                          : AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              switchInCurve: Curves.easeOutCubic,
                              child: KeyedSubtree(
                                key: ValueKey('tab_${vm.tab}'),
                                child: switch (vm.tab) {
                                  0 => _inicioTab(),
                                  1 => _manutencoesTab(),
                                  2 => _historicoTab(),
                                  _ => _gastosTab(),
                                },
                              ),
                            ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _emptyGarageView() {
    return ListView(
      padding: const EdgeInsets.only(top: 24, bottom: 100),
      children: [
        const StateView.empty(
          message:
              'Sua garagem está vazia. Escolha sua motocicleta no catálogo completo do Brasil ou cadastre qualquer modelo para ativar seu painel TFT.',
          icon: Icons.two_wheeler,
        ),
        const SizedBox(height: 16),
        AppButton(
          label: 'Escolher minha moto',
          icon: Icons.add_circle_outline,
          onPressed: _chooseModel,
        ),
      ],
    );
  }

  Widget _inicioTab() {
    final bike = vm.selectedBike;
    if (bike == null) return _emptyGarageView();

    final tft = context.tft;
    final cluster = vm.clusterStatusFor(bike);

    return RefreshIndicator(
      onRefresh: vm.refreshAll,
      child: ListView(
        padding: const EdgeInsets.only(top: 12, bottom: 104),
        children: [
          TftOdometerCluster(
            bike: bike,
            statusState: cluster.state,
            statusLabel: cluster.label,
            nextServiceLabel: cluster.nextLabel,
            nextServiceDetail: cluster.nextDetail,
            progress: cluster.progress,
            onStatusTap: () => vm.selectTab(1),
            onUpdateMileage: _updateMileage,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  label: 'Total investido',
                  value: moneyBr(vm.maintTotal),
                  icon: Icons.payments_outlined,
                  subtitle: '${vm.filteredRecords.length} serviço(s)',
                  onTap: () => vm.selectTab(3),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricTile(
                  label: 'Este mês',
                  value: moneyBr(vm.spentThisMonth),
                  icon: Icons.calendar_today_outlined,
                  iconColor: tft.statusOk,
                  subtitle: 'Gasto mensal',
                  onTap: () => vm.selectTab(3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _sectionBar(
            'PRÓXIMAS REVISÕES',
            actionLabel: 'Ver plano',
            onAction: () => vm.selectTab(1),
          ),
          const SizedBox(height: 10),
          if (vm.alerts.isEmpty)
            TftCard(
              onTap: () => vm.selectTab(1),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: tft.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.verified_outlined,
                      color: tft.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Nenhum alerta de serviço vencido',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'Confira seu plano preventivo para definir prazos do manual.',
                          style: MotoCareText.tabularCaption,
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: tft.textSecondary),
                ],
              ),
            )
          else
            for (final alert in vm.alerts) ...[
              MaintenanceAlertCard(
                alert: alert,
                onTap: () => _recordForm(alert.record),
              ),
              const SizedBox(height: 12),
            ],
          const SizedBox(height: 20),
          _sectionBar(
            'ÚLTIMOS SERVIÇOS',
            actionLabel: 'Ver histórico',
            onAction: () => vm.selectTab(2),
          ),
          const SizedBox(height: 10),
          if (vm.filteredRecords.isEmpty)
            TftCard(
              onTap: () => _recordForm(),
              child: Row(
                children: [
                  Icon(Icons.build_outlined, color: tft.accent),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Nenhum serviço registrado. Toque para lançar sua primeira manutenção.',
                    ),
                  ),
                  Icon(Icons.chevron_right, color: tft.textSecondary),
                ],
              ),
            )
          else
            for (final record in vm.filteredRecords.take(3)) ...[
              _serviceCard(record, compact: true),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }

  Widget _manutencoesTab() {
    final bike = vm.selectedBike;
    if (bike == null) return _emptyGarageView();

    final tft = context.tft;
    final filteredPlans = vm.sortedFilteredPlans;

    return RefreshIndicator(
      onRefresh: vm.refreshAll,
      child: ListView(
        padding: const EdgeInsets.only(top: 12, bottom: 104),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('PLANO PREVENTIVO', style: MotoCareText.overline),
                    const SizedBox(height: 4),
                    Text(
                      'Manutenções',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => _editPlanItem(),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Novo item'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _miniToolButton(
                  label: 'Inspeção',
                  icon: Icons.fact_check_outlined,
                  color: tft.statusOk,
                  onTap: () => _openPro('inspections'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _miniToolButton(
                  label: 'Manuais',
                  icon: Icons.shield_outlined,
                  color: tft.statusWarning,
                  onTap: () => _openPro('safety'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _miniToolButton(
                  label: 'Assistente',
                  icon: Icons.support_agent,
                  color: tft.accent,
                  onTap: () => _openPro('assistant'),
                ),
              ),
            ],
          ),
          if (vm.alerts.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Text('ALERTAS DE SERVIÇOS', style: MotoCareText.overline),
            const SizedBox(height: 10),
            for (final alert in vm.alerts) ...[
              MaintenanceAlertCard(
                alert: alert,
                onTap: () => _recordForm(alert.record),
              ),
              const SizedBox(height: 10),
            ],
          ],
          const SizedBox(height: 16),
          FilterPillBar<String>(
            selected: vm.planFilter,
            onSelected: vm.setPlanFilter,
            options: [
              FilterPillOption(
                value: 'all',
                label: 'Todos',
                count: vm.plans.length,
              ),
              FilterPillOption(
                value: 'overdue',
                label: 'Vencidos',
                count: vm.countPlanState('overdue'),
                accentColor: tft.statusOverdue,
              ),
              FilterPillOption(
                value: 'upcoming',
                label: 'Próximos',
                count: vm.countPlanState('upcoming'),
                accentColor: tft.statusWarning,
              ),
              FilterPillOption(
                value: 'unknown',
                label: 'Sem histórico',
                count: vm.countPlanState('unknown'),
                accentColor: tft.statusUnknown,
              ),
              FilterPillOption(
                value: 'ok',
                label: 'Em dia',
                count: vm.countPlanState('ok'),
                accentColor: tft.statusOk,
              ),
            ],
          ),
          if (bike.historyStatus == 'unknown' ||
              bike.historyStatus == 'partial') ...[
            const SizedBox(height: 14),
            TftCard(
              accentColor: tft.statusWarning,
              padding: const EdgeInsets.all(14),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'HISTÓRICO NÃO CONFIRMADO',
                    style: MotoCareText.overline,
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Itens sem intervalo ou última realização permanecem como "Sem histórico" até você informar os dados do manual.',
                    style: MotoCareText.tabularCaption,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          if (vm.plansLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (filteredPlans.isEmpty)
            const TftCard(
              child: Text(
                'Nenhum item do plano neste filtro.',
                style: MotoCareText.tabularCaption,
              ),
            )
          else
            for (final item in filteredPlans) ...[
              _planCard(item, bike),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }

  Widget _miniToolButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return TftCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _planCard(RecordMap item, Motorcycle bike) {
    final tft = context.tft;
    final state = (item['due'] as Map?)?['state']?.toString() ?? 'unknown';
    final statusColor = tft.colorForStatus(state);
    final canDelete =
        item['sourceStatus'] != 'official' && item['sourceStatus'] != 'general';
    final notes = item['notes']?.toString().trim() ?? '';
    final sourceUrl = item['sourceUrl']?.toString() ?? '';

    return TftCard(
      accentColor: statusColor,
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
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusBadge.fromPlanState(context, state),
                Text(
                  ProInsights.planDescription(item, bike),
                  style: MotoCareText.tabularCaption,
                ),
              ],
            ),
          ),
          children: [
            Divider(color: tft.border),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Ação: ${item['action'] ?? ''}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            if (notes.isNotEmpty) ...[
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(notes, style: MotoCareText.tabularCaption),
              ),
            ],
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Fonte: ${item['sourceLabel'] ?? 'Informação do usuário'}',
                style: MotoCareText.tabularCaption,
              ),
            ),
            if (sourceUrl.startsWith('https://'))
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _openExternalUrl(sourceUrl),
                  icon: const Icon(Icons.menu_book_outlined, size: 18),
                  label: const Text('Consultar manual oficial'),
                ),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _recordForm(null, item['id']?.toString()),
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: const Text('Registrar serviço'),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () => _editPlanItem(item),
                  icon: const Icon(Icons.tune, size: 18),
                  label: const Text('Prazo'),
                ),
                if (canDelete) ...[
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Excluir item',
                    icon: Icon(
                      Icons.delete_outline,
                      color: tft.statusOverdue,
                    ),
                    onPressed: () => _deletePlanItem(item),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _historicoTab() {
    final bike = vm.selectedBike;
    if (bike == null) return _emptyGarageView();

    final tft = context.tft;
    final records = vm.filteredHistory;

    return RefreshIndicator(
      onRefresh: vm.refreshAll,
      child: ListView(
        padding: const EdgeInsets.only(top: 12, bottom: 104),
        children: [
          const Text('HISTÓRICO DE SERVIÇOS', style: MotoCareText.overline),
          const SizedBox(height: 4),
          Text(
            '${records.length} registro(s)',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontFeatures: MotoCareText.tabular,
            ),
          ),
          const SizedBox(height: 12),
          AppTextField(
            key: const Key('history_search'),
            label: 'Buscar no histórico',
            hint: 'Serviço, peça ou observação...',
            prefixIcon: Icons.search,
            onChanged: vm.setHistoryQuery,
          ),
          const SizedBox(height: 12),
          FilterPillBar<String>(
            selected: vm.category,
            onSelected: vm.setCategory,
            options: [
              FilterPillOption(
                value: 'Todas',
                label: 'Todas',
                count: vm.filteredRecords.length,
              ),
              for (final cat in MaintenanceRecord.categories)
                FilterPillOption(value: cat, label: cat),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TftCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  onTap: () => _openPro('files'),
                  child: Row(
                    children: [
                      Icon(
                        Icons.photo_library_outlined,
                        size: 20,
                        color: tft.accent,
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Comprovantes',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TftCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  onTap: () => _openPro('parts'),
                  child: Row(
                    children: [
                      Icon(
                        Icons.settings_outlined,
                        size: 20,
                        color: tft.textSecondary,
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Peças',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (records.isEmpty)
            StateView.empty(
              message: 'Nenhum serviço registrado nesta categoria.',
              icon: Icons.build_outlined,
              actionLabel: 'Registrar serviço',
              onAction: () => _recordForm(),
            )
          else
            for (final record in records) ...[
              _serviceCard(record),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }

  Widget _serviceCard(MaintenanceRecord record, {bool compact = false}) {
    final tft = context.tft;
    return TftCard(
      onTap: () => _showServiceDetail(record),
      padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: tft.surfaceElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: tft.border),
            ),
            child: Icon(
              _categoryIcon(record.category),
              size: 20,
              color: tft.accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  '${record.category} • ${dateBr(record.date)} • ${kmBr(record.mileage)} km',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: MotoCareText.tabularCaption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(moneyBr(record.cost), style: MotoCareText.tabularBody),
              if (!compact)
                PopupMenuButton<String>(
                  tooltip: 'Opções do serviço',
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.more_horiz,
                    size: 20,
                    color: tft.textSecondary,
                  ),
                  onSelected: (action) => action == 'edit'
                      ? _recordForm(record)
                      : _deleteRecord(record),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Editar')),
                    PopupMenuItem(value: 'delete', child: Text('Excluir')),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _gastosTab() {
    final bike = vm.selectedBike;
    if (bike == null) return _emptyGarageView();

    final tft = context.tft;
    final sorted = vm.expensesByCategory;
    final avgConsumption = vm.avgConsumption;

    return RefreshIndicator(
      onRefresh: vm.refreshAll,
      child: ListView(
        padding: const EdgeInsets.only(top: 12, bottom: 104),
        children: [
          TftCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CUSTO TOTAL REGISTRADO',
                  style: MotoCareText.overline,
                ),
                const SizedBox(height: 6),
                Text(moneyBr(vm.combinedTotal), style: MotoCareText.heroMoney),
                const SizedBox(height: 4),
                Text(
                  'Manutenção (${moneyBr(vm.maintTotal)}) + Combustível (${moneyBr(vm.fuelTotal)})',
                  style: MotoCareText.tabularCaption,
                ),
                const SizedBox(height: 16),
                Divider(color: tft.border),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('ESTE MÊS', style: MotoCareText.overline),
                          const SizedBox(height: 4),
                          Text(
                            moneyBr(vm.spentThisMonth),
                            style: MotoCareText.kpi,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'MÉDIA / SERVIÇO',
                            style: MotoCareText.overline,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            moneyBr(vm.averageServiceCost),
                            style: MotoCareText.kpi,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  label: 'Consumo médio',
                  value: avgConsumption == null
                      ? '-- km/L'
                      : '${avgConsumption.toStringAsFixed(1)} km/L',
                  icon: Icons.local_gas_station_outlined,
                  subtitle: avgConsumption == null
                      ? '2+ tanques cheios'
                      : '${vm.fuels.length} abastecimento(s)',
                  onTap: () => _openPro('fuels'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricTile(
                  label: 'Combustível',
                  value: moneyBr(vm.fuelTotal),
                  icon: Icons.ev_station_outlined,
                  iconColor: tft.statusOk,
                  subtitle: 'Total registrado',
                  onTap: () => _openPro('fuels'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text('MANUTENÇÃO POR CATEGORIA', style: MotoCareText.overline),
          const SizedBox(height: 10),
          if (sorted.isEmpty)
            const TftCard(
              child: Text(
                'Sem manutenções registradas. Os gráficos aparecerão aqui quando você lançar serviços.',
                style: MotoCareText.tabularCaption,
              ),
            )
          else
            TftCard(
              child: Column(
                children: [
                  for (final entry in sorted)
                    CategoryBar(
                      label: entry.key,
                      amount: moneyBr(entry.value),
                      share: vm.maintTotal == 0
                          ? 0
                          : entry.value / vm.maintTotal,
                    ),
                ],
              ),
            ),
          const SizedBox(height: 20),
          const Text('COMBUSTÍVEL, ORÇAMENTOS E PDF', style: MotoCareText.overline),
          const SizedBox(height: 10),
          _shortcutCard(
            title: 'Abastecimentos e consumo',
            subtitle: 'Registros por km e média km/L entre tanques cheios',
            icon: Icons.local_gas_station_outlined,
            iconColor: tft.accent,
            onTap: () => _openPro('fuels'),
          ),
          const SizedBox(height: 12),
          _shortcutCard(
            title: 'Comparar orçamentos de oficinas',
            subtitle: 'Peças, mão de obra, garantia e menor valor total',
            icon: Icons.request_quote_outlined,
            iconColor: tft.statusWarning,
            onTap: () => _openPro('quotes'),
          ),
          const SizedBox(height: 12),
          _shortcutCard(
            title: 'Exportar relatório em PDF',
            subtitle: 'Histórico para impressão ou revenda (sem placa/fotos)',
            icon: Icons.picture_as_pdf_outlined,
            iconColor: tft.statusOk,
            onTap: () => _openPro('reports'),
          ),
        ],
      ),
    );
  }

  Widget _sectionBar(
    String title, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Row(
      children: [
        Expanded(child: Text(title, style: MotoCareText.overline)),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 44),
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            child: Text(actionLabel),
          ),
      ],
    );
  }

  Widget _shortcutCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    final tft = context.tft;
    return TftCard(
      onTap: onTap,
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
    );
  }

  IconData _categoryIcon(String cat) => switch (cat) {
    'Óleo e filtros' => Icons.oil_barrel_outlined,
    'Transmissão' => Icons.settings_outlined,
    'Pneus' => Icons.tire_repair,
    'Freios' => Icons.warning_amber_outlined,
    'Elétrica' => Icons.bolt,
    'Revisão' => Icons.fact_check_outlined,
    _ => Icons.build_outlined,
  };
}
