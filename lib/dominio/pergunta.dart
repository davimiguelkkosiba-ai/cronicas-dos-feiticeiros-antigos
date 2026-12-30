/// Perguntas educativas lidas de JSON.
library;

import 'dart:convert';

import 'regras.dart';

/// Pergunta de completar a frase, com uma única alternativa certa.
class Pergunta {
  /// Lê um item do banco. Dados inválidos lançam [FormatException].
  factory Pergunta.fromJson(Map<String, Object?> json) {
    if (json case {
      'id': final String id,
      'materia': final String materia,
      'dificuldade': final int dificuldade,
      'enunciado': final String enunciado,
      'alternativas': final List<Object?> alternativas,
      'correta': final int correta,
      'explicacao': final String explicacao,
    }) {
      final textos = alternativas.whereType<String>().toList();
      final validas =
          textos.length == alternativas.length &&
          textos.length == _quantidadeDeAlternativas &&
          textos.toSet().length == textos.length &&
          [
            id,
            materia,
            enunciado,
            explicacao,
            ...textos,
          ].every((texto) => texto.trim().isNotEmpty) &&
          dificuldade >= 1 &&
          dificuldade <= Regras.dificuldadeMaxima &&
          correta >= 0 &&
          correta < textos.length;
      if (!validas) {
        throw FormatException('Pergunta com valor inválido: $id');
      }
      return Pergunta._(
        id: id,
        materia: materia,
        dificuldade: dificuldade,
        enunciado: enunciado,
        alternativas: List.unmodifiable(textos),
        correta: correta,
        explicacao: explicacao,
      );
    }
    throw const FormatException('Pergunta incompleta ou com tipo errado.');
  }

  const Pergunta._({
    required this.id,
    required this.materia,
    required this.dificuldade,
    required this.enunciado,
    required this.alternativas,
    required this.correta,
    required this.explicacao,
  });

  static const _quantidadeDeAlternativas = 4;

  final String id;
  final String materia;

  /// De 1 a [Regras.dificuldadeMaxima].
  final int dificuldade;
  final String enunciado;
  final List<String> alternativas;

  /// Índice da alternativa certa.
  final int correta;
  final String explicacao;
}

/// Lê o banco de perguntas (uma lista JSON não vazia, sem ids repetidos).
List<Pergunta> lerPerguntas(String json) {
  final dados = jsonDecode(json);
  if (dados is! List<Object?> || dados.isEmpty) {
    throw const FormatException('O banco deve ser uma lista com perguntas.');
  }
  final perguntas = [
    for (final item in dados)
      if (item is Map<String, Object?>)
        Pergunta.fromJson(item)
      else
        throw const FormatException('Item do banco não é um objeto.'),
  ];
  if ({for (final p in perguntas) p.id}.length != perguntas.length) {
    throw const FormatException('O banco tem id repetido.');
  }
  return List.unmodifiable(perguntas);
}
