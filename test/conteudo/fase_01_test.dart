import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// Lê pelo pacote de assets: falha também se o pubspec.yaml não declarar a pasta.
const _perguntas = 'assets/dados/perguntas/fase_01.json';
const _roteiro = 'assets/dados/roteiro/fase_01.json';

const _personagens = ['elara', 'lira', 'kael'];
const _falantes = ['narrador', 'jogador', 'thalion', ..._personagens];

Future<Object?> _ler(String caminho) async =>
    jsonDecode(await rootBundle.loadString(caminho));

void _conferirConversa(Object? conversa, List<String> quemPode, String onde) {
  final falas = (conversa! as List<Object?>).cast<Map<String, Object?>>();
  expect(falas.length, inInclusiveRange(2, 5), reason: onde);
  for (final fala in falas) {
    expect(fala.keys.toSet(), {'quem', 'texto'}, reason: onde);
    expect(quemPode, contains(fala['quem']), reason: onde);
    final texto = fala['texto']! as String;
    expect(texto.trim(), isNotEmpty, reason: onde);
    // O limite vale para o texto na tela, já com o nome mais comprido.
    final naTela = texto.replaceAll('{jogador}', 'Elara');
    expect(naTela.length, lessThanOrEqualTo(140), reason: texto);
    expect(naTela, isNot(matches(RegExp('[{}]'))), reason: texto);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('perguntas da Fase 1', () {
    late List<Map<String, Object?>> perguntas;

    setUpAll(() async {
      perguntas = (await _ler(_perguntas) as List<Object?>? ?? const [])
          .cast<Map<String, Object?>>();
    });

    test('tem 24 ids únicos, de PRG-01-001 a PRG-01-024', () {
      expect(perguntas.map((p) => p['id']).toList(), [
        for (var i = 1; i <= 24; i++) 'PRG-01-${'$i'.padLeft(3, '0')}',
      ]);
    });

    test('tem 8 por dificuldade', () {
      for (final nivel in [1, 2, 3]) {
        expect(
          perguntas.where((p) => p['dificuldade'] == nivel),
          hasLength(8),
          reason: 'nível $nivel',
        );
      }
    });

    test('cada uma tem os campos, a lacuna e a explicação curta', () {
      for (final p in perguntas) {
        final id = p['id']! as String;
        expect(p.keys.toSet(), {
          'id',
          'materia',
          'dificuldade',
          'enunciado',
          'alternativas',
          'correta',
          'explicacao',
        }, reason: id);
        expect(p['materia'], 'portugues', reason: id);
        expect('___'.allMatches(p['enunciado']! as String), hasLength(1));
        final explicacao = p['explicacao']! as String;
        expect(explicacao.trim(), isNotEmpty, reason: id);
        expect(explicacao.length, lessThanOrEqualTo(160), reason: id);
      }
    });

    test('não repete enunciado', () {
      expect(perguntas.map((p) => p['enunciado']).toSet(), hasLength(24));
    });

    // Que só uma alternativa é aceitável no português é revisão humana; aqui se
    // garante que o texto da correta não aparece duas vezes.
    test('tem 4 alternativas diferentes e gabarito válido', () {
      for (final p in perguntas) {
        final id = p['id']! as String;
        final alternativas = (p['alternativas']! as List<Object?>)
            .cast<String>()
            .map((a) => a.trim().toLowerCase())
            .toList();
        expect(alternativas, hasLength(4), reason: id);
        expect(alternativas.toSet(), hasLength(4), reason: id);
        expect(alternativas, isNot(contains('')), reason: id);
        expect(p['correta']! as int, inInclusiveRange(0, 3), reason: id);
      }
    });

    test('varia a posição da resposta certa em cada nível', () {
      for (final nivel in [1, 2, 3]) {
        final posicoes = perguntas
            .where((p) => p['dificuldade'] == nivel)
            .map((p) => p['correta'])
            .toList();
        for (var i = 0; i < 4; i++) {
          expect(
            posicoes.where((c) => c == i),
            hasLength(2),
            reason: 'nível $nivel, posição $i',
          );
        }
      }
    });
  });

  group('roteiro da Fase 1', () {
    late Map<String, Object?> roteiro;

    setUpAll(() async {
      roteiro = await _ler(_roteiro) as Map<String, Object?>? ?? const {};
    });

    test('tem as chaves do contrato', () {
      expect(roteiro.keys.toSet(), {
        'versao',
        'chegada',
        'colegas',
        'thalionEspera',
        'thalionDesafio',
        'cenaFinal',
        'dicas',
      });
      expect(roteiro['versao'], 1);
    });

    test('conversas têm 2 a 5 falas curtas de quem pode falar', () {
      for (final chave in ['chegada', 'thalionEspera', 'thalionDesafio']) {
        _conferirConversa(roteiro[chave], _falantes, chave);
      }
      _conferirConversa(roteiro['cenaFinal'], [
        'narrador',
        'thalion',
        'jogador',
      ], 'cenaFinal');
    });

    test('cada colega fala só com o jogador', () {
      final colegas = roteiro['colegas']! as Map<String, Object?>;
      expect(colegas.keys.toSet(), _personagens.toSet());
      for (final nome in _personagens) {
        _conferirConversa(colegas[nome], [nome, 'jogador'], nome);
      }
    });

    test('tem as 5 dicas preenchidas', () {
      final dicas = roteiro['dicas']! as Map<String, Object?>;
      expect(dicas.keys.toSet(), {
        'andar',
        'conversar',
        'thalion',
        'desafio',
        'atributos',
      });
      for (final dica in dicas.values) {
        expect((dica! as String).trim(), isNotEmpty);
        expect(dica, isNot(contains('{')));
      }
    });

    test('a cena final anuncia a aula de poções', () {
      expect(jsonEncode(roteiro['cenaFinal']), contains('poções'));
    });
  });
}
