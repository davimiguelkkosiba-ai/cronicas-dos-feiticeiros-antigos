/// Falas e dicas de uma fase, lidas de JSON.
library;

import 'personagem.dart';

/// Quem diz uma fala. [jogador] é o personagem escolhido.
enum Falante { narrador, jogador, elara, lira, kael, thalion }

/// Uma fala de diálogo.
class Fala {
  const Fala({required this.quem, required this.texto});

  final Falante quem;

  /// Texto original, que pode conter `{jogador}`.
  final String texto;

  /// Nome de quem fala, para mostrar na tela. Vazio para o narrador.
  String nomePara(Personagem jogador) => switch (quem) {
    Falante.narrador => '',
    Falante.jogador => jogador.nome,
    Falante.elara => Personagem.elara.nome,
    Falante.lira => Personagem.lira.nome,
    Falante.kael => Personagem.kael.nome,
    Falante.thalion => 'Mestre Thalion',
  };

  /// [texto] com `{jogador}` trocado pelo nome do personagem escolhido.
  String textoPara(Personagem jogador) =>
      texto.replaceAll('{jogador}', jogador.nome);
}

/// Roteiro de uma fase.
class Roteiro {
  /// Lê o roteiro. Dados inválidos ou versão desconhecida lançam
  /// [FormatException].
  factory Roteiro.fromJson(Map<String, Object?> json) {
    if (json case {
      'versao': _versao,
      'chegada': final Object chegada,
      'colegas': final Map<String, Object?> colegas,
      'thalionEspera': final Object thalionEspera,
      'thalionDesafio': final Object thalionDesafio,
      'cenaFinal': final Object cenaFinal,
      'dicas': final Map<String, Object?> dicas,
    }) {
      return Roteiro._(
        chegada: _falas(chegada),
        thalionEspera: _falas(thalionEspera),
        thalionDesafio: _falas(thalionDesafio),
        cenaFinal: _falas(cenaFinal),
        colegas: Map.unmodifiable({
          for (final p in Personagem.values) p: _falas(colegas[p.name]),
        }),
        dicas: Map.unmodifiable({
          for (final chave in _chavesDasDicas) chave: _texto(dicas[chave]),
        }),
      );
    }
    throw const FormatException(
      'Roteiro incompleto ou de versão desconhecida.',
    );
  }

  const Roteiro._({
    required this.chegada,
    required this.thalionEspera,
    required this.thalionDesafio,
    required this.cenaFinal,
    required this.colegas,
    required this.dicas,
  });

  static const _versao = 1;
  static const _chavesDasDicas = [
    'andar',
    'conversar',
    'thalion',
    'desafio',
    'atributos',
  ];

  final List<Fala> chegada;
  final List<Fala> thalionEspera;
  final List<Fala> thalionDesafio;
  final List<Fala> cenaFinal;

  /// Conversa com cada personagem quando ele é um colega.
  final Map<Personagem, List<Fala>> colegas;

  /// Textos de ajuda: andar, conversar, thalion, desafio e atributos.
  final Map<String, String> dicas;

  static List<Fala> _falas(Object? lista) {
    if (lista is! List<Object?> || lista.isEmpty) {
      throw const FormatException('Conversa ausente ou vazia no roteiro.');
    }
    return List.unmodifiable(lista.map(_fala));
  }

  static Fala _fala(Object? item) {
    if (item case {'quem': final String quem, 'texto': final Object texto}) {
      final falante = Falante.values.asNameMap()[quem];
      if (falante != null) return Fala(quem: falante, texto: _texto(texto));
    }
    throw const FormatException('Fala inválida no roteiro.');
  }

  static String _texto(Object? valor) {
    if (valor is String && valor.trim().isNotEmpty) return valor;
    throw const FormatException('Texto ausente ou vazio no roteiro.');
  }
}
