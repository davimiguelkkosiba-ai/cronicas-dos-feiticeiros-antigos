/// Save no próprio aparelho, em duas cópias.
library;

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../dominio/pergunta.dart';
import '../dominio/progresso.dart';
import 'repositorio_progresso.dart';

/// Guarda o progresso em JSON nas preferências do aparelho.
///
/// A gravação das preferências não é garantida, então antes de sobrescrever o
/// save a cópia válida anterior vai para uma segunda chave, usada quando a
/// principal está corrompida.
class RepositorioLocal implements RepositorioProgresso {
  /// O [banco] de perguntas é necessário para validar o desafio salvo.
  RepositorioLocal(List<Pergunta> banco, {SharedPreferencesAsync? preferencias})
    : _banco = banco,
      _preferencias = preferencias ?? SharedPreferencesAsync();

  static const _principal = 'progresso';
  static const _anterior = 'progresso_anterior';

  final List<Pergunta> _banco;
  final SharedPreferencesAsync _preferencias;

  /// Fim da última operação pedida; a próxima só começa depois dele.
  Future<void> _fila = Future.value();

  @override
  Future<Progresso?> ler() => _enfileirar(() async {
    final atual = await _lerCopia(_principal);
    return (atual ?? await _lerCopia(_anterior))?.progresso;
  });

  @override
  Future<void> gravar(Progresso p) {
    final texto = jsonEncode(p.toJson());
    return _enfileirar(() async {
      final atual = await _lerCopia(_principal);
      // Uma principal corrompida não pode apagar a anterior, que está boa.
      if (atual != null) {
        await _preferencias.setString(_anterior, atual.texto);
      }
      await _preferencias.setString(_principal, texto);
    });
  }

  @override
  Future<void> apagar() => _enfileirar(() async {
    // A anterior sai primeiro: se o app fechar no meio, o jogo apagado não
    // volta numa versão mais velha.
    await _preferencias.remove(_anterior);
    await _preferencias.remove(_principal);
  });

  /// Lê e valida uma cópia. Nulo se ela não existe ou não presta.
  Future<({String texto, Progresso progresso})?> _lerCopia(String chave) async {
    try {
      final texto = await _preferencias.getString(chave);
      if (texto == null) return null;
      final dados = jsonDecode(texto);
      if (dados is! Map<String, Object?>) return null;
      return (texto: texto, progresso: Progresso.fromJson(dados, _banco));
    } on Object {
      // Inclui o TypeError de um valor com outro tipo nas preferências.
      return null;
    }
  }

  /// Executa [acao] depois das anteriores. Uma falha chega a quem chamou, mas
  /// não trava a fila.
  Future<T> _enfileirar<T>(Future<T> Function() acao) {
    final resultado = _fila.then((_) => acao());
    _fila = resultado.then<void>((_) {}, onError: (Object _) {});
    return resultado;
  }
}
