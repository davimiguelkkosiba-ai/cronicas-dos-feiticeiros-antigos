import 'dart:math';

import 'package:cronicas_dos_feiticeiros/dominio/mundo_academia.dart';
import 'package:cronicas_dos_feiticeiros/dominio/personagem.dart';
import 'package:flutter_test/flutter_test.dart';

EstadoFigura _eu(MundoAcademia mundo) => mundo.figuras[mundo.figuraDoJogador]!;

double _ate(EstadoFigura estado, double x, double z) =>
    sqrt(pow(estado.x - x, 2) + pow(estado.z - z, 2));

void _empurrar(MundoAcademia mundo, double dx, double dz, int quadros) {
  mundo.definirEntrada(dx, dz);
  for (var i = 0; i < quadros; i++) {
    mundo.avancar(0.1);
  }
}

/// Anda em linha reta até o ponto, que precisa ter o caminho livre.
void _irAte(MundoAcademia mundo, double x, double z) {
  for (var i = 0; i < 500; i++) {
    final eu = _eu(mundo);
    final falta = _ate(eu, x, z);
    if (falta < 1e-9) return;
    final forca = min(1.0, falta / 0.3);
    _empurrar(mundo, (x - eu.x) / falta * forca, (z - eu.z) / falta * forca, 1);
  }
  fail('Não chegou em ($x; $z).');
}

void _esperarPonto(
  ({double x, double y, double z}) ponto,
  double x,
  double y,
  double z,
) {
  expect(ponto.x, closeTo(x, 1e-9), reason: 'x');
  expect(ponto.y, closeTo(y, 1e-9), reason: 'y');
  expect(ponto.z, closeTo(z, 1e-9), reason: 'z');
}

