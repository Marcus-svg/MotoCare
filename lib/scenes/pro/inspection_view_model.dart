import 'package:flutter/foundation.dart';

import '../../core/pro_repository.dart';
import '../../core/result.dart';
import '../../models/motorcycle.dart';

const inspectionPoints = <String, String>{
  'pneus': 'Pneus: pressão, desgaste e danos',
  'freios': 'Freios: acionamento e condição',
  'luzes': 'Farol, lanterna, setas e buzina',
  'fluidos': 'Fluidos e sinais de vazamento',
  'corrente': 'Corrente/transmissão (se aplicável)',
  'comandos': 'Acelerador, embreagem e comandos',
  'descanso': 'Descanso lateral e fixações',
};

/// Estado e envio online/offline da inspeção pré-pilotagem.
class InspectionViewModel extends ChangeNotifier {
  InspectionViewModel({
    required this.repo,
    required this.bike,
    required this.email,
    this.queue = const InspectionDraftQueue(),
  });

  final ProRepository repo;
  final Motorcycle bike;
  final String email;
  final InspectionDraftQueue queue;

  final Map<String, String> _statuses = {
    for (final k in inspectionPoints.keys) k: 'unknown',
  };
  bool _saving = false;

  bool get saving => _saving;
  String statusFor(String key) => _statuses[key] ?? 'unknown';

  void setStatus(String key, String status) {
    if (_statuses[key] == status) return;
    _statuses[key] = status;
    notifyListeners();
  }

  Future<Result<String>> save({
    required String mileageText,
    required String notes,
    required bool offline,
  }) async {
    if (_saving) return const Failure('Envio já em andamento.');
    final km = int.tryParse(mileageText.trim());
    if (km == null || km < 0) {
      return const Failure('Quilometragem inválida.');
    }
    final now = DateTime.now();
    final date =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final rec = <String, dynamic>{
      'motorcycleId': bike.id,
      'date': date,
      'mileage': km,
      'notes': notes.trim(),
      'items': [
        for (final e in _statuses.entries) {'key': e.key, 'status': e.value},
      ],
    };

    _saving = true;
    notifyListeners();
    try {
      if (offline) {
        await queue.save(email, bike.id, rec);
        return const Success(
          'Rascunho salvo no dispositivo. Envie quando tiver conexão.',
        );
      } else {
        await repo.save('inspections', rec);
        return const Success('Inspeção registrada no servidor.');
      }
    } catch (e) {
      return Failure('$e. Você pode salvar um rascunho offline.');
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
