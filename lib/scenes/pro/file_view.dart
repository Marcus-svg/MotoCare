import 'dart:convert';

import 'package:carteira_design_system/carteira_design_system.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/pro_repository.dart';
import '../../core/result.dart';
import '../../ui/tft_ui.dart';
import 'file_capture_view_model.dart';

class FileCaptureView extends StatefulWidget {
  const FileCaptureView({
    required this.viewModel,
    this.ownsViewModel = false,
    super.key,
  });

  final FileCaptureViewModel viewModel;
  final bool ownsViewModel;

  @override
  State<FileCaptureView> createState() => _FileCaptureViewState();
}

class _FileCaptureViewState extends State<FileCaptureView> {
  final title = TextEditingController();

  @override
  void dispose() {
    title.dispose();
    if (widget.ownsViewModel) widget.viewModel.dispose();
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
      final result = widget.viewModel.setImageData(
        data: data,
        fileName: image.name,
      );
      if (!mounted) return;
      if (result case Failure(:final message)) {
        _message(message);
      }
    } catch (e) {
      if (mounted) _message('Não foi possível acessar imagem/câmera: $e');
    }
  }

  Future<void> _save() async {
    final result = await widget.viewModel.save(title.text);
    if (!mounted) return;
    switch (result) {
      case Success():
        Navigator.pop(context, true);
      case Failure(:final message):
        _message(message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    return AppScaffold(
      title: 'Novo comprovante',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListenableBuilder(
            listenable: vm,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.only(top: 12, bottom: 48),
              children: [
                const TftCard(
                  child: Text(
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
                        initialValue: vm.kind,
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
                          DropdownMenuItem(
                            value: 'other',
                            child: Text('Outro'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) vm.setKind(v);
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
                      if (vm.bytes case final imageBytes?) ...[
                        const SizedBox(height: 14),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(
                            imageBytes,
                            height: 240,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${(imageBytes.length / 1024).round()} KB selecionados',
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
                  isLoading: vm.busy,
                  onPressed: vm.busy ? null : _save,
                ),
              ],
            ),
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
