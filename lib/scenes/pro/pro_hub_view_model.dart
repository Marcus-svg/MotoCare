import 'package:flutter/foundation.dart';

import '../../core/garage_controller.dart';
import '../../core/pro_repository.dart';
import '../../core/result.dart';
import '../../core/session_controller.dart';
import '../../models/motorcycle.dart';

/// Estado e operações da Central MotoCare Pro (inspeções, combustível, orçamentos, peças, arquivos, assistente e PDF).
class ProHubViewModel extends ChangeNotifier {
  ProHubViewModel({
    required this.session,
    required this.garage,
    required this.repo,
    this.initialSection = 'home',
    this.drafts = const InspectionDraftQueue(),
  }) : _section = initialSection;

  final SessionController session;
  final GarageController garage;
  final ProRepository repo;
  final String initialSection;
  final InspectionDraftQueue drafts;

  String _section;
  bool _busy = false;
  String? _error;
  Map<String, List<RecordMap>> _data = {};
  RecordMap _guide = {};
  String? _currentBikeId;
  RecordMap? _lastAnswer;

  String get section => _section;
  bool get busy => _busy;
  String? get error => _error;
  RecordMap get guide => _guide;
  RecordMap? get lastAnswer => _lastAnswer;
  Motorcycle? get bike => garage.selectedBike;

  List<RecordMap> items(String table) => _data[table] ?? [];

  void goTo(String key) {
    if (_section == key) return;
    _section = key;
    notifyListeners();
  }

  Future<void> load() async {
    final b = bike;
    if (b == null) {
      _data = {};
      _busy = false;
      notifyListeners();
      return;
    }
    _busy = true;
    _error = null;
    _currentBikeId = b.id;
    notifyListeners();
    try {
      const names = ['plans', 'inspections', 'fuels', 'quotes', 'parts', 'files'];
      final values = await Future.wait<dynamic>([
        for (final n in names) repo.list(n, b.id),
        repo.guide(b.id),
      ]);
      if (_currentBikeId != b.id) return;
      _data = {
        for (var i = 0; i < names.length; i++)
          names[i]: values[i] as List<RecordMap>,
      };
      _guide = values.last as RecordMap;
    } catch (e) {
      _error = e.toString();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<Result<void>> remove(String table, String id) async {
    try {
      await repo.remove(table, id);
      await load();
      return const Success(null);
    } catch (e) {
      return Failure('Erro: $e');
    }
  }

  Future<Result<String>> synchronizeDrafts() async {
    final b = bike;
    if (b == null) return const Failure('Nenhuma moto selecionada.');
    try {
      final sent = await drafts.synchronize(session.email ?? '', b.id, repo);
      await load();
      return Success('$sent rascunho(s) enviados.');
    } catch (e) {
      return Failure('Não foi possível sincronizar: $e');
    }
  }

  Future<Result<void>> askAssistant(String text) async {
    final b = bike;
    if (b == null) return const Failure('Nenhuma moto selecionada.');
    if (text.trim().length < 3) {
      return const Failure('Escreva uma pergunta.');
    }
    _busy = true;
    notifyListeners();
    try {
      _lastAnswer = await repo.answer(b.id, text.trim());
      return const Success(null);
    } catch (e) {
      return Failure('Falha na consulta: $e');
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
