import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/motocare_theme.dart';

class FilterPillOption<T> {
  const FilterPillOption({
    required this.value,
    required this.label,
    this.count,
    this.accentColor,
  });

  final T value;
  final String label;
  final int? count;
  final Color? accentColor;
}

/// Faixa horizontal de filtros táteis (altura mínima 44px) com destaque TFT.
class FilterPillBar<T> extends StatelessWidget {
  const FilterPillBar({
    required this.options,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<FilterPillOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final tft = context.tft;
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final option = options[index];
          final active = option.value == selected;
          final color = option.accentColor ?? tft.accent;
          return Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: () {
                HapticFeedback.selectionClick();
                onSelected(option.value);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: active ? color.withValues(alpha: 0.16) : tft.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: active ? color : tft.border,
                    width: active ? 1.4 : 1,
                  ),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      option.label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        color: active ? tft.textPrimary : tft.textSecondary,
                      ),
                    ),
                    if (option.count != null) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? color
                              : tft.surfaceElevated,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${option.count}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: active ? Colors.white : tft.textSecondary,
                            fontFeatures: MotoCareText.tabular,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
