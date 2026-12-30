import 'dart:convert';

import 'package:cronicas_dos_feiticeiros/dominio/ficha.dart';
import 'package:cronicas_dos_feiticeiros/dominio/personagem.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final agora = DateTime.utc(2026, 12, 30, 12);

  FichaAtributos comPontos(int pontos, [Personagem p = Personagem.elara]) =>
      FichaAtributos.nova(p).ganharPontos(pontos);

  FichaAtributos subirVezes(FichaAtributos ficha, Atributo a, int vezes) {
    var atual = ficha;
    for (var i = 0; i < vezes; i++) {
      atual = atual.subir(a);
    }
    return atual;
  }

  FichaAtributos lerDeVolta(FichaAtributos ficha) => FichaAtributos.fromJson(
    jsonDecode(jsonEncode(ficha.toJson())) as Map<String, Object?>,
  );

  test('ficha nova tem os atributos iniciais e nenhum ponto', () {
    final ficha = FichaAtributos.nova(Personagem.kael);
    for (final a in Atributo.values) {
      expect(ficha.valor(a), Personagem.kael.iniciais[a]);
      expect(ficha.passos[a], 0);
    }
    expect(ficha.pontosDisponiveis, 0);
    expect(ficha.pontosGastos, 0);
    expect(ficha.velocidadePerdida, 0);
    expect(ficha.resets, isEmpty);
    expect(ficha.podeSubir(Atributo.forca), isFalse);
  });

  group('subir', () {
    test('custo olha o destino na passagem de 10 para 11', () {
      final nova = comPontos(10, Personagem.kael); // Força 9
      expect(nova.custoDeSubir(Atributo.forca), 1);
      final dez = nova.subir(Atributo.forca);
      expect(dez.valor(Atributo.forca), 10);
      expect(dez.custoDeSubir(Atributo.forca), 2);
      final onze = dez.subir(Atributo.forca);
      expect(onze.valor(Atributo.forca), 11);
      expect(onze.pontosDisponiveis, 7);
      expect(onze.pontosGastos, 3);
    });

    test('custo passa de 2 para 3 na passagem de 20 para 21', () {
      // Inteligência 10: dez compras de 2 pontos levam a 20.
      final vinte = subirVezes(comPontos(100), Atributo.inteligencia, 9);
      expect(vinte.custoDeSubir(Atributo.inteligencia), 2);
      final noLimite = vinte.subir(Atributo.inteligencia);
      expect(noLimite.valor(Atributo.inteligencia), 20);
      expect(noLimite.custoDeSubir(Atributo.inteligencia), 3);
    });

    test('Mana sobe de 5 em 5 e o custo conta os passos comprados', () {
      final nove = subirVezes(comPontos(100), Atributo.mana, 9);
      expect(nove.custoDeSubir(Atributo.mana), 1); // 10º passo
      final dez = nove.subir(Atributo.mana);
      expect(dez.valor(Atributo.mana), 150);
      expect(dez.custoDeSubir(Atributo.mana), 2); // 11º passo
      final vinte = subirVezes(dez, Atributo.mana, 10);
      expect(vinte.custoDeSubir(Atributo.mana), 3); // 21º passo
      expect(vinte.pontosGastos, 30);
    });

    test('sem pontos suficientes lança StateError', () {
      expect(() => comPontos(0).subir(Atributo.forca), throwsStateError);
    });

    test('não altera a ficha original', () {
      final antes = comPontos(3);
      antes.subir(Atributo.forca);
      expect(antes.pontosDisponiveis, 3);
      expect(antes.valor(Atributo.forca), 5);
      expect(() => antes.passos[Atributo.forca] = 9, throwsUnsupportedError);
      expect(() => antes.resets.add(agora), throwsUnsupportedError);
    });

    test('pontos negativos lançam StateError', () {
      expect(() => comPontos(0).ganharPontos(-1), throwsStateError);
    });
  });

  group('perda por tempo', () {
    test('tira 2 de Velocidade e devolve 2 pontos', () {
      final ficha = FichaAtributos.nova(Personagem.elara).perderPorTempo();
      expect(ficha.valor(Atributo.velocidade), 6);
      expect(ficha.velocidadePerdida, 2);
      expect(ficha.pontosDisponiveis, 2);
    });

    test('não passa do mínimo e só devolve o que perdeu', () {
      var ficha = FichaAtributos.nova(Personagem.elara); // Velocidade 8
      for (var i = 0; i < 3; i++) {
        ficha = ficha.perderPorTempo();
      }
      expect(ficha.valor(Atributo.velocidade), 2);
      ficha = ficha.perderPorTempo();
      expect(ficha.valor(Atributo.velocidade), 1);
      expect(ficha.pontosDisponiveis, 7);
      ficha = ficha.perderPorTempo();
      expect(ficha.valor(Atributo.velocidade), 1);
      expect(ficha.pontosDisponiveis, 7);
    });
  });

  group('reset', () {
    test('devolve os pontos gastos e zera as compras', () {
      final ficha = comPontos(4)
          .subir(Atributo.forca)
          .subir(Atributo.vida)
          .resetar(agora);
      expect(ficha.pontosDisponiveis, 4);
      expect(ficha.pontosGastos, 0);
      expect(ficha.valor(Atributo.forca), 5);
      expect(ficha.valor(Atributo.vida), 60);
      expect(ficha.resets, [agora]);
    });

    test('não desfaz a Velocidade perdida', () {
      final ficha = comPontos(2)
          .subir(Atributo.velocidade)
          .perderPorTempo()
          .resetar(agora);
      expect(ficha.valor(Atributo.velocidade), 6);
      expect(ficha.velocidadePerdida, 2);
      expect(ficha.pontosDisponiveis, 4);
    });

    test('perda que comeu passos comprados não devolve pontos duas vezes', () {
      // Velocidade 8 + 2 comprados = 10; cinco perdas levam ao mínimo (9).
      var ficha = subirVezes(comPontos(2), Atributo.velocidade, 2);
      for (var i = 0; i < 5; i++) {
        ficha = ficha.perderPorTempo();
      }
      expect(ficha.velocidadePerdida, 9);
      final resetada = ficha.resetar(agora);
      expect(resetada.valor(Atributo.velocidade), 1);
      expect(resetada.velocidadePerdida, 7);
      // 2 ganhos + 7 devolvidos pela perda definitiva.
      expect(resetada.pontosDisponiveis, 9);
      expect(lerDeVolta(resetada).valor(Atributo.velocidade), 1);
    });

    test('o quarto é recusado e liberado depois de 1 hora', () {
      var ficha = comPontos(0);
      for (var i = 0; i < 3; i++) {
        final momento = agora.add(Duration(minutes: i));
        expect(ficha.resetsRestantes(momento), 3 - i);
        ficha = ficha.resetar(momento);
      }
      final quase = agora.add(const Duration(minutes: 59, seconds: 59));
      expect(ficha.resetsRestantes(quase), 0);
      expect(() => ficha.resetar(quase), throwsStateError);
      final depois = agora.add(const Duration(hours: 1));
      expect(ficha.resetsRestantes(depois), 1);
      expect(ficha.resetar(depois).resets, hasLength(3));
    });

    test('datas no futuro não contam', () {
      var ficha = comPontos(0);
      for (var i = 0; i < 3; i++) {
        ficha = ficha.resetar(agora);
      }
      final relogioAtrasado = agora.subtract(const Duration(days: 1));
      expect(ficha.resetsRestantes(relogioAtrasado), 3);
    });

    test('guarda a data em UTC', () {
      final ficha = comPontos(0).resetar(agora.toLocal());
      expect(ficha.resets.single.isUtc, isTrue);
      expect(ficha.resets.single, agora);
    });
  });

  group('JSON', () {
    test('ida e volta', () {
      final original = comPontos(10)
          .subir(Atributo.mana)
          .perderPorTempo()
          .resetar(agora)
          .subir(Atributo.forca);
      final lida = lerDeVolta(original);
      expect(lida.toJson(), original.toJson());
      expect(lida.personagem, Personagem.elara);
      expect(lida.valor(Atributo.velocidade), 6);
      expect(lida.resets, [agora]);
    });

    test('inválido lança FormatException', () {
      final base = comPontos(3).subir(Atributo.forca).toJson();
      final passos = base['passos']! as Map<String, Object?>;
      final invalidos = <String, Object?>{
        'personagem': 'morgath',
        'pontosDisponiveis': -1,
        'pontosGastos': 0, // menos pontos que passos
        'velocidadePerdida': 50, // abaixo do mínimo
        'passos': {...passos, 'forca': '1'},
        'resets': ['ontem'],
      };
      for (final MapEntry(:key, :value) in invalidos.entries) {
        expect(
          () => FichaAtributos.fromJson({...base, key: value}),
          throwsFormatException,
          reason: key,
        );
        expect(
          () => FichaAtributos.fromJson({...base}..remove(key)),
          throwsFormatException,
          reason: 'sem $key',
        );
      }
      expect(
        () => FichaAtributos.fromJson({
          ...base,
          'resets': [42],
        }),
        throwsFormatException,
      );
    });
  });
}