void main() {
  late MundoAcademia mundo;
  setUp(() => mundo = MundoAcademia(Personagem.elara));

  group('começo', () {
    test('cada escolha põe jogador, colegas e Thalion no lugar', () {
      for (final jogador in Personagem.values) {
        final novo = MundoAcademia(jogador);
        expect(novo.figuraDoJogador.name, jogador.name);
        expect(novo.figuras.keys, unorderedEquals(Figura.values));

        expect(_ate(_eu(novo), 0, 9), 0);
        expect(_eu(novo).direcao, closeTo(pi, 1e-9));

        final [primeiro, segundo] = [
          for (final c in jogador.colegas)
            novo.figuras[Figura.values.byName(c.name)]!,
        ];
        expect(_ate(primeiro, -4, 2), 0);
        expect(_ate(segundo, 4, -1), 0);
        expect(primeiro.direcao, 0);
        expect(segundo.direcao, 0);

        final thalion = novo.figuras[Figura.thalion]!;
        expect(_ate(thalion, 0, -8), 0);
        expect(thalion.direcao, 0);

        expect(novo.figuras.values.any((e) => e.andando), isFalse);
        expect(novo.distanciaAndada, 0);
        expect(novo.proxima, isNull);
      }
    });

    test('figuras não podem ser trocadas por fora', () {
      expect(
        () => mundo.figuras.remove(Figura.thalion),
        throwsUnsupportedError,
      );
    });
  });

  group('movimento', () {
    test('anda 3 m por segundo e vira para onde vai', () {
      _empurrar(mundo, 1, 0, 10);
      expect(_eu(mundo).x, closeTo(3, 1e-9));
      expect(_eu(mundo).z, closeTo(9, 1e-9));
      expect(_eu(mundo).direcao, closeTo(pi / 2, 1e-9));
      expect(_eu(mundo).andando, isTrue);
      expect(mundo.distanciaAndada, closeTo(3, 1e-9));
    });

    test('diagonal não é mais rápida', () {
      _empurrar(mundo, 1, -1, 10);
      expect(mundo.distanciaAndada, closeTo(3, 1e-9));
      expect(_ate(_eu(mundo), 0, 9), closeTo(3, 1e-9));
    });

    test('entrada parcial anda mais devagar', () {
      _empurrar(mundo, 0.5, 0, 10);
      expect(_eu(mundo).x, closeTo(1.5, 1e-9));
    });

    test('dt é limitado a 0,1 s e valores sem sentido não movem', () {
      mundo
        ..definirEntrada(1, 0)
        ..avancar(5);
      expect(_eu(mundo).x, closeTo(0.3, 1e-9));

      mundo
        ..avancar(-1)
        ..avancar(double.nan);
      expect(_eu(mundo).x, closeTo(0.3, 1e-9));

      mundo
        ..definirEntrada(double.nan, 0)
        ..avancar(0.1);
      expect(_eu(mundo).x, closeTo(0.3, 1e-9));
    });

    test('ao soltar, para de andar e mantém a direção', () {
      _empurrar(mundo, 1, 0, 2);
      _empurrar(mundo, 0, 0, 1);
      expect(_eu(mundo).andando, isFalse);
      expect(_eu(mundo).direcao, closeTo(pi / 2, 1e-9));
      expect(_eu(mundo).x, closeTo(0.6, 1e-9));
    });
  });

  group('colisão', () {
    test('não sai da área', () {
      _empurrar(mundo, 0, 1, 40);
      expect(_eu(mundo).z, 11);
      _empurrar(mundo, 1, 0, 40);
      expect(_eu(mundo).x, 5);
      _empurrar(mundo, -1, 0, 80);
      expect(_eu(mundo).x, -5);

      // Corredor junto à parede, do fundo do salão.
      _empurrar(mundo, 0, -1, 100);
      expect(_eu(mundo).z, -10.5);
    });

    test('encostado na borda, não anda nem conta distância', () {
      _empurrar(mundo, 0, 1, 40);
      final andada = mundo.distanciaAndada;
      _empurrar(mundo, 0, 1, 5);
      expect(mundo.distanciaAndada, andada);
      expect(_eu(mundo).andando, isFalse);
    });

    test('desliza na borda', () {
      _empurrar(mundo, 0, 1, 40);
      _empurrar(mundo, 1, 1, 10);
      expect(_eu(mundo).z, 11);
      expect(_eu(mundo).x, greaterThan(2));
    });

    test('jogador e câmera nunca chegam às colunas', () {
      // Colunas em x = -6 e 6, com raio 0,5.
      for (final lado in [-1.0, 1.0]) {
        final novo = MundoAcademia(Personagem.elara);
        _irAte(novo, 5 * lado, 9);
        for (final sentido in [-1.0, 1.0]) {
          for (var i = 0; i < 80; i++) {
            _empurrar(novo, lado, sentido, 1);
            expect(_eu(novo).x.abs(), lessThanOrEqualTo(5));
            expect(novo.olho.x.abs(), lessThanOrEqualTo(5));
          }
        }
      }
    });

    test('dá para conversar com todos sem sair da área', () {
      for (final jogador in Personagem.values) {
        for (final figura in Figura.values) {
          final novo = MundoAcademia(jogador);
          if (figura == novo.figuraDoJogador) continue;
          final outro = novo.figuras[figura]!;
          _irAte(novo, outro.x, outro.z + 1.5);
          expect(novo.proxima, figura);
        }
      }
    });

    test('não atravessa colega nem Thalion', () {
      final casos = [
        (saida: (-4.0, 5.0), obstaculo: (-4.0, 2.0)),
        (saida: (4.0, 5.0), obstaculo: (4.0, -1.0)),
        (saida: (0.0, -5.0), obstaculo: (0.0, -8.0)),
      ];
      for (final jogador in Personagem.values) {
        for (final (:saida, :obstaculo) in casos) {
          final novo = MundoAcademia(jogador);
          final (x, z) = saida;
          final (ox, oz) = obstaculo;
          _irAte(novo, x, z);
          _empurrar(novo, 0, -1, 30);
          expect(_eu(novo).x, closeTo(ox, 1e-9));
          expect(_eu(novo).z, closeTo(oz + 0.9, 1e-9));
          expect(_eu(novo).direcao, closeTo(pi, 1e-9));
          expect(_eu(novo).andando, isFalse);
        }
      }
    });

    test('desliza ao redor de um obstáculo', () {
      // Um pouco fora do centro de Thalion: contorna em vez de parar.
      _irAte(mundo, 0.3, -5);
      mundo.definirEntrada(0, -1);
      for (var i = 0; i < 30; i++) {
        mundo.avancar(0.1);
        expect(_ate(_eu(mundo), 0, -8), greaterThanOrEqualTo(0.9 - 1e-9));
      }
      expect(_eu(mundo).x, closeTo(0.9, 0.01));
      expect(_eu(mundo).z, lessThan(-8));
    });
  });

  group('conversa', () {
    test('proxima aparece a 2 m', () {
      _irAte(mundo, 0, -5.99);
      expect(mundo.proxima, isNull);
      _irAte(mundo, 0, -6);
      expect(mundo.proxima, Figura.thalion);
    });

    test('proxima é quem está perto', () {
      _irAte(mundo, -4, 3.5);
      expect(mundo.proxima, Figura.lira);
      _irAte(mundo, 4, 0.5);
      expect(mundo.proxima, Figura.kael);
    });
  });

  group('câmera', () {
    test('acompanha o jogador', () {
      _esperarPonto(mundo.olho, 0, 4.5, 15.5);
      _esperarPonto(mundo.alvo, 0, 1.2, 8);
      _empurrar(mundo, 1, 0, 10);
      _esperarPonto(mundo.olho, 3, 4.5, 15.5);
      _esperarPonto(mundo.alvo, 3, 1.2, 8);
    });

    test('cena final põe todos nos lugares, olhando para o fundo', () {
      for (final jogador in Personagem.values) {
        final novo = MundoAcademia(jogador);
        _empurrar(novo, 1, 0, 3);
        novo.iniciarCenaFinal();

        expect(_ate(_eu(novo), 0, -5), 0);
        final [primeiro, segundo] = [
          for (final c in jogador.colegas)
            novo.figuras[Figura.values.byName(c.name)]!,
        ];
        expect(_ate(primeiro, -1.8, -4.6), 0);
        expect(_ate(segundo, 1.8, -4.6), 0);
        for (final estado in [_eu(novo), primeiro, segundo]) {
          expect(estado.direcao, closeTo(pi, 1e-9));
          expect(estado.andando, isFalse);
        }
        expect(_ate(novo.figuras[Figura.thalion]!, 0, -8), 0);
        expect(novo.proxima, isNull);
      }
    });

    test('vai do começo ao fim em 12 s e para', () {
      mundo.iniciarCenaFinal();
      _esperarPonto(mundo.olho, 0, 5, 2);
      _esperarPonto(mundo.alvo, 0, 1.4, -8);

      for (var i = 0; i < 60; i++) {
        mundo.avancar(0.1);
      }
      _esperarPonto(mundo.olho, 1.5, 3.6, -0.75);

      for (var i = 0; i < 60; i++) {
        mundo.avancar(0.1);
      }
      _esperarPonto(mundo.olho, 3, 2.2, -3.5);

      for (var i = 0; i < 30; i++) {
        mundo.avancar(0.1);
      }
      _esperarPonto(mundo.olho, 3, 2.2, -3.5);
      _esperarPonto(mundo.alvo, 0, 1.4, -8);
    });

    test('ignora o joystick e não reinicia', () {
      mundo.definirEntrada(1, 0);
      mundo.iniciarCenaFinal();
      mundo.avancar(0.1);
      mundo.definirEntrada(1, 0);
      mundo.avancar(0.1);
      final olho = mundo.olho;
      mundo.iniciarCenaFinal();

      expect(mundo.olho, olho);
      expect(_ate(_eu(mundo), 0, -5), 0);
      expect(mundo.distanciaAndada, 0);
    });

    test('com movimento reduzido começa na posição final', () {
      mundo
        ..movimentoReduzido = true
        ..iniciarCenaFinal();
      _esperarPonto(mundo.olho, 3, 2.2, -3.5);
      _esperarPonto(mundo.alvo, 0, 1.4, -8);
    });
  });
}
