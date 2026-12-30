/// Perguntas e roteiro embarcados no app.
library;

import 'dart:convert';

import 'package:flutter/services.dart';

import '../dominio/pergunta.dart';
import '../dominio/roteiro.dart';

/// Conteúdo da Fase 1.
class Conteudo {
  const Conteudo({required this.perguntas, required this.roteiro});

  final List<Pergunta> perguntas;
  final Roteiro roteiro;

  static const _perguntas = 'assets/dados/perguntas/fase_01.json';
  static const _roteiro = 'assets/dados/roteiro/fase_01.json';

  /// Lê os JSON do [pacote]. Arquivo inválido lança [FormatException].
  static Future<Conteudo> carregar(AssetBundle pacote) async {
    final perguntas = lerPerguntas(await pacote.loadString(_perguntas));
    final roteiro = jsonDecode(await pacote.loadString(_roteiro));
    if (roteiro is! Map<String, Object?>) {
      throw const FormatException('O roteiro deve ser um objeto.');
    }
    return Conteudo(perguntas: perguntas, roteiro: Roteiro.fromJson(roteiro));
  }
}
