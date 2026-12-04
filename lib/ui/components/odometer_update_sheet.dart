import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/formatters.dart';
import '../../models/motorcycle.dart';
import '../../theme/motocare_theme.dart';

/// Bottom Sheet ergonômico para atualizar odômetro com incrementos rápidos (+50, +100, +500 km).
Future<int?> showOdometerUpdateSheet(BuildContext context, Motorcycle bike) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => _OdometerSheetBody(bike: bike),
  );
}

class _OdometerSheetBody extends StatefulWidget {
  const _OdometerSheetBody({required this.bike});

  final Motorcycle bike;

  @override
  State<_OdometerSheetBody> createState() => _OdometerSheetBodyState();
}

class _OdometerSheetBodyState extends State<_OdometerSheetBody> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.bike.mileage.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addKm(int delta) {
    HapticFeedback.selectionClick();
    final current = int.tryParse(_controller.text.trim()) ?? widget.bike.mileage;
    final next = (current < widget.bike.mileage ? widget.bike.mileage : current) + delta;
    setState(() {
      _controller.text = next.toString();
      _error = null;
    });
  }

  void _submit() {
    final km = int.tryParse(_controller.text.trim());
    if (km == null || km < widget.bike.mileage) {
      setState(() {
        _error = 'Informe um valor igual ou maior que ${kmBr(widget.bike.mileage)} km.';
      });
      return;
    }
    HapticFeedback.mediumImpact();
    Navigator.pop(context, km);
  }

  @override
  Widget build(BuildContext context) {
    final tft = context.tft;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('ATUALIZAR ODÔMETRO', style: MotoCareText.overline),
            const SizedBox(height: 4),
            Text(
              '${widget.bike.label} • atual ${kmBr(widget.bike.mileage)} km',
              style: MotoCareText.tabularCaption.copyWith(
                fontSize: 14,
                color: tft.textPrimary,
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              style: MotoCareText.heroMoney.copyWith(fontSize: 28),
              decoration: InputDecoration(
                labelText: 'Odômetro atual (km)',
                suffixText: 'km',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final delta in const [50, 100, 500]) ...[
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        onPressed: () => _addKm(delta),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          backgroundColor: tft.surfaceElevated,
                        ),
                        child: Text(
                          '+$delta km',
                          style: MotoCareText.tabularBody.copyWith(
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (delta != 500) const SizedBox(width: 8),
                ],
              ],
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.check),
              label: const Text('Salvar quilometragem'),
            ),
          ],
        ),
      ),
    );
  }
}
