import 'package:flutter/material.dart';
import 'package:signals_flutter/signals_flutter.dart';

import '../../core/di/dependency_injection.dart';
import '../../domain/models/usuario.dart';
import '../controllers/auth_viewmodel.dart';
import '../functions/foto_perfil_picker.dart';
import 'foto_perfil.dart';

/// Foto do usuário logado, lendo o estado de autenticação.
///
/// Prioridade: foto local (escolhida no aparelho) > foto do Google > iniciais.
/// Com [editavel] e conta criada no próprio app (e-mail e senha), o toque
/// abre as opções para escolher ou remover a foto local. Contas Google usam
/// a foto do Google e não são editáveis.
class FotoPerfilUsuario extends StatelessWidget {
  final double raio;
  final bool editavel;
  final Color? corFundo;
  final Color? corTexto;
  final Widget? fallback;

  const FotoPerfilUsuario({
    super.key,
    this.raio = 24,
    this.editavel = false,
    this.corFundo,
    this.corTexto,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    final authViewModel = injector.get<AuthViewModel>();

    return Watch((context) {
      final usuario = authViewModel.state.usuario.value;
      final fotoLocal = authViewModel.state.fotoLocal.value;

      final avatar = FotoPerfil(
        fotoUrl: usuario?.foto,
        fotoBytes: fotoLocal,
        nome: usuario?.nome ?? '',
        raio: raio,
        corFundo: corFundo,
        corTexto: corTexto,
        fallback: fallback,
      );

      final podeEditar =
          editavel && usuario?.provider == AuthProvider.emailSenha;
      if (!podeEditar) return avatar;

      final colorScheme = Theme.of(context).colorScheme;
      return GestureDetector(
        onTap: () => mostrarOpcoesFoto(context),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            avatar,
            Positioned(
              right: -2,
              bottom: -2,
              child: CircleAvatar(
                radius: raio * 0.4,
                backgroundColor: colorScheme.secondary,
                child: Icon(
                  Icons.camera_alt_rounded,
                  size: raio * 0.45,
                  color: colorScheme.onSecondary,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
