import 'dart:typed_data';

/// Contrato do repositório da foto de perfil local.
///
/// A foto fica só no aparelho (SharedPreferences), por usuário. Existe para
/// contas criadas no próprio app; contas Google usam a foto do Google.
abstract interface class IFotoPerfilRepository {
  Future<Uint8List?> ler(String uid);
  Future<void> salvar(String uid, Uint8List bytes);
  Future<void> remover(String uid);
}
