import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Avatar de perfil.
///
/// Ordem de prioridade: foto local ([fotoBytes], escolhida no aparelho por
/// contas criadas no app) > foto do Google ([fotoUrl], o `photoURL` guardado
/// em `Usuario.foto`) > iniciais do nome (ou [fallback], se o nome estiver
/// vazio). Se a imagem falhar ao carregar, também cai nas iniciais.
///
/// Nada é enviado para a nuvem: não usa Firebase Storage (que é pago).
class FotoPerfil extends StatelessWidget {
  final String? fotoUrl;

  /// Foto escolhida no aparelho. Tem prioridade sobre [fotoUrl].
  final Uint8List? fotoBytes;
  final String nome;
  final double raio;
  final Color? corFundo;
  final Color? corTexto;
  final Widget? fallback;

  const FotoPerfil({
    super.key,
    required this.fotoUrl,
    this.fotoBytes,
    required this.nome,
    this.raio = 24,
    this.corFundo,
    this.corTexto,
    this.fallback,
  });

  String get _iniciais {
    final partes =
        nome.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (partes.isEmpty) return '';
    if (partes.length == 1) return partes.first[0].toUpperCase();
    return (partes.first[0] + partes.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cor = corTexto ?? colorScheme.onPrimaryContainer;

    // Mostrado quando não há foto ou ela não carrega.
    final alternativo = _iniciais.isNotEmpty
        ? Text(
            _iniciais,
            style: TextStyle(
              color: cor,
              fontWeight: FontWeight.w600,
              fontSize: raio * 0.8,
            ),
          )
        : (fallback ?? Icon(Icons.person_rounded, color: cor, size: raio));

    final url = fotoUrl;
    final bytes = fotoBytes;
    final dobro = raio * 2;

    Widget? imagem;
    if (bytes != null && bytes.isNotEmpty) {
      imagem = Image.memory(
        bytes,
        width: dobro,
        height: dobro,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => alternativo,
      );
    } else if (url != null && url.isNotEmpty) {
      imagem = Image.network(
        url,
        width: dobro,
        height: dobro,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => alternativo,
      );
    }

    return CircleAvatar(
      radius: raio,
      backgroundColor: corFundo ?? colorScheme.primaryContainer,
      child: imagem == null ? alternativo : ClipOval(child: imagem),
    );
  }
}
