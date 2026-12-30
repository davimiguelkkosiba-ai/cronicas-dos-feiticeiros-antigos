/// Ficha de atributos: pontos, compras, perdas de Velocidade e resets.
library;

import 'dart:math';

import 'personagem.dart';
import 'regras.dart';

/// Atributos atuais de um personagem. Imutável: cada ação devolve outra ficha.
class FichaAtributos {
  /// Ficha do começo do jogo, sem pontos.
  FichaAtributos.nova(Personagem personagem)
    : this._(
        personagem: personagem,
        pontosDisponiveis: 0,
        pontosGastos: 0,
        velocidadePerdida: 0,
        passos: {for (final a in Atributo.values) a: 0},
        resets: const [],
      );

  /// Lê o que [toJson] gravou. Dados inválidos lançam [FormatException].
  factory FichaAtributos.fromJson(Map<String, Object?> json) {
    if (json case {
      'personagem': final String nome,
      'pontosDisponiveis': final int disponiveis,
      'pontosGastos': final int gastos,
      'velocidadePerdida': final int perdida,
      'passos': final Map<String, Object?> passosLidos,
      'resets': final List<Object?> resetsLidos,
    }) {
      final personagem = Personagem.values.asNameMap()[nome];
      if (personagem == null) {
        throw const FormatException('Ficha com personagem desconhecido.');
      }
      final passos = {
        for (final a in Atributo.values) a: _naoNegativo(passosLidos[a.name]),
      };
      final ficha = FichaAtributos._(
        personagem: personagem,
        pontosDisponiveis: _naoNegativo(disponiveis),
        pontosGastos: _naoNegativo(gastos),
        velocidadePerdida: _naoNegativo(perdida),
        passos: passos,
        resets: [for (final data in resetsLidos) _data(data)],
      );
      // Cada passo custa pelo menos 1 ponto.
      final totalDePassos = passos.values.fold(0, (soma, n) => soma + n);
      if (ficha.pontosGastos < totalDePassos ||
          ficha.valor(Atributo.velocidade) < Regras.velocidadeMinima) {
        throw const FormatException('Ficha com valor fora do limite.');
      }
      return ficha;
    }
    throw const FormatException('Ficha incompleta ou com tipo errado.');
  }

  FichaAtributos._({
    required this.personagem,
    required this.pontosDisponiveis,
    required this.pontosGastos,
    required this.velocidadePerdida,
    required Map<Atributo, int> passos,
    required List<DateTime> resets,
  }) : passos = Map.unmodifiable(passos),
       resets = List.unmodifiable(resets);

  final Personagem personagem;
  final int pontosDisponiveis;

  /// Pontos usados em compras desde o último reset.
  final int pontosGastos;
  final int velocidadePerdida;

  /// Passos comprados de cada atributo.
  final Map<Atributo, int> passos;

  /// Momentos (UTC) dos resets.
  final List<DateTime> resets;

  /// Valor atual do atributo.
  int valor(Atributo a) {
    final comprado = personagem.iniciais[a]! + passos[a]! * a.passo;
    return a == Atributo.velocidade ? comprado - velocidadePerdida : comprado;
  }

  /// Custo da próxima compra. Vida e Mana contam os passos comprados; os
  /// demais olham o valor de destino.
  int custoDeSubir(Atributo a) =>
      Regras.custo(a.passo == 1 ? valor(a) + 1 : passos[a]! + 1);

  bool podeSubir(Atributo a) => pontosDisponiveis >= custoDeSubir(a);

  /// Compra um passo de [a]. Sem pontos suficientes, lança [StateError].
  FichaAtributos subir(Atributo a) {
    if (!podeSubir(a)) {
      throw StateError('Pontos insuficientes para subir ${a.name}.');
    }
    final custo = custoDeSubir(a);
    return _copiar(
      pontosDisponiveis: pontosDisponiveis - custo,
      pontosGastos: pontosGastos + custo,
      passos: {...passos, a: passos[a]! + 1},
    );
  }

  FichaAtributos ganharPontos(int quantidade) {
    if (quantidade < 0) {
      throw StateError('Não se ganha uma quantidade negativa de pontos.');
    }
    return _copiar(pontosDisponiveis: pontosDisponiveis + quantidade);
  }

  /// Tira Velocidade (sem passar do mínimo) e devolve como pontos livres só o
  /// que foi realmente perdido.
  FichaAtributos perderPorTempo() {
    final perda = min(
      Regras.perdaDeVelocidade,
      valor(Atributo.velocidade) - Regras.velocidadeMinima,
    );
    return _copiar(
      pontosDisponiveis: pontosDisponiveis + perda,
      velocidadePerdida: velocidadePerdida + perda,
    );
  }

  /// Resets ainda permitidos em [agora]. Datas no futuro não contam.
  int resetsRestantes(DateTime agora) {
    final usados = resets.where(
      (data) =>
          !data.isAfter(agora) && agora.difference(data) < Regras.janelaDeReset,
    );
    return max(0, Regras.resetsPorJanela - usados.length);
  }

  /// Desfaz as compras e devolve os pontos gastos. A Velocidade perdida
  /// continua perdida.
  FichaAtributos resetar(DateTime agora) {
    if (resetsRestantes(agora) == 0) {
      throw StateError('Limite de resets atingido.');
    }
    // Perda que só cabia por causa de passos comprados: sem eles a Velocidade
    // passaria do mínimo. Esses pontos já voltaram quando o tempo acabou, então
    // saem da devolução para não voltarem duas vezes.
    final perdaMaxima =
        personagem.iniciais[Atributo.velocidade]! - Regras.velocidadeMinima;
    final excesso = max(0, velocidadePerdida - perdaMaxima);
    return _copiar(
      pontosDisponiveis: pontosDisponiveis + pontosGastos - excesso,
      pontosGastos: 0,
      velocidadePerdida: velocidadePerdida - excesso,
      passos: {for (final a in Atributo.values) a: 0},
      // Os vencidos saem da lista para o save não crescer sem fim.
      resets: [
        ...resets.where(
          (data) => agora.difference(data) < Regras.janelaDeReset,
        ),
        agora.toUtc(),
      ],
    );
  }

  Map<String, Object?> toJson() => {
    'personagem': personagem.name,
    'pontosDisponiveis': pontosDisponiveis,
    'pontosGastos': pontosGastos,
    'velocidadePerdida': velocidadePerdida,
    'passos': {for (final e in passos.entries) e.key.name: e.value},
    'resets': [for (final data in resets) data.toIso8601String()],
  };

  FichaAtributos _copiar({
    int? pontosDisponiveis,
    int? pontosGastos,
    int? velocidadePerdida,
    Map<Atributo, int>? passos,
    List<DateTime>? resets,
  }) => FichaAtributos._(
    personagem: personagem,
    pontosDisponiveis: pontosDisponiveis ?? this.pontosDisponiveis,
    pontosGastos: pontosGastos ?? this.pontosGastos,
    velocidadePerdida: velocidadePerdida ?? this.velocidadePerdida,
    passos: passos ?? this.passos,
    resets: resets ?? this.resets,
  );

  static int _naoNegativo(Object? numero) {
    if (numero is int && numero >= 0) return numero;
    throw const FormatException('Número ausente ou negativo na ficha.');
  }

  static DateTime _data(Object? texto) {
    final data = texto is String ? DateTime.tryParse(texto) : null;
    if (data != null) return data.toUtc();
    throw const FormatException('Data de reset inválida.');
  }
}
