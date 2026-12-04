import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../core/pro_repository.dart';
import '../../core/result.dart';
import '../../models/motorcycle.dart';

/// Estado e envio de comprovantes em imagem (JPG/PNG/WebP até 540 KB).
class FileCaptureViewModel extends ChangeNotifier {
  FileCaptureViewModel({required this.repo, required this.bike});

  final ProRepository repo;
  final Motorcycle bike;

  Uint8List? _bytes;
  String _kind = 'invoice';
  String _mime = 'image/jpeg';
  bool _busy = false;

  Uint8List? get bytes => _bytes;
  String get kind => _kind;
  String get mime => _mime;
  bool get busy => _busy;

  void setKind(String value) {
    if (_kind == value) return;
    _kind = value;
    notifyListeners();
  }

  Result<void> setImageData({
    required Uint8List data,
    required String fileName,
  }) {
    if (data.length > 540000) {
      return const Failure(
        'Imagem muito grande. Selecione uma imagem menor que 540 KB.',
      );
    }
    final extension = fileName.toLowerCase().split('.').last;
    if (!['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
      return const Failure('Escolha uma imagem JPG, PNG ou WebP.');
    }
    _bytes = data;
    _mime = extension == 'png'
        ? 'image/png'
        : extension == 'webp'
            ? 'image/webp'
            : 'image/jpeg';
    notifyListeners();
    return const Success(null);
  }

  Future<Result<void>> save(String title) async {
    if (_busy) return const Failure('Envio já em andamento.');
    if (_bytes == null || title.trim().isEmpty) {
      return const Failure('Informe título e escolha uma imagem.');
    }
    _busy = true;
    notifyListeners();
    final now = DateTime.now();
    final date =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    try {
      await repo.save('files', {
        'motorcycleId': bike.id,
        'kind': _kind,
        'title': title.trim(),
        'date': date,
        'mime': _mime,
        'base64': base64Encode(_bytes!),
      });
      return const Success(null);
    } catch (e) {
      return Failure('Falha ao enviar: $e');
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
