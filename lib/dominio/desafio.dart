/// Desafio de completar frases: uma pergunta por vez, com cronômetro.
library;

import 'dart:math';

import 'pergunta.dart';
import 'regras.dart';

/// Situação da pergunta atual.
enum SituacaoPergunta { respondendo, certa, errada, tempoEsgotado }

/// Estado de um desafio. Imutável: cada ação devolve outro desafio.
class Desafio {
  /// Começa na dificuldade 1, com uma pergunta sorteada do [banco].
  factory Desafio.novo(List<Pergunta> banco, Random sorteio) =>
      Desafio._comNova(
        _sortear(banco, sorteio, const [], 1),
        usadas: const [],
        acertos: 0,
        erros: 0,
        temposEsgotados: 0,
        dificuldade: 1,
      );

  /// Lê o que [toJson] gravou. Dados inválidos, inclusive pergunta que não está
  /// no [banco], lançam [FormatException].
  factory Desafio.fromJson(Map<String, Object?> json, List<Pergunta> banco) {
    if (json case {
      'pergunta': final String id,
      'situacao': final String nomeDaSituacao,
      'restante': final int restante,
      'escolhida': final Object? escolhida,
      'acertos': final int acertos,
      'erros': final int erros,
      'temposEsgotados': final int temposEsgotados,
      'dificuldade': final int dificuldade,
      'usadas': final List<Object?> usadasLidas,
    }) {
      final pergunta = banco.where((p) => p.id == id).firstOrNull;
      final situacao = SituacaoPergunta.values.asNameMap()[nomeDaSituacao];
      final usadas = usadasLidas.whereType<String>().toList();
      if (pergunta == null ||
          situacao == null ||
          escolhida is! int? ||
          usadas.length != usadasLidas.length) {
        throw const FormatException('Desafio com pergunta ou tipo inválido.');
      }
      final aberta = situacao == SituacaoPergunta.respondendo;
      final respondida =
          situacao == SituacaoPergunta.certa ||
          situacao == SituacaoPergunta.errada;
      final tempoValido = switch (situacao) {
        SituacaoPergunta.tempoEsgotado => restante == 0,
        _ => restante > 0 && restante <= Regras.tempoPorPergunta.inMilliseconds,
      };
      final escolhaValida = respondida
          ? escolhida != null &&
                escolhida >= 0 &&
                escolhida < pergunta.alternativas.length &&
                (escolhida == pergunta.correta) ==
                    (situacao == SituacaoPergunta.certa)
          : escolhida == null;
      final contagemValida =
          acertos >= 0 &&
          erros >= 0 &&
          temposEsgotados >= 0 &&
          acertos + erros + temposEsgotados ==
              usadas.length - (aberta ? 1 : 0) &&
          acertos <= Regras.acertosParaConcluir &&
          !(aberta && acertos == Regras.acertosParaConcluir);
      final usadasValidas =
          usadas.isNotEmpty &&
          usadas.length <= Regras.maximoDePerguntas &&
          usadas.toSet().length == usadas.length &&
          usadas.last == id;
      if (!tempoValido ||
          !escolhaValida ||
          !contagemValida ||
          !usadasValidas ||
          dificuldade < 1 ||
          dificuldade > Regras.dificuldadeMaxima) {
        throw const FormatException('Desafio com valor fora do limite.');
      }
      final tirada = json['velocidadeTirada'];
      if (tirada is! int? ||
          (tirada != null &&
              (situacao != SituacaoPergunta.tempoEsgotado ||
                  tirada < 0 ||
                  tirada > Regras.perdaDeVelocidade))) {
        throw const FormatException('Perda de Velocidade inválida.');
      }
      return Desafio._(
        velocidadeTirada: tirada,
        pergunta: pergunta,
        situacao: situacao,
        restante: Duration(milliseconds: restante),
        escolhida: escolhida,
        acertos: acertos,
        erros: erros,
        temposEsgotados: temposEsgotados,
        dificuldade: dificuldade,
        usadas: usadas,
      );
    }
    throw const FormatException('Desafio incompleto ou com tipo errado.');
  }

  /// Abre a [pergunta], com o tempo cheio.
  factory Desafio._comNova(
    Pergunta pergunta, {
    required List<String> usadas,
    required int acertos,
    required int erros,
    required int temposEsgotados,
    required int dificuldade,
  }) => Desafio._(
    pergunta: pergunta,
    situacao: SituacaoPergunta.respondendo,
    restante: Regras.tempoPorPergunta,
    escolhida: null,
    acertos: acertos,
    erros: erros,
    temposEsgotados: temposEsgotados,
    dificuldade: dificuldade,
    usadas: [...usadas, pergunta.id],
  );

  Desafio._({
    required this.pergunta,
    required this.situacao,
    required this.restante,
    required this.escolhida,
    required this.acertos,
    required this.erros,
    required this.temposEsgotados,
    required this.dificuldade,
    required List<String> usadas,
    this.velocidadeTirada,
  }) : usadas = List.unmodifiable(usadas);

  final Pergunta pergunta;
  final SituacaoPergunta situacao;

  /// Tempo que falta para responder a pergunta atual.
  final Duration restante;

  /// Alternativa escolhida; nula sem resposta.
  final int? escolhida;
  final int acertos;
  final int erros;
  final int temposEsgotados;

