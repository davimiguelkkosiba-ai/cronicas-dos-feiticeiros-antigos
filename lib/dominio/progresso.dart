/// Progresso do jogo: etapa da Fase 1, ficha e desafio. É o que o save guarda.
library;

import 'dart:math';

import 'desafio.dart';
import 'ficha.dart';
import 'pergunta.dart';
import 'personagem.dart';
import 'regras.dart';

/// Etapas da Fase 1, na ordem em que acontecem.
enum EtapaFase1 {
  chegada,
  colegas,
  thalion,
  desafio,
  atributos,
  cenaFinal,
  concluida,
}

/// Progresso do jogador. Imutável: cada ação devolve outro progresso, e ação
/// fora da etapa certa lança [StateError].
class Progresso {
  /// Começo do jogo com o [personagem] escolhido.
  Progresso.novo(Personagem personagem)
    : this._(
        ficha: FichaAtributos.nova(personagem),
        etapa: EtapaFase1.chegada,
        conhecidos: const {},
        desafio: null,
        acertosTotais: 0,
        fasesConcluidas: const {},
      );

  /// Lê o que [toJson] gravou. Versão desconhecida ou dados inválidos lançam
  /// [FormatException].
  ///
  /// Se a pergunta guardada não existe mais no [banco], ou o gabarito dela
  /// mudou depois de respondida, o desafio é descartado; quem estava no meio
  /// dele volta à etapa [EtapaFase1.thalion].
  factory Progresso.fromJson(Map<String, Object?> json, List<Pergunta> banco) {
    if (json case {
      'versao': versao,
      'ficha': final Map<String, Object?> fichaLida,
      'etapa': final String nomeDaEtapa,
      'conhecidos': final List<Object?> conhecidosLidos,
      'desafio': final Object? desafioLido,
      'acertosTotais': final int acertosTotais,
      'fasesConcluidas': final List<Object?> fasesLidas,
    }) {
      final ficha = FichaAtributos.fromJson(fichaLida);
      var etapa = EtapaFase1.values.asNameMap()[nomeDaEtapa];
      if (etapa == null ||
          desafioLido is! Map<String, Object?>? ||
          acertosTotais < 0) {
        throw const FormatException('Progresso com etapa ou tipo inválido.');
      }

      final colegas = ficha.personagem.colegas.asNameMap();
      final conhecidos = <Personagem>{
        for (final nome in conhecidosLidos)
          colegas[nome] ??
              (throw const FormatException('Colega desconhecido no save.')),
      };
      final quantidadeValida = switch (etapa) {
        EtapaFase1.chegada => conhecidos.isEmpty,
        EtapaFase1.colegas => conhecidos.length < colegas.length,
        _ => conhecidos.length == colegas.length,
      };
      final fases = etapa == EtapaFase1.concluida
          ? const [_fase]
          : const <int>[];
      if (!quantidadeValida ||
          conhecidos.length != conhecidosLidos.length ||
          fasesLidas.length != fases.length ||
          !fasesLidas.every(fases.contains)) {
        throw const FormatException('Progresso incoerente com a etapa.');
      }

      final antesDoDesafio = etapa.index < EtapaFase1.desafio.index;
      if ((antesDoDesafio && desafioLido != null) ||
          (etapa == EtapaFase1.desafio && desafioLido == null)) {
        throw const FormatException('Desafio incoerente com a etapa.');
      }
      Desafio? desafio;
      if (desafioLido != null) {
        if (_perguntaMudou(desafioLido, banco)) {
          if (etapa == EtapaFase1.desafio) etapa = EtapaFase1.thalion;
        } else {
          desafio = Desafio.fromJson(desafioLido, banco);
          if (acertosTotais < desafio.acertos ||
              (etapa != EtapaFase1.desafio && !desafio.terminou)) {
            throw const FormatException('Desafio incoerente com o progresso.');
          }
        }
      }

      return Progresso._(
        ficha: ficha,
        etapa: etapa,
        conhecidos: conhecidos,
        desafio: desafio,
        acertosTotais: acertosTotais,
        fasesConcluidas: {...fases},
      );
    }
    throw const FormatException(
      'Progresso incompleto ou de versão desconhecida.',
    );
  }

  /// Se uma atualização do conteúdo removeu a pergunta guardada ou trocou o
  /// gabarito de uma já respondida. Não é save corrompido.
  static bool _perguntaMudou(
    Map<String, Object?> desafio,
    List<Pergunta> banco,
  ) {
    final id = desafio['pergunta'];
    if (id is! String) return false;
    final pergunta = banco.where((p) => p.id == id).firstOrNull;
    if (pergunta == null) return true;
    final certa = switch (desafio['situacao']) {
      'certa' => true,
      'errada' => false,
      _ => null,
    };
    final escolhida = desafio['escolhida'];
    return certa != null &&
        escolhida is int &&
        escolhida >= 0 &&
        escolhida < pergunta.alternativas.length &&
        (escolhida == pergunta.correta) != certa;
  }

  Progresso._({
    required this.ficha,
    required this.etapa,
    required Set<Personagem> conhecidos,
    required this.desafio,
    required this.acertosTotais,
    required Set<int> fasesConcluidas,
  }) : conhecidos = Set.unmodifiable(conhecidos),
       fasesConcluidas = Set.unmodifiable(fasesConcluidas);

