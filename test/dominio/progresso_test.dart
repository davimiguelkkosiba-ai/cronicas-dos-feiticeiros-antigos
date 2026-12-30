import 'dart:convert';

import 'package:cronicas_dos_feiticeiros/dominio/desafio.dart';
import 'package:cronicas_dos_feiticeiros/dominio/ficha.dart';
import 'package:cronicas_dos_feiticeiros/dominio/pergunta.dart';
import 'package:cronicas_dos_feiticeiros/dominio/personagem.dart';
import 'package:cronicas_dos_feiticeiros/dominio/progresso.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apoio/exemplos.dart';
import '../apoio/sorteio.dart';

void main() {
  final banco = perguntasDeExemplo;
  const minuto = Duration(seconds: 60);

  Progresso noThalion() =>
      Progresso.novo(Personagem.elara)
          .terminarChegada()
          .conhecer(Personagem.lira)
          .conhecer(Personagem.kael);
  Progresso noDesafio() => noThalion().iniciarDesafio(banco, SorteioFixo(1));
  Progresso acertar(Progresso p) => p.responder(p.desafio!.pergunta.correta);
  Progresso errar(Progresso p) =>
      p.responder((p.desafio!.pergunta.correta + 1) % 4);
  Progresso continuar(Progresso p) => p.continuarDesafio(banco, SorteioFixo(2));

  Progresso nosAtributos() {
    var p = noDesafio();
    for (var i = 0; i < 4; i++) {
      p = continuar(acertar(p));
    }
    return p;
  }

  Progresso concluido() =>
      nosAtributos().confirmarAtributos().terminarCenaFinal();

  Map<String, Object?> json(Progresso p) =>
      jsonDecode(jsonEncode(p.toJson())) as Map<String, Object?>;
  Progresso lerDeVolta(Progresso p) => Progresso.fromJson(json(p), banco);

  group('etapas', () {
    test('seguem da chegada até concluir a fase 1', () {
      var p = Progresso.novo(Personagem.kael);
      expect(p.etapa, EtapaFase1.chegada);
      expect(p.ficha.personagem, Personagem.kael);
      p = p.terminarChegada();
      expect(p.etapa, EtapaFase1.colegas);
      p = p.conhecer(Personagem.elara).conhecer(Personagem.elara);
      expect(p.etapa, EtapaFase1.colegas);
      expect(p.conhecidos, {Personagem.elara});
      p = p.conhecer(Personagem.lira);
      expect(p.etapa, EtapaFase1.thalion);
      expect(concluido().etapa, EtapaFase1.concluida);
      expect(concluido().fasesConcluidas, {1});
    });

    test('o próprio personagem não é colega', () {
      final p = Progresso.novo(Personagem.elara).terminarChegada();
      expect(() => p.conhecer(Personagem.elara), throwsStateError);
    });

    test('ação fora de etapa falha', () {
      final chegada = Progresso.novo(Personagem.elara);
      final acoes = <String, void Function(Progresso)>{
        'terminarChegada': (p) => p.terminarChegada(),
        'conhecer': (p) => p.conhecer(Personagem.lira),
        'iniciarDesafio': (p) => p.iniciarDesafio(banco, SorteioFixo(1)),
        'passarTempo': (p) => p.passarTempo(minuto),
        'responder': (p) => p.responder(0),
        'continuarDesafio': continuar,
        'trocarFicha': (p) => p.trocarFicha(p.ficha),
        'confirmarAtributos': (p) => p.confirmarAtributos(),
        'terminarCenaFinal': (p) => p.terminarCenaFinal(),
      };
      final validas = <Progresso, Set<String>>{
        chegada: {'terminarChegada'},
        chegada.terminarChegada(): {'conhecer'},
        noThalion(): {'iniciarDesafio'},
        noDesafio(): {'passarTempo', 'responder'},
        nosAtributos(): {'trocarFicha', 'confirmarAtributos'},
        nosAtributos().confirmarAtributos(): {'terminarCenaFinal'},
        concluido(): {'trocarFicha'},
      };
      for (final MapEntry(key: p, value: permitidas) in validas.entries) {
        for (final MapEntry(key: nome, value: acao) in acoes.entries) {
          expect(
            () => acao(p),
            permitidas.contains(nome) ? returnsNormally : throwsStateError,
            reason: '$nome em ${p.etapa.name}',
          );
        }
      }
    });
  });

  group('tempo', () {
    test('anota a Velocidade realmente perdida, até o mínimo', () {
      // Lira começa com 9: perde 2, 2, 2, 2 e depois nada abaixo de 1.
      var p = noDesafio();
      final tiradas = <int>[];
      for (var i = 0; i < 6; i++) {
        final antes = p.ficha.valor(Atributo.velocidade);
        p = p.passarTempo(minuto);
        final tirada = p.desafio!.velocidadeTirada!;
        expect(tirada, antes - p.ficha.valor(Atributo.velocidade));
        expect(lerDeVolta(p).desafio!.velocidadeTirada, tirada);
        tiradas.add(tirada);
        if (p.desafio!.terminou) break;
        p = continuar(p);
      }
      expect(tiradas.first, 2);
      expect(tiradas, everyElement(inInclusiveRange(0, 2)));
    });

    test('a perda de Velocidade só acontece aos 60 s', () {
      final quase = noDesafio().passarTempo(
        const Duration(milliseconds: 59999),
      );
      expect(quase.ficha.velocidadePerdida, 0);
      final fim = quase.passarTempo(const Duration(milliseconds: 1));
      expect(fim.ficha.velocidadePerdida, 2);
      expect(fim.ficha.valor(Atributo.velocidade), 6);
      expect(fim.ficha.pontosDisponiveis, 2);
    });

    test('a perda é aplicada uma só vez, inclusive após salvar e ler', () {
      final esgotado = noDesafio().passarTempo(minuto);
      expect(() => esgotado.passarTempo(minuto), throwsStateError);
      final lido = lerDeVolta(esgotado);
      expect(lido.ficha.velocidadePerdida, 2);
      expect(lido.desafio!.situacao, SituacaoPergunta.tempoEsgotado);
      expect(() => lido.passarTempo(minuto), throwsStateError);
      expect(continuar(lido).ficha.velocidadePerdida, 2);
      expect(continuar(lido).ficha.pontosDisponiveis, 2);
    });
  });

  group('pontos', () {
    test('um a cada 2 acertos, contando erros no meio', () {
      var p = acertar(noDesafio());
      expect((p.acertosTotais, p.ficha.pontosDisponiveis), (1, 0));
      p = errar(continuar(p));
      expect((p.acertosTotais, p.ficha.pontosDisponiveis), (1, 0));
      p = acertar(continuar(p));
      expect((p.acertosTotais, p.ficha.pontosDisponiveis), (2, 1));
    });

    test('+2 da fase uma única vez, ao terminar o desafio', () {
      var p = noDesafio();
      for (var i = 0; i < 3; i++) {
        p = continuar(acertar(p));
      }
      p = acertar(p);
      expect(p.ficha.pontosDisponiveis, 2);
      p = continuar(p);
      expect(p.etapa, EtapaFase1.atributos);
      expect(p.ficha.pontosDisponiveis, 4);
      expect(p.desafio!.terminou, isTrue);
      expect(p.desafio!.tudoCerto, isTrue);
      expect(() => continuar(p), throwsStateError);
      p = p.confirmarAtributos().terminarCenaFinal();
      expect(p.ficha.pontosDisponiveis, 4);
    });

    test('termina com 8 perguntas e também dá os pontos da fase', () {
      var p = noDesafio();
      for (var i = 0; i < 8; i++) {
        p = continuar(errar(p));
      }
      expect(p.etapa, EtapaFase1.atributos);
      expect(p.ficha.pontosDisponiveis, 2);
      expect(p.desafio!.usadas.toSet(), hasLength(8));
    });
  });

  test('trocarFicha guarda a ficha e recusa outro personagem', () {
    final p = nosAtributos();
    final nova = p.ficha.subir(Atributo.forca);
    expect(p.trocarFicha(nova).ficha.valor(Atributo.forca), 6);
    expect(p.ficha.valor(Atributo.forca), 5);
    expect(
      () => p.trocarFicha(FichaAtributos.nova(Personagem.lira)),
      throwsStateError,
    );
  });

  group('JSON', () {
    test('ida e volta em todas as etapas', () {
      final chegada = Progresso.novo(Personagem.elara);
      final meio = noDesafio().passarTempo(const Duration(seconds: 25));
      for (final p in [
        chegada,
        chegada.terminarChegada().conhecer(Personagem.kael),
        noThalion(),
        meio,
        acertar(meio),
        nosAtributos(),
        nosAtributos().confirmarAtributos(),
        concluido(),
      ]) {
        expect(lerDeVolta(p).toJson(), p.toJson(), reason: p.etapa.name);
      }
      expect(json(meio)['versao'], Progresso.versao);
      expect(lerDeVolta(meio).desafio!.restante, const Duration(seconds: 35));
      expect(lerDeVolta(meio).desafio!.pergunta.id, meio.desafio!.pergunta.id);
    });

    test('pergunta que não existe mais volta ao Thalion', () {
      final p = acertar(continuar(acertar(noDesafio())));
      final banco2 = banco.where((q) => q.id != p.desafio!.pergunta.id);
      final lido = Progresso.fromJson(json(p), banco2.toList());
      expect(lido.etapa, EtapaFase1.thalion);
      expect(lido.desafio, isNull);
      expect(lido.acertosTotais, 2);
      expect(lido.ficha.pontosDisponiveis, 1);
      expect(lerDeVolta(lido).etapa, EtapaFase1.thalion);
    });

    test('pergunta removida depois do desafio não desfaz a fase', () {
      final p = concluido();
      final banco2 = banco.where((q) => q.id != p.desafio!.pergunta.id);
      final lido = Progresso.fromJson(json(p), banco2.toList());
      expect(lido.etapa, EtapaFase1.concluida);
      expect(lido.desafio, isNull);
      expect(lido.fasesConcluidas, {1});
      expect(lerDeVolta(lido).toJson(), lido.toJson());
    });

    /// O banco depois de uma atualização trocar o gabarito da pergunta de [p].
    List<Pergunta> comOutroGabarito(Progresso p) {
      final atual = p.desafio!.pergunta;
      return [
        for (final q in banco)
          q.id != atual.id
              ? q
              : Pergunta.fromJson({
                  'id': q.id,
                  'materia': q.materia,
                  'dificuldade': q.dificuldade,
                  'enunciado': q.enunciado,
                  'alternativas': q.alternativas,
                  'correta': (q.correta + 1) % 4,
                  'explicacao': q.explicacao,
                }),
      ];
    }

    test('gabarito trocado no meio do desafio volta ao Thalion', () {
      final primeira = acertar(noDesafio());
      for (final p in [
        acertar(continuar(primeira)),
        errar(continuar(primeira)),
      ]) {
        // Errada só fica incoerente se a escolhida virar a correta.
        final lido = Progresso.fromJson(json(p), comOutroGabarito(p));
        expect(lido.etapa, EtapaFase1.thalion);
        expect(lido.desafio, isNull);
        expect(lido.acertosTotais, p.acertosTotais);
        expect(lido.ficha.toJson(), p.ficha.toJson());
        expect(lerDeVolta(lido).toJson(), lido.toJson());
      }
    });

    test('gabarito trocado depois do desafio mantém a etapa', () {
      for (final p in [
        nosAtributos(),
        nosAtributos().confirmarAtributos(),
        concluido(),
      ]) {
        final lido = Progresso.fromJson(json(p), comOutroGabarito(p));
        expect(lido.etapa, p.etapa);
        expect(lido.desafio, isNull);
        expect(lido.fasesConcluidas, p.fasesConcluidas);
        expect(lido.ficha.toJson(), p.ficha.toJson());
        expect(lerDeVolta(lido).toJson(), lido.toJson());
      }
    });

    test('versão desconhecida', () {
      expect(
        () => Progresso.fromJson({...json(noThalion()), 'versao': 2}, banco),
        throwsFormatException,
      );
    });

    test('save corrompido lança FormatException', () {
      final base = json(noDesafio());
      final invalidos = <String, Object?>{
        'versao': '1',
        'ficha': 'x',
        'etapa': 'fuga',
        'conhecidos': ['elara', 'lira'], // inclui o jogador
        'desafio': <String, Object?>{},
        'acertosTotais': -1,
        'fasesConcluidas': [1],
      };
      for (final MapEntry(:key, :value) in invalidos.entries) {
        expect(
          () => Progresso.fromJson({...base, key: value}, banco),
          throwsFormatException,
          reason: key,
        );
        expect(
          () => Progresso.fromJson({...base}..remove(key), banco),
          throwsFormatException,
          reason: 'sem $key',
        );
      }
    });

    test('estado incoerente com a etapa lança FormatException', () {
      final desafio = json(noDesafio());
      final atributos = json(nosAtributos());
      final invalidos = <Map<String, Object?>>[
        {...desafio, 'desafio': null},
        {...desafio, 'etapa': 'thalion'}, // desafio antes da hora
        {...desafio, 'etapa': 'atributos'}, // desafio não terminado
        {
          ...desafio,
          'conhecidos': ['lira'],
        },
        {
          ...desafio,
          'conhecidos': ['lira', 'kael', 'kael'],
        },
        {...atributos, 'acertosTotais': 3},
        {
          ...atributos,
          'fasesConcluidas': [1],
        },
        {...json(concluido()), 'fasesConcluidas': <int>[]},
      ];
      for (final dados in invalidos) {
        expect(
          () => Progresso.fromJson(dados, banco),
          throwsFormatException,
          reason: '$dados',
        );
      }
    });
  });
}
