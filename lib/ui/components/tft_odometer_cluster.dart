import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../models/motorcycle.dart';
import '../../theme/motocare_theme.dart';
import 'status_badge.dart';

/// Painel principal estilo cluster TFT: odômetro em destaque tabular, status e ação rápida.
class TftOdometerCluster extends StatelessWidget {
  const TftOdometerCluster({
    required this.bike,
    required this.onUpdateMileage,
    super.key,
    this.statusState = 'unknown',
    this.statusLabel,
    this.nextServiceLabel,
    this.nextServiceDetail,
    this.progress,
    this.onStatusTap,
  });

  final Motorcycle bike;
  final VoidCallback onUpdateMileage;
  final String statusState;
  final String? statusLabel;
  final String? nextServiceLabel;
  final String? nextServiceDetail;
  final double? progress;
  final VoidCallback? onStatusTap;

  @override
  Widget build(BuildContext context) {
    final tft = context.tft;
    final statusColor = tft.colorForStatus(statusState);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1F242E), Color(0xFF151820)],
        ),
        border: Border.all(color: tft.border),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onStatusTap,
                child: StatusBadge.fromPlanState(
                  context,
                  statusState,
                  label: statusLabel,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: tft.surfaceElevated,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: tft.border),
                ),
                child: Text(
                  '${bike.year}${bike.plate.isEmpty ? '' : ' • ${bike.plate}'}',
                  style: MotoCareText.tabularCaption.copyWith(
                    fontSize: 12,
                    color: tft.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            bike.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: tft.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          const Text('ODÔMETRO ATUAL', style: MotoCareText.overline),
          const SizedBox(height: 4),
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: bike.mileage, end: bike.mileage),
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(kmBr(value), style: MotoCareText.odometer),
                  ),
                ),
                const SizedBox(width: 8),
                const Text('km', style: MotoCareText.odometerUnit),
              ],
            ),
          ),
          if (nextServiceLabel != null) ...[
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text(
                    nextServiceLabel!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: MotoCareText.tabularCaption.copyWith(
                      color: tft.textPrimary,
                    ),
                  ),
                ),
                if (nextServiceDetail != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    nextServiceDetail!,
                    style: MotoCareText.tabularCaption.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Container(
                height: 6,
                color: tft.surfaceElevated,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: (progress ?? 0.0).clamp(0.06, 1.0),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                      color: statusColor,
                    ),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                backgroundColor: tft.surfaceElevated.withValues(alpha: 0.7),
                side: BorderSide(color: tft.accent.withValues(alpha: 0.45)),
                foregroundColor: tft.textPrimary,
              ),
              onPressed: onUpdateMileage,
              icon: Icon(Icons.speed, color: tft.accent, size: 20),
              label: const Text('Atualizar odômetro'),
            ),
          ),
        ],
      ),
    );
  }
}