  /// Versão do formato do save.
  static const versao = 1;

  static const _fase = 1;

  final FichaAtributos ficha;
  final EtapaFase1 etapa;

  /// Colegas com quem o jogador já conversou.
  final Set<Personagem> conhecidos;

  /// Desafio em andamento ou já terminado.
  final Desafio? desafio;
  final int acertosTotais;
  final Set<int> fasesConcluidas;

  Progresso terminarChegada() {
    _exigir(EtapaFase1.chegada);
    return _copiar(etapa: EtapaFase1.colegas);
  }

  /// Conversar de novo com o mesmo colega não muda nada.
  Progresso conhecer(Personagem colega) {
    _exigir(EtapaFase1.colegas);
    if (colega == ficha.personagem) {
      throw StateError('O próprio personagem não é um colega.');
    }
    final todos = {...conhecidos, colega};
    return _copiar(
      conhecidos: todos,
      etapa: todos.length == ficha.personagem.colegas.length
          ? EtapaFase1.thalion
          : etapa,
    );
  }

  Progresso iniciarDesafio(List<Pergunta> banco, Random sorteio) {
    _exigir(EtapaFase1.thalion);
    return _copiar(
      etapa: EtapaFase1.desafio,
      desafio: Desafio.novo(banco, sorteio),
    );
  }

  /// Conta o tempo da pergunta. Quando ele acaba, tira a Velocidade; depois
  /// disso a pergunta está encerrada, então a perda não se repete.
  Progresso passarTempo(Duration delta) {
    final novo = _desafioAtual().passarTempo(delta);
    if (novo.situacao != SituacaoPergunta.tempoEsgotado) {
      return _copiar(desafio: novo);
    }
    final depois = ficha.perderPorTempo();
    return _copiar(
      desafio: novo.comVelocidadeTirada(
        depois.velocidadePerdida - ficha.velocidadePerdida,
      ),
      ficha: depois,
    );
  }

  /// Responde a pergunta e dá um ponto a cada
  /// [Regras.acertosPorPonto] acertos.
  Progresso responder(int indice) {
    final novo = _desafioAtual().responder(indice);
    if (novo.situacao != SituacaoPergunta.certa) {
      return _copiar(desafio: novo);
    }
    final total = acertosTotais + 1;
    return _copiar(
      desafio: novo,
      acertosTotais: total,
      ficha: total % Regras.acertosPorPonto == 0
          ? ficha.ganharPontos(1)
          : ficha,
    );
  }

  /// Abre a próxima pergunta ou, se o desafio terminou, dá os pontos da fase e
  /// vai para os atributos.
  Progresso continuarDesafio(List<Pergunta> banco, Random sorteio) {
    final atual = _desafioAtual();
    if (atual.terminou) {
      return _copiar(
        etapa: EtapaFase1.atributos,
        ficha: ficha.ganharPontos(Regras.pontosPorFase),
      );
    }
    return _copiar(desafio: atual.proxima(banco, sorteio));
  }

  /// Guarda a ficha alterada na tela de atributos.
  Progresso trocarFicha(FichaAtributos ficha) {
    if (etapa != EtapaFase1.atributos && etapa != EtapaFase1.concluida) {
      throw StateError('Não se mexe nos atributos na etapa ${etapa.name}.');
    }
    if (ficha.personagem != this.ficha.personagem) {
      throw StateError('A ficha é de outro personagem.');
    }
    return _copiar(ficha: ficha);
  }

  Progresso confirmarAtributos() {
    _exigir(EtapaFase1.atributos);
    return _copiar(etapa: EtapaFase1.cenaFinal);
  }

  Progresso terminarCenaFinal() {
    _exigir(EtapaFase1.cenaFinal);
    return _copiar(
      etapa: EtapaFase1.concluida,
      fasesConcluidas: {...fasesConcluidas, _fase},
    );
  }

  Map<String, Object?> toJson() => {
    'versao': versao,
    'ficha': ficha.toJson(),
    'etapa': etapa.name,
    'conhecidos': [for (final colega in conhecidos) colega.name],
    'desafio': desafio?.toJson(),
    'acertosTotais': acertosTotais,
    'fasesConcluidas': fasesConcluidas.toList(),
  };

  void _exigir(EtapaFase1 esperada) {
    if (etapa != esperada) {
      throw StateError(
        'Ação da etapa ${esperada.name} durante a etapa ${etapa.name}.',
      );
    }
  }

  Desafio _desafioAtual() {
    _exigir(EtapaFase1.desafio);
    return desafio!;
  }

  Progresso _copiar({
    FichaAtributos? ficha,
    EtapaFase1? etapa,
    Set<Personagem>? conhecidos,
    Desafio? desafio,
    int? acertosTotais,
    Set<int>? fasesConcluidas,
  }) => Progresso._(
    ficha: ficha ?? this.ficha,
    etapa: etapa ?? this.etapa,
    conhecidos: conhecidos ?? this.conhecidos,
    desafio: desafio ?? this.desafio,
    acertosTotais: acertosTotais ?? this.acertosTotais,
    fasesConcluidas: fasesConcluidas ?? this.fasesConcluidas,
  );
}
