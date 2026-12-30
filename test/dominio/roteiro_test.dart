import 'package:cronicas_dos_feiticeiros/dominio/personagem.dart';
import 'package:cronicas_dos_feiticeiros/dominio/roteiro.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apoio/exemplos.dart';

void main() {
  test('lê todas as conversas e dicas', () {
    final r = roteiroDeExemplo;
    expect(r.chegada, hasLength(2));
    expect(r.thalionEspera.first.quem, Falante.thalion);
    expect(r.thalionDesafio, isNotEmpty);
    expect(r.cenaFinal.last.quem, Falante.narrador);
    expect(r.colegas.keys, Personagem.values);
    expect(r.colegas[Personagem.kael]!.first.quem, Falante.kael);
    expect(r.dicas.keys, [
      'andar',
      'conversar',
      'thalion',
      'desafio',
      'atributos',
    ]);
    expect(r.chegada.clear, throwsUnsupportedError);
  });

  test('nome de quem fala', () {
    String nome(Falante quem) =>
        Fala(quem: quem, texto: 'oi').nomePara(Personagem.lira);
    expect(nome(Falante.narrador), '');
    expect(nome(Falante.jogador), 'Lira');
    expect(nome(Falante.elara), 'Elara');
    expect(nome(Falante.lira), 'Lira');
    expect(nome(Falante.kael), 'Kael');
    expect(nome(Falante.thalion), 'Mestre Thalion');
  });

  test('troca {jogador} pelo nome do escolhido', () {
    const fala = Fala(quem: Falante.thalion, texto: '{jogador}? {jogador}!');
    expect(fala.textoPara(Personagem.kael), 'Kael? Kael!');
  });

  test('inválido lança FormatException', () {
    final invalidos = <String, Object?>{
      'versao': 2,
      'chegada': <Object?>[],
      'colegas': {'elara': <Object?>[]},
      'thalionEspera': 'oi',
      'thalionDesafio': [
        {'quem': 'morgath', 'texto': 'oi'},
      ],
      'cenaFinal': [
        {'quem': 'narrador', 'texto': ' '},
      ],
      'dicas': {'andar': 'só uma'},
    };
    for (final MapEntry(:key, :value) in invalidos.entries) {
      expect(
        () => Roteiro.fromJson({...roteiroDeExemploJson(), key: value}),
        throwsFormatException,
        reason: key,
      );
      expect(
        () => Roteiro.fromJson(roteiroDeExemploJson()..remove(key)),
        throwsFormatException,
        reason: 'sem $key',
      );
    }
    expect(
      () => Roteiro.fromJson({
        ...roteiroDeExemploJson(),
        'chegada': ['só texto'],
      }),
      throwsFormatException,
    );
  });
}
