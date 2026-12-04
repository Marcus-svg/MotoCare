import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/motocare_theme.dart';
import 'tft_card.dart';

enum QuickActionChoice { service, odometer, fuel, inspection }

/// Bottom Sheet de ação rápida para uso com uma mão (alvos >= 48px).
Future<QuickActionChoice?> showQuickActionSheet(
  BuildContext context, {
  required String bikeLabel,
}) {
  HapticFeedback.lightImpact();
  return showModalBottomSheet<QuickActionChoice>(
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
              const Text('AÇÃO RÁPIDA', style: MotoCareText.overline),
              const SizedBox(height: 4),
              Text(
                bikeLabel,
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                key: const Key('quick_action_service'),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  Navigator.pop(sheetContext, QuickActionChoice.service);
                },
                icon: const Icon(Icons.build_outlined),
                label: const Text('Registrar novo serviço'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const Key('quick_action_odometer'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  side: BorderSide(color: tft.accent.withValues(alpha: 0.45)),
                ),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  Navigator.pop(sheetContext, QuickActionChoice.odometer);
                },
                icon: Icon(Icons.speed, color: tft.accent),
                label: const Text('Atualizar odômetro'),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TftCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        Navigator.pop(sheetContext, QuickActionChoice.fuel);
                      },
                      child: Row(
                        children: [
                          Icon(
                            Icons.local_gas_station_outlined,
                            color: tft.accent,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Abastecer',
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
                        vertical: 14,
                      ),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        Navigator.pop(
                          sheetContext,
                          QuickActionChoice.inspection,
                        );
                      },
                      child: Row(
                        children: [
                          Icon(
                            Icons.fact_check_outlined,
                            color: tft.statusOk,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Inspeção',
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
            ],
          ),
        ),
      );
    },
  );
}
