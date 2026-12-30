/// Números das regras do jogo. É o único lugar onde eles são definidos.
library;

/// Constantes e tabela de custo das regras.
abstract final class Regras {
  /// Tempo para responder cada pergunta.
  static const tempoPorPergunta = Duration(seconds: 60);

  /// Velocidade perdida quando o tempo acaba, e o piso dela.
  static const perdaDeVelocidade = 2, velocidadeMinima = 1;

  /// Acertos que valem um ponto e pontos ganhos ao concluir uma fase.
  static const acertosPorPonto = 2, pontosPorFase = 2;

  /// Quanto Vida e Mana sobem em cada compra.
  static const passoVidaMana = 5;

  /// Resets de atributos permitidos dentro da janela móvel.
  static const resetsPorJanela = 3, janelaDeReset = Duration(hours: 1);

  /// O desafio termina com estes acertos ou este número de perguntas.
  static const acertosParaConcluir = 4, maximoDePerguntas = 8;

  /// Maior dificuldade de pergunta (a menor é 1).
  static const dificuldadeMaxima = 3;

  /// Pontos necessários para chegar ao [nivel] de destino.
  static int custo(int nivel) => switch (nivel) {
    <= 10 => 1,
    <= 20 => 2,
    _ => 3,
  };
}
