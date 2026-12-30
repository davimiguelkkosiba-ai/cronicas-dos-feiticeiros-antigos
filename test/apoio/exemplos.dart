/// Dados de exemplo para os testes: 24 perguntas e um roteiro.
library;

import 'package:cronicas_dos_feiticeiros/dominio/pergunta.dart';
import 'package:cronicas_dos_feiticeiros/dominio/roteiro.dart';

/// JSON de uma pergunta. Os ids vão de `PRG-01-001` a `PRG-01-024`, com 8 por
/// dificuldade (em ordem) e a alternativa certa alternando de 0 a 3.
Map<String, Object?> perguntaDeExemploJson(int indice) => {
  'id': 'PRG-01-${'${indice + 1}'.padLeft(3, '0')}',
  'materia': 'portugues',
  'dificuldade': indice ~/ 8 + 1,
  'enunciado': 'Exemplo ${indice + 1}: a coruja ___ à noite.',
  'alternativas': ['voa', 'voam', 'voamos', 'voais'],
  'correta': indice % 4,
  'explicacao': 'Explicação do exemplo ${indice + 1}.',
};

/// Banco de exemplo já lido.
final List<Pergunta> perguntasDeExemplo = List.unmodifiable([
  for (var i = 0; i < 24; i++) Pergunta.fromJson(perguntaDeExemploJson(i)),
]);

Map<String, Object?> _fala(String quem, String texto) => {
  'quem': quem,
  'texto': texto,
};

List<Map<String, Object?>> _conversa(String quem) => [
  _fala(quem, 'Oi, {jogador}!'),
  _fala('jogador', 'Oi!'),
];

/// Roteiro de exemplo no formato de `assets/dados/roteiro/`. Cada chamada
/// devolve um mapa novo, que o teste pode alterar.
Map<String, Object?> roteiroDeExemploJson() => {
  'versao': 1,
  'chegada': [
    _fala('narrador', 'A Academia abre as portas.'),
    _fala('jogador', 'Cheguei!'),
  ],
  'colegas': <String, Object?>{
    'elara': _conversa('elara'),
    'lira': _conversa('lira'),
    'kael': _conversa('kael'),
  },
  'thalionEspera': _conversa('thalion'),
  'thalionDesafio': _conversa('thalion'),
  'cenaFinal': [
    _fala('thalion', 'Muito bem, {jogador}.'),
    _fala('narrador', 'A aula de poções vem a seguir.'),
  ],
  'dicas': <String, Object?>{
    'andar': 'Use o controle para andar.',
    'conversar': 'Chegue perto e toque em Conversar.',
    'thalion': 'Procure o Mestre Thalion.',
    'desafio': 'Complete a frase.',
    'atributos': 'Distribua os seus pontos.',
  },
};

/// Roteiro de exemplo já lido.
final Roteiro roteiroDeExemplo = Roteiro.fromJson(roteiroDeExemploJson());
