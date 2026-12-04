import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/formatters.dart';
import '../../models/motorcycle.dart';
import '../../theme/motocare_theme.dart';
import 'tft_card.dart';

/// Bottom Sheet da Garagem: troca rápida de moto em foco, edição, exclusão e novo cadastro.
Future<void> showGarageSwitcherSheet(
  BuildContext context, {
  required List<Motorcycle> motorcycles,
  required String? selectedBikeId,
  required ValueChanged<String> onSelect,
  required ValueChanged<Motorcycle> onDetails,
  required ValueChanged<Motorcycle> onEdit,
  required ValueChanged<Motorcycle> onDelete,
  required VoidCallback onAdd,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      final tft = sheetContext.tft;
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.78,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('MINHA GARAGEM', style: MotoCareText.overline),
                const SizedBox(height: 4),
                Text(
                  motorcycles.isEmpty
                      ? 'Nenhuma motocicleta cadastrada'
                      : '${motorcycles.length} motocicleta(s) na garagem',
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                if (motorcycles.isNotEmpty)
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: motorcycles.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final bike = motorcycles[index];
                        final active = bike.id == selectedBikeId;
                        return TftCard(
                          borderColor: active ? tft.accent : tft.border,
                          accentColor: active ? tft.accent : null,
                          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            Navigator.pop(sheetContext);
                            onSelect(bike.id);
                          },
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: active
                                      ? tft.accentSoft
                                      : tft.surfaceElevated,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.two_wheeler,
                                  color: active ? tft.accent : tft.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      bike.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${bike.year} • ${kmBr(bike.mileage)} km'
                                      '${bike.plate.isEmpty ? '' : ' • ${bike.plate}'}',
                                      style: MotoCareText.tabularCaption,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Ficha da moto',
                                icon: Icon(
                                  Icons.info_outline,
                                  size: 20,
                                  color: tft.accent,
                                ),
                                onPressed: () {
                                  Navigator.pop(sheetContext);
                                  onDetails(bike);
                                },
                              ),
                              IconButton(
                                tooltip: 'Editar moto',
                                icon: const Icon(Icons.edit_outlined, size: 20),
                                onPressed: () {
                                  Navigator.pop(sheetContext);
                                  onEdit(bike);
                                },
                              ),
                              IconButton(
                                tooltip: 'Excluir moto',
                                icon: Icon(
                                  Icons.delete_outline,
                                  size: 20,
                                  color: tft.statusOverdue,
                                ),
                                onPressed: () {
                                  Navigator.pop(sheetContext);
                                  onDelete(bike);
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    onAdd();
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Adicionar motocicleta'),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
