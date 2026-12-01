import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/di/dependency_injection.dart';
import '../controllers/auth_viewmodel.dart';

/// Limite para a imagem escolhida (o armazenamento local é pequeno,
/// principalmente no navegador).
const int _limiteBytes = 1024 * 1024; // 1 MB

enum _AcaoFoto { galeria, remover }

/// Abre as opções da foto de perfil local: escolher da galeria ou remover.
Future<void> mostrarOpcoesFoto(BuildContext context) async {
  final viewModel = injector.get<AuthViewModel>();
  final temFotoLocal = viewModel.state.fotoLocal.value != null;

  final acao = await showModalBottomSheet<_AcaoFoto>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_library_rounded),
            title: const Text('Escolher da galeria'),
            onTap: () => Navigator.of(sheetContext).pop(_AcaoFoto.galeria),
          ),
          if (temFotoLocal)
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded),
              title: const Text('Remover foto'),
              onTap: () => Navigator.of(sheetContext).pop(_AcaoFoto.remover),
            ),
        ],
      ),
    ),
  );

  if (acao == null) return;

  if (acao == _AcaoFoto.remover) {
    await viewModel.commands.removerFotoLocal();
    return;
  }

  try {
    final arquivo = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );
    if (arquivo == null) return; // usuário cancelou

    final bytes = await arquivo.readAsBytes();
    if (bytes.length > _limiteBytes) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Escolha uma imagem de até 1 MB.')),
        );
      }
      return;
    }

    await viewModel.commands.definirFotoLocal(bytes);
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível carregar a imagem.')),
      );
    }
  }
}