  /// Dificuldade procurada na próxima pergunta. Já muda ao responder ou quando
  /// o tempo acaba.
  final int dificuldade;

  /// Ids das perguntas já mostradas, inclusive a atual.
  final List<String> usadas;

  /// Velocidade realmente perdida quando o tempo acabou (0 se já estava no
  /// mínimo). Nula com a pergunta não esgotada ou sem essa informação.
  final int? velocidadeTirada;

  bool get terminou =>
      situacao != SituacaoPergunta.respondendo &&
      (acertos >= Regras.acertosParaConcluir ||
          usadas.length >= Regras.maximoDePerguntas);

  /// Nenhum erro e nenhum tempo esgotado até agora.
  bool get tudoCerto => erros == 0 && temposEsgotados == 0;

  /// Desconta [delta] do tempo. Ao chegar a zero, a pergunta se encerra.
  Desafio passarTempo(Duration delta) {
    _exigirPerguntaAberta();
    if (delta.isNegative) {
      throw StateError('O tempo não anda para trás.');
    }
    if (delta < restante) return _copiar(restante: restante - delta);
    return _copiar(
      situacao: SituacaoPergunta.tempoEsgotado,
      restante: Duration.zero,
      temposEsgotados: temposEsgotados + 1,
      dificuldade: max(1, dificuldade - 1),
    );
  }

  /// Anota quanta Velocidade o tempo esgotado tirou de verdade.
  Desafio comVelocidadeTirada(int quantidade) {
    if (situacao != SituacaoPergunta.tempoEsgotado ||
        quantidade < 0 ||
        quantidade > Regras.perdaDeVelocidade) {
      throw StateError('Perda de Velocidade inválida: $quantidade.');
    }
    return _copiar(velocidadeTirada: quantidade);
  }

  /// Responde com a alternativa [indice].
  Desafio responder(int indice) {
    _exigirPerguntaAberta();
    if (indice < 0 || indice >= pergunta.alternativas.length) {
      throw StateError('Alternativa inexistente: $indice.');
    }
    final certa = indice == pergunta.correta;
    return _copiar(
      situacao: certa ? SituacaoPergunta.certa : SituacaoPergunta.errada,
      escolhida: indice,
      acertos: certa ? acertos + 1 : acertos,
      erros: certa ? erros : erros + 1,
      dificuldade: certa
          ? min(Regras.dificuldadeMaxima, dificuldade + 1)
          : max(1, dificuldade - 1),
    );
  }

  /// Abre outra pergunta, ainda não usada.
  Desafio proxima(List<Pergunta> banco, Random sorteio) {
    if (situacao == SituacaoPergunta.respondendo || terminou) {
      throw StateError('Não há próxima pergunta agora.');
    }
    return Desafio._comNova(
      _sortear(banco, sorteio, usadas, dificuldade),
      usadas: usadas,
      acertos: acertos,
      erros: erros,
      temposEsgotados: temposEsgotados,
      dificuldade: dificuldade,
    );
  }

  /// O tempo restante vai em milissegundos, arredondado para cima para uma
  /// pergunta aberta nunca ser gravada com zero.
  Map<String, Object?> toJson() => {
    'pergunta': pergunta.id,
    'situacao': situacao.name,
    'restante':
        (restante.inMicroseconds + Duration.microsecondsPerMillisecond - 1) ~/
        Duration.microsecondsPerMillisecond,
    'escolhida': escolhida,
    'acertos': acertos,
    'erros': erros,
    'temposEsgotados': temposEsgotados,
    'dificuldade': dificuldade,
    'usadas': usadas,
    'velocidadeTirada': ?velocidadeTirada,
  };

  void _exigirPerguntaAberta() {
    if (situacao != SituacaoPergunta.respondendo) {
      throw StateError('A pergunta já foi encerrada.');
    }
  }

  /// Sorteia entre as não usadas da dificuldade mais próxima de [nivel].
  static Pergunta _sortear(
    List<Pergunta> banco,
    Random sorteio,
    List<String> usadas,
    int nivel,
  ) {
    final livres = banco.where((p) => !usadas.contains(p.id)).toList();
    if (livres.isEmpty) {
      throw StateError('Acabaram as perguntas do banco.');
    }
    int distancia(Pergunta p) => (p.dificuldade - nivel).abs();
    final menor = livres.map(distancia).reduce(min);
    final candidatas = livres.where((p) => distancia(p) == menor).toList();
    return candidatas[sorteio.nextInt(candidatas.length)];
  }

  Desafio _copiar({
    SituacaoPergunta? situacao,
    Duration? restante,
    int? escolhida,
    int? acertos,
    int? erros,
    int? temposEsgotados,
    int? dificuldade,
    int? velocidadeTirada,
  }) => Desafio._(
    pergunta: pergunta,
    situacao: situacao ?? this.situacao,
    restante: restante ?? this.restante,
    escolhida: escolhida ?? this.escolhida,
    acertos: acertos ?? this.acertos,
    erros: erros ?? this.erros,
    temposEsgotados: temposEsgotados ?? this.temposEsgotados,
    dificuldade: dificuldade ?? this.dificuldade,
    usadas: usadas,
    velocidadeTirada: velocidadeTirada ?? this.velocidadeTirada,
  );
}
