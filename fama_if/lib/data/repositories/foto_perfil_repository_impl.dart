import 'dart:convert';
import 'dart:typed_data';

import '../services/i_local_storage_service.dart';
import 'i_foto_perfil_repository.dart';

/// Converte a imagem (bytes) em base64 para guardar como texto no
/// armazenamento local, e faz o caminho inverso na leitura.
final class FotoPerfilRepositoryImpl implements IFotoPerfilRepository {
  final ILocalStorageService _localStorage;

  FotoPerfilRepositoryImpl({required ILocalStorageService localStorage})
      : _localStorage = localStorage;

  @override
  Future<Uint8List?> ler(String uid) async {
    final texto = await _localStorage.lerFotoPerfil(uid);
    if (texto == null || texto.isEmpty) return null;
    try {
      return base64Decode(texto);
    } catch (_) {
      // Valor corrompido não pode derrubar o app: ignora e mostra iniciais.
      return null;
    }
  }

  @override
  Future<void> salvar(String uid, Uint8List bytes) =>
      _localStorage.salvarFotoPerfil(uid, base64Encode(bytes));

  @override
  Future<void> remover(String uid) => _localStorage.removerFotoPerfil(uid);
}
