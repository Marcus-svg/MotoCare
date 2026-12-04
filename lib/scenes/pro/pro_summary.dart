import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../core/pro_repository.dart';
import '../../models/motorcycle.dart';
import '../../ui/tft_ui.dart';

class ProDueSummary extends StatefulWidget {
  const ProDueSummary({
    required this.bike,
    required this.api,
    required this.open,
    this.refreshToken = 0,
    super.key,
  });

  final Motorcycle bike;
  final ApiClient api;
  final VoidCallback open;
  final int refreshToken;

  @override
  State<ProDueSummary> createState() => _ProDueSummaryState();
}

class _ProDueSummaryState extends State<ProDueSummary> {
  late Future<List<RecordMap>> plans;

  @override
  void initState() {
    super.initState();
    plans = ProRepository(widget.api).list('plans', widget.bike.id);
  }

  @override
  void didUpdateWidget(covariant ProDueSummary oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bike.id != widget.bike.id ||
        oldWidget.bike.mileage != widget.bike.mileage ||
        oldWidget.bike.alertKm != widget.bike.alertKm ||
        oldWidget.bike.alertDays != widget.bike.alertDays ||
        oldWidget.refreshToken != widget.refreshToken) {
      plans = ProRepository(widget.api).list('plans', widget.bike.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tft = context.tft;
    return FutureBuilder<List<RecordMap>>(
      future: plans,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return TftCard(
            onTap: widget.open,
            child: Row(
              children: [
                Icon(Icons.event_note_outlined, color: tft.textSecondary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PLANO DE MANUTENÇÃO',
                        style: MotoCareText.overline,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        snapshot.hasError
                            ? 'Não foi possível carregar prazos'
                            : 'Consultando agenda...',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: tft.textSecondary),
              ],
            ),
          );
        }

        final rows = snapshot.data!;
        int count(String status) =>
            rows.where((r) => (r['due'] as Map?)?['state'] == status).length;
        final overdue = count('overdue');
        final soon = count('upcoming');
        final unknown = count('unknown');

        final state = overdue > 0
            ? 'overdue'
            : soon > 0
            ? 'upcoming'
            : unknown > 0
            ? 'unknown'
            : 'ok';
        final color = tft.colorForStatus(state);

        final title = overdue > 0
            ? '$overdue serviço(s) com prazo vencido'
            : soon > 0
            ? '$soon serviço(s) próximo(s) do prazo'
            : unknown > 0
            ? '$unknown item(ns) sem histórico confirmado'
            : 'Prazos programados em dia';

        return TftCard(
          accentColor: color,
          onTap: widget.open,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'PLANO PREVENTIVO',
                          style: MotoCareText.overline,
                        ),
                        const Spacer(),
                        StatusBadge.fromPlanState(context, state),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontFeatures: MotoCareText.tabular,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Antecedência: ${widget.bike.alertKm} km ou ${widget.bike.alertDays} dias',
                      style: MotoCareText.tabularCaption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, color: tft.textSecondary),
            ],
          ),
        );
      },
    );
  }
}
