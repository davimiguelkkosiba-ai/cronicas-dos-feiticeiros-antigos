import 'dart:convert';

import 'package:cronicas_dos_feiticeiros/dominio/pergunta.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apoio/exemplos.dart';

void main() {
  final base = perguntaDeExemploJson(9);

  test('lê todos os campos', () {
    final p = Pergunta.fromJson(base);
    expect(p.id, 'PRG-01-010');
    expect(p.materia, 'portugues');
    expect(p.dificuldade, 2);
    expect(p.enunciado, contains('___'));
    expect(p.alternativas, ['voa', 'voam', 'voamos', 'voais']);
    expect(p.correta, 1);
    expect(p.explicacao, isNotEmpty);
    expect(() => p.alternativas.add('x'), throwsUnsupportedError);
  });

  test('o banco de exemplo tem 8 por dificuldade e ids únicos', () {
    expect({for (final p in perguntasDeExemplo) p.id}, hasLength(24));
    for (var nivel = 1; nivel <= 3; nivel++) {
      expect(
        perguntasDeExemplo.where((p) => p.dificuldade == nivel),
        hasLength(8),
      );
    }
  });

  test('lerPerguntas lê a lista', () {
    final lidas = lerPerguntas(
      jsonEncode([perguntaDeExemploJson(0), perguntaDeExemploJson(1)]),
    );
    expect([for (final p in lidas) p.id], ['PRG-01-001', 'PRG-01-002']);
    expect(lidas.clear, throwsUnsupportedError);
  });

  test('valores inválidos lançam FormatException', () {
    final invalidos = <String, Object?>{
      'id': '',
      'materia': 3,
      'dificuldade': 4,
      'enunciado': '  ',
      'alternativas': ['a', 'b', 'c'],
      'correta': 4,
      'explicacao': '',
    };
    for (final MapEntry(:key, :value) in invalidos.entries) {
      expect(
        () => Pergunta.fromJson({...base, key: value}),
        throwsFormatException,
        reason: key,
      );
      expect(
        () => Pergunta.fromJson({...base}..remove(key)),
        throwsFormatException,
        reason: 'sem $key',
      );
    }
    for (final extra in <Map<String, Object?>>[
      {'dificuldade': 0},
      {'correta': -1},
      {
        'alternativas': ['a', 'a', 'b', 'c'],
      },
      {
        'alternativas': ['a', 'b', 'c', 1],
      },
    ]) {
      expect(
        () => Pergunta.fromJson({...base, ...extra}),
        throwsFormatException,
        reason: '$extra',
      );
    }
  });

  test('banco inválido lança FormatException', () {
    for (final texto in [
      'não é json',
      '{}',
      '[]',
      '[1]',
      jsonEncode([base, base]),
    ]) {
      expect(() => lerPerguntas(texto), throwsFormatException, reason: texto);
    }
  });
}
