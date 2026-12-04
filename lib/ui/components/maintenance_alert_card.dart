import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/garage_controller.dart';
import '../../core/revision_schedule.dart';
import '../../models/maintenance_record.dart';
import '../../theme/motocare_theme.dart';
import 'status_badge.dart';
import 'tft_card.dart';

/// Card de alerta de revisão com barra lateral semântica e destaque tabular.
class MaintenanceAlertCard extends StatelessWidget {
  const MaintenanceAlertCard({
    required this.alert,
    required this.onTap,
    super.key,
  });

  final DueAlert alert;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tft = context.tft;
    final overdue = alert.status == MaintenanceDue.overdue;
    final color = overdue ? tft.statusOverdue : tft.statusWarning;
    final kmLeft = RevisionSchedule.remainingKm(
      currentMileage: alert.bike.mileage,
      nextDueKm: alert.record.nextDueKm,
    );

    final primaryMetric = kmLeft != null
        ? (kmLeft <= 0
              ? '+${kmBr(-kmLeft)} km vencido'
              : 'Faltam ${kmBr(kmLeft)} km')
        : (alert.record.nextDueDate != null
              ? 'Até ${dateBr(alert.record.nextDueDate!)}'
              : 'Revisar agora');

    final secondaryDetail = <String>[
      alert.record.category,
      if (kmLeft != null && alert.record.nextDueDate != null)
        'Até ${dateBr(alert.record.nextDueDate!)}',
    ].join(' • ');

    return TftCard(
      accentColor: color,
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusBadge(
                      label: overdue ? 'Prazo vencido' : 'Revisão próxima',
                      color: color,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        primaryMetric,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: MotoCareText.tabularBody.copyWith(
                          color: color,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  alert.record.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (secondaryDetail.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    secondaryDetail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: MotoCareText.tabularCaption,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right, color: tft.textSecondary),
        ],
      ),
    );
  }
}
