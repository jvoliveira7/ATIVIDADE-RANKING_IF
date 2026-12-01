import 'package:flutter/material.dart';

/// Foto de perfil do usuário autenticado.
///
/// Mostra a foto que o Google já entrega no login (`photoURL`, guardada em
/// `Usuario.foto`). Não existe troca de foto: o app só exibe a que veio da
/// conta Google, então não precisa de Firebase Storage (que é pago).
///
/// Quando não há foto (login por e-mail e senha) ou o carregamento falha,
/// mostra as iniciais do nome — ou [fallback], se o nome estiver vazio.
class FotoPerfil extends StatefulWidget {
  final String? fotoUrl;
  final String nome;
  final double raio;
  final Color? corFundo;
  final Color? corTexto;
  final Widget? fallback;

  const FotoPerfil({
    super.key,
    required this.fotoUrl,
    required this.nome,
    this.raio = 24,
    this.corFundo,
    this.corTexto,
    this.fallback,
  });

  @override
  State<FotoPerfil> createState() => _FotoPerfilState();
}

class _FotoPerfilState extends State<FotoPerfil> {
  bool _falhou = false;

  @override
  void didUpdateWidget(covariant FotoPerfil antigo) {
    super.didUpdateWidget(antigo);
    // Foto nova (outro login): tenta carregar de novo.
    if (antigo.fotoUrl != widget.fotoUrl) _falhou = false;
  }

  /// O Google devolve a foto em 96px (`...=s96-c`); pede um tamanho maior
  /// para não ficar borrada em telas de alta densidade.
  String? get _url {
    final url = widget.fotoUrl;
    if (url == null || url.isEmpty) return null;
    final tamanho = (widget.raio * 4).round();
    return url.replaceFirst(RegExp(r'=s\d+-c$'), '=s$tamanho-c');
  }

  String get _iniciais {
    final partes = widget.nome
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (partes.isEmpty) return '';
    if (partes.length == 1) return partes.first[0].toUpperCase();
    return (partes.first[0] + partes.last[0]).toUpperCase();
  }

  void _aoFalhar() {
    // Adia para depois do frame: o callback pode disparar durante o build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _falhou = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final url = _url;
    final temFoto = url != null && !_falhou;
    final corTexto = widget.corTexto ?? colorScheme.onPrimaryContainer;

    Widget? conteudo;
    if (!temFoto) {
      conteudo = _iniciais.isNotEmpty
          ? Text(
              _iniciais,
              style: TextStyle(
                color: corTexto,
                fontWeight: FontWeight.w600,
                fontSize: widget.raio * 0.8,
              ),
            )
          : (widget.fallback ??
              Icon(Icons.person_rounded, color: corTexto, size: widget.raio));
    }

    return CircleAvatar(
      radius: widget.raio,
      backgroundColor: widget.corFundo ?? colorScheme.primaryContainer,
      backgroundImage: temFoto ? NetworkImage(url) : null,
      onBackgroundImageError: temFoto ? (_, _) => _aoFalhar() : null,
      child: conteudo,
    );
  }
}
