import 'package:flutter/material.dart';

import '../../theme/motocare_theme.dart';

/// Badge semântica para estados de manutenção (em dia, próximo, vencido, desconhecido).
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    required this.label,
    required this.color,
    super.key,
    this.showDot = true,
  });

  factory StatusBadge.fromPlanState(
    BuildContext context,
    String state, {
    Key? key,
    String? label,
  }) {
    final tft = context.tft;
    final defaultLabel = switch (state) {
      'ok' => 'Em dia',
      'upcoming' => 'Próximo prazo',
      'overdue' => 'Vencido',
      _ => 'Sem histórico',
    };
    return StatusBadge(
      key: key,
      label: label ?? defaultLabel,
      color: tft.colorForStatus(state),
    );
  }

  final String label;
  final Color color;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.34)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
              height: 1.1,
              fontFeatures: MotoCareText.tabular,
            ),
          ),
        ],
      ),
    );
  }
}
