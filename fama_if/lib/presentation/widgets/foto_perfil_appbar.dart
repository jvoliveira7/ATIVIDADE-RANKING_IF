import 'package:flutter/material.dart';

import 'foto_perfil_usuario.dart';

/// Foto do usuário logado para o canto do AppBar (`actions`).
class FotoPerfilAppBar extends StatelessWidget {
  const FotoPerfilAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(right: 12),
      child: FotoPerfilUsuario(raio: 16),
    );
  }
}
