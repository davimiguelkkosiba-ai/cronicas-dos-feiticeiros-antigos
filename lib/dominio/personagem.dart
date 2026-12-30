/// Atributos e personagens jogáveis, conforme `docs/personagens/`.
library;

import 'regras.dart';

/// Atributo de um personagem.
enum Atributo {
  forca('Força', 'Ataques físicos e combate corpo a corpo.'),
  velocidade('Velocidade', 'Mover-se, desviar e responder depressa.'),
  destreza('Destreza', 'Pontaria com feitiços, varinhas e armas.'),
  inteligencia('Inteligência', 'Poder da magia e desafios da escola.'),
  vida('Vida', 'Quanto dano dá para aguentar.', passo: Regras.passoVidaMana),
  mana('Mana', 'Energia para lançar feitiços.', passo: Regras.passoVidaMana);

  const Atributo(this.rotulo, this.descricao, {this.passo = 1});

  /// Nome mostrado na tela.
  final String rotulo;

  /// Explicação curta para a criança.
  final String descricao;

  /// Quanto o valor sobe em cada compra.
  final int passo;
}

/// Personagem que o jogador pode escolher.
enum Personagem {
  elara(
    nome: 'Elara',
    nomeCompleto: 'Elara Voss',
    descricao: 'Curiosa e gentil, faria de tudo para proteger os amigos.',
    iniciais: {
      Atributo.forca: 5,
      Atributo.velocidade: 8,
      Atributo.destreza: 7,
      Atributo.inteligencia: 10,
      Atributo.vida: 60,
      Atributo.mana: 100,
    },
  ),
  lira(
    nome: 'Lira',
    nomeCompleto: 'Lira Bramble',
    descricao: 'Alegre, um pouco atrapalhada e muito leal.',
    iniciais: {
      Atributo.forca: 4,
      Atributo.velocidade: 9,
      Atributo.destreza: 6,
      Atributo.inteligencia: 8,
      Atributo.vida: 50,
      Atributo.mana: 90,
    },
  ),
  kael(
    nome: 'Kael',
    nomeCompleto: 'Kael Morn',
    descricao: 'Solitário e irônico, mas com um coração bom.',
    iniciais: {
      Atributo.forca: 9,
      Atributo.velocidade: 7,
      Atributo.destreza: 8,
      Atributo.inteligencia: 6,
      Atributo.vida: 80,
      Atributo.mana: 70,
    },
  );

  const Personagem({
    required this.nome,
    required this.nomeCompleto,
    required this.descricao,
    required this.iniciais,
  });

  final String nome;
  final String nomeCompleto;
  final String descricao;

  /// Atributos no começo do jogo.
  final Map<Atributo, int> iniciais;

  /// Os outros personagens jogáveis, na ordem do enum.
  List<Personagem> get colegas =>
      List.unmodifiable(values.where((outro) => outro != this));
}
