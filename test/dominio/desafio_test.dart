import 'dart:convert';

import 'package:cronicas_dos_feiticeiros/dominio/desafio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apoio/exemplos.dart';
import '../apoio/sorteio.dart';

void main() {
  final banco = perguntasDeExemplo;
  const minuto = Duration(seconds: 60);
  const quaseUmMinuto = Duration(seconds: 59, microseconds: 999999);

  Desafio novo() => Desafio.novo(banco, SorteioFixo(1));
  Desafio proxima(Desafio d) => d.proxima(banco, SorteioFixo(2));
  Desafio acertar(Desafio d) => d.responder(d.pergunta.correta);
  Desafio errar(Desafio d) => d.responder((d.pergunta.correta + 1) % 4);

  Map<String, Object?> json(Desafio d) =>
      jsonDecode(jsonEncode(d.toJson())) as Map<String, Object?>;
  Desafio lerDeVolta(Desafio d) => Desafio.fromJson(json(d), banco);

  test('começa na dificuldade 1, com o tempo cheio', () {
    final d = novo();
    expect(d.situacao, SituacaoPergunta.respondendo);
    expect(d.restante, minuto);
    expect(d.dificuldade, 1);
    expect(d.pergunta.dificuldade, 1);
    expect(d.usadas, [d.pergunta.id]);
    expect(d.escolhida, isNull);
    expect((d.acertos, d.erros, d.temposEsgotados), (0, 0, 0));
    expect(d.terminou, isFalse);
    expect(d.tudoCerto, isTrue);
  });

  group('tempo', () {
    test('esgota aos 60 s exatos, não antes', () {
      final quase = novo().passarTempo(quaseUmMinuto);
      expect(quase.situacao, SituacaoPergunta.respondendo);
      expect(quase.restante, const Duration(microseconds: 1));
      final fim = quase.passarTempo(const Duration(microseconds: 1));
      expect(fim.situacao, SituacaoPergunta.tempoEsgotado);
      expect(fim.restante, Duration.zero);
      expect(fim.temposEsgotados, 1);
      expect(fim.tudoCerto, isFalse);
    });

    test('passar do limite para em zero', () {
      final fim = novo().passarTempo(const Duration(hours: 1));
      expect(fim.restante, Duration.zero);
      expect(fim.temposEsgotados, 1);
    });

    test('pergunta encerrada não recebe tempo nem resposta', () {
      for (final d in [
        novo().passarTempo(minuto),
        acertar(novo()),
        errar(novo()),
      ]) {
        expect(() => d.passarTempo(Duration.zero), throwsStateError);
        expect(() => d.responder(0), throwsStateError);
      }
    });

    test('tempo negativo e alternativa inexistente falham', () {
      expect(
        () => novo().passarTempo(const Duration(seconds: -1)),
        throwsStateError,
      );
      expect(() => novo().responder(-1), throwsStateError);
      expect(() => novo().responder(4), throwsStateError);
    });
  });

  group('dificuldade', () {
    test('sobe ao acertar e para em 3', () {
      var d = novo();
      for (final esperada in [2, 3, 3]) {
        d = acertar(d);
        expect(d.dificuldade, esperada);
        d = proxima(d);
        expect(d.pergunta.dificuldade, esperada);
      }
    });

    test('desce ao errar ou esgotar o tempo e para em 1', () {
      expect(errar(novo()).dificuldade, 1);
      expect(novo().passarTempo(minuto).dificuldade, 1);
      final dois = proxima(acertar(novo()));
      expect(errar(dois).dificuldade, 1);
      expect(dois.passarTempo(minuto).dificuldade, 1);
    });

    test('sem pergunta do nível usa o mais próximo', () {
      final soDificeis = banco.where((p) => p.dificuldade == 3).toList();
      final d = Desafio.novo(soDificeis, SorteioFixo(1));
      expect(d.pergunta.dificuldade, 3);
    });

    test('banco sem perguntas livres falha', () {
      final uma = [banco.first];
      final d = Desafio.novo(uma, SorteioFixo(1));
      expect(() => errar(d).proxima(uma, SorteioFixo(1)), throwsStateError);
    });
  });

  group('fim', () {
    test('termina com 4 acertos', () {
      var d = novo();
      for (var i = 1; i <= 3; i++) {
        d = acertar(d);
        expect(d.terminou, isFalse);
        d = proxima(d);
      }
      d = acertar(d);
      expect(d.acertos, 4);
      expect(d.terminou, isTrue);
      expect(d.tudoCerto, isTrue);
      expect(() => proxima(d), throwsStateError);
    });

    test('termina com 8 perguntas, sem repetir nenhuma', () {
      var d = novo();
      for (var i = 1; i < 8; i++) {
        d = i.isEven ? errar(d) : d.passarTempo(minuto);
        expect(d.terminou, isFalse);
        d = proxima(d);
        expect(d.terminou, isFalse);
      }
      d = errar(d);
      expect(d.usadas, hasLength(8));
      expect(d.usadas.toSet(), hasLength(8));
      expect((d.erros, d.temposEsgotados), (4, 4));
      expect(d.terminou, isTrue);
      expect(() => proxima(d), throwsStateError);
    });

    test('próxima só depois de encerrar a atual', () {
      expect(() => proxima(novo()), throwsStateError);
    });
  });

  test('não altera o desafio original', () {
    final d = novo();
    d.passarTempo(const Duration(seconds: 10));
    acertar(d);
    expect(d.restante, minuto);
    expect(d.situacao, SituacaoPergunta.respondendo);
    expect(() => d.usadas.add('x'), throwsUnsupportedError);
  });

  group('JSON', () {
    test('ida e volta em cada situação', () {
      final meio = proxima(acertar(novo()))
          .passarTempo(const Duration(milliseconds: 12345));
      for (final d in [
        meio,
        acertar(meio),
        errar(meio),
        meio.passarTempo(minuto),
      ]) {
        expect(lerDeVolta(d).toJson(), d.toJson());
      }
      expect(lerDeVolta(meio).restante, const Duration(milliseconds: 47655));
      expect(lerDeVolta(meio).pergunta.id, meio.pergunta.id);
    });

    test('menos de 1 ms restante não é gravado como zero', () {
      final d = novo().passarTempo(quaseUmMinuto);
      expect(lerDeVolta(d).restante, const Duration(milliseconds: 1));
    });

    test('situação que contradiz o gabarito é inválida', () {
      final certa = acertar(novo());
      final errada = errar(novo());
      final trocas = [
        {...json(certa), 'escolhida': errada.escolhida},
        {...json(errada), 'escolhida': errada.pergunta.correta},
      ];
      for (final troca in trocas) {
        expect(
          () => Desafio.fromJson(troca, banco),
          throwsFormatException,
          reason: '${troca['situacao']}',
        );
      }
    });

    test('inválido lança FormatException', () {
      final base = json(proxima(acertar(novo())));
      final invalidos = <String, Object?>{
        'pergunta': 'PRG-99-999',
        'situacao': 'pensando',
        'restante': 60001,
        'escolhida': 1, // pergunta ainda aberta
        'acertos': 2, // não fecha com as usadas
        'erros': -1,
        'temposEsgotados': '0',
        'dificuldade': 4,
        'usadas': [1, 2],
      };
      for (final MapEntry(:key, :value) in invalidos.entries) {
        expect(
          () => Desafio.fromJson({...base, key: value}, banco),
          throwsFormatException,
          reason: key,
        );
        expect(
          () => Desafio.fromJson({...base}..remove(key), banco),
          throwsFormatException,
          reason: 'sem $key',
        );
      }
      final atual = base['pergunta']! as String;
      final outros = <Map<String, Object?>>[
        {'restante': 0},
        {'situacao': 'tempoEsgotado'},
        {'situacao': 'certa', 'escolhida': null},
        {
          'usadas': [atual, atual],
        },
      ];
      for (final troca in outros) {
        expect(
          () => Desafio.fromJson({...base, ...troca}, banco),
          throwsFormatException,
          reason: '$troca',
        );
      }
    });
  });

  group('Velocidade tirada', () {
    Desafio esgotado() => novo().passarTempo(const Duration(seconds: 60));

    test('só existe com o tempo esgotado e dentro do limite', () {
      expect(novo().velocidadeTirada, isNull);
      expect(esgotado().velocidadeTirada, isNull);
      expect(esgotado().comVelocidadeTirada(1).velocidadeTirada, 1);
      expect(() => novo().comVelocidadeTirada(1), throwsStateError);
      expect(() => esgotado().comVelocidadeTirada(-1), throwsStateError);
      expect(() => esgotado().comVelocidadeTirada(3), throwsStateError);
    });

    test('vai e volta no JSON; valor inválido é recusado', () {
      final json = esgotado().comVelocidadeTirada(0).toJson();
      expect(Desafio.fromJson(json, banco).velocidadeTirada, 0);
      for (final ruim in <Object>[-1, 3, 'dois']) {
        expect(
          () => Desafio.fromJson({...json, 'velocidadeTirada': ruim}, banco),
          throwsFormatException,
        );
      }
      expect(
        () => Desafio.fromJson({
          ...novo().toJson(),
          'velocidadeTirada': 2,
        }, banco),
        throwsFormatException,
      );
    });
  });
}
