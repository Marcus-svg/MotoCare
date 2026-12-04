import 'dart:convert';
import 'dart:typed_data';

import 'package:carteira_design_system/carteira_design_system.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/pro_repository.dart';
import '../../models/motorcycle.dart';
import '../../ui/tft_ui.dart';

class FileCaptureView extends StatefulWidget {
  const FileCaptureView({required this.repo, required this.bike, super.key});

  final ProRepository repo;
  final Motorcycle bike;

  @override
  State<FileCaptureView> createState() => _FileCaptureViewState();
}

class _FileCaptureViewState extends State<FileCaptureView> {
  final title = TextEditingController();
  Uint8List? bytes;
  String kind = 'invoice', mime = 'image/jpeg';
  bool busy = false;

  @override
  void dispose() {
    title.dispose();
    super.dispose();
  }

  void _message(String s) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  }

  Future<void> _choose(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: source,
        maxWidth: 1100,
        maxHeight: 1100,
        imageQuality: 55,
      );
      if (image == null) return;
      final data = await image.readAsBytes();
      if (data.length > 540000) {
        _message(
          'Imagem muito grande. Selecione uma imagem menor que 540 KB.',
        );
        return;
      }
      final extension = image.name.toLowerCase().split('.').last;
      if (!['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
        _message('Escolha uma imagem JPG, PNG ou WebP.');
        return;
      }
      setState(() {
        bytes = data;
        mime = extension == 'png'
            ? 'image/png'
            : extension == 'webp'
                ? 'image/webp'
                : 'image/jpeg';
      });
    } catch (e) {
      _message('Não foi possível acessar imagem/câmera: $e');
    }
  }

  Future<void> _save() async {
    if (bytes == null || title.text.trim().isEmpty) {
      _message('Informe título e escolha uma imagem.');
      return;
    }
    setState(() => busy = true);
    final now = DateTime.now();
    final date =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    try {
      await widget.repo.save('files', {
        'motorcycleId': widget.bike.id,
        'kind': kind,
        'title': title.text.trim(),
        'date': date,
        'mime': mime,
        'base64': base64Encode(bytes!),
      });
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) _message('Falha ao enviar: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Novo comprovante',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.only(top: 12, bottom: 48),
            children: [
              TftCard(
                child: const Text(
                  'Fotos de notas, odômetro e peças são guardadas na API local de demonstração. Nenhum texto é extraído automaticamente.',
                  style: MotoCareText.tabularCaption,
                ),
              ),
              const SizedBox(height: 16),
              TftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      label: 'Descrição da foto',
                      controller: title,
                      prefixIcon: Icons.description_outlined,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: kind,
                      decoration: const InputDecoration(
                        labelText: 'Tipo de registro',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'invoice',
                          child: Text('Nota fiscal / orçamento'),
                        ),
                        DropdownMenuItem(
                          value: 'odometer',
                          child: Text('Hodômetro'),
                        ),
                        DropdownMenuItem(
                          value: 'service',
                          child: Text('Serviço / peça'),
                        ),
                        DropdownMenuItem(value: 'other', child: Text('Outro')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => kind = v);
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _choose(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_outlined),
                            label: const Text('Galeria'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _choose(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt_outlined),
                            label: const Text('Câmera'),
                          ),
                        ),
                      ],
                    ),
                    if (bytes != null) ...[
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(
                          bytes!,
                          height: 240,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${(bytes!.length / 1024).round()} KB selecionados',
                        style: MotoCareText.tabularCaption,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              AppButton(
                label: 'Guardar comprovante',
                icon: Icons.cloud_upload,
                isLoading: busy,
                onPressed: busy ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StoredImageView extends StatelessWidget {
  const StoredImageView({required this.repo, required this.id, super.key});

  final ProRepository repo;
  final String id;

  @override
  Widget build(BuildContext context) => AppScaffold(
    title: 'Comprovante',
    body: FutureBuilder<RecordMap>(
      future: repo.file(id),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return StateView.error(
            message: 'Não foi possível abrir: ${snapshot.error}',
          );
        }
        if (!snapshot.hasData) {
          return const StateView.loading(message: 'Carregando imagem...');
        }
        final file = snapshot.data!;
        return Center(
          child: ListView(
            padding: const EdgeInsets.only(top: 12, bottom: 32),
            children: [
              Text(
                file['title']?.toString() ?? 'Comprovante',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 14),
              TftCard(
                padding: const EdgeInsets.all(8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    base64Decode(file['base64'].toString()),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}
