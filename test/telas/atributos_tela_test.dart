import 'package:cronicas_dos_feiticeiros/dominio/ficha.dart';
import 'package:cronicas_dos_feiticeiros/dominio/personagem.dart';
import 'package:cronicas_dos_feiticeiros/telas/atributos_tela.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/tela.dart';

void main() {
  final agora = DateTime.utc(2026, 12, 30, 12);
  final resetadas = <FichaAtributos>[];
  final confirmadas = <FichaAtributos>[];
  setUp(() {
    resetadas.clear();
    confirmadas.clear();
  });

  FichaAtributos comPontos(int pontos) =>
      FichaAtributos.nova(Personagem.elara).ganharPontos(pontos);

  Widget tela(FichaAtributos ficha, {bool recomendar = false}) => AtributosTela(
    ficha: ficha,
    dica: 'Use seus pontos.',
    recomendarInteligencia: recomendar,
    agora: () => agora,
    aoResetar: resetadas.add,
    aoConfirmar: confirmadas.add,
  );

  bool ligado(WidgetTester tester, String texto) =>
      tester
          .widget<FilledButton>(
            find.ancestor(
              of: find.text(texto),
              matching: find.byType(FilledButton),
            ),
          )
          .onPressed !=
      null;

  Future<void> subir(WidgetTester tester, Atributo atributo) async {
    final botao = find.byKey(ValueKey('subir_${atributo.name}'));
    await tester.ensureVisible(botao);
    await tester.pumpAndSettle();
    await tester.tap(botao);
    await tester.pumpAndSettle();
  }

  testWidgets('mostra valor, custo e pontos', (tester) async {
    await montarTela(tester, tela(comPontos(3)));

    expect(find.text('Atributos de Elara'), findsOneWidget);
    expect(find.text('Pontos para usar: 3'), findsOneWidget);
    expect(find.text('Força: 5'), findsOneWidget);
    expect(find.text('Inteligência: 10'), findsOneWidget);
    expect(find.text('Vida: 60'), findsOneWidget);
    expect(find.text('Custa 2 pontos'), findsOneWidget);
    expect(find.text('Custa 1 ponto'), findsNWidgets(5));
    expect(find.text('Use seus pontos.'), findsOneWidget);
    expect(find.text('Recomendado'), findsNothing);
  });

  testWidgets('recomenda Inteligência quando pedido', (tester) async {
    await montarTela(tester, tela(comPontos(2), recomendar: true));

    expect(find.text('Recomendado'), findsOneWidget);
    expect(find.textContaining('em Inteligência?'), findsOneWidget);
  });

  testWidgets('comprar só avisa depois de Pronto', (tester) async {
    await montarTela(tester, tela(comPontos(3)));

    await subir(tester, Atributo.forca);
    await subir(tester, Atributo.mana);
    expect(find.text('Força: 6'), findsOneWidget);
    expect(find.text('Mana: 105'), findsOneWidget);
    expect(find.text('Pontos para usar: 1'), findsOneWidget);
    expect(confirmadas, isEmpty);

    await tocarEm(tester, 'Pronto');
    expect(confirmadas.single.valor(Atributo.forca), 6);
    expect(confirmadas.single.valor(Atributo.mana), 105);
    expect(resetadas, isEmpty);
  });

  testWidgets('sem pontos suficientes o botão fica desligado', (tester) async {
    await montarTela(tester, tela(comPontos(1)));
    bool podeTocar(Atributo a) =>
        tester
            .widget<FilledButton>(
              find.descendant(
                of: find.byKey(ValueKey('subir_${a.name}')),
                matching: find.byType(FilledButton),
              ),
            )
            .onPressed !=
        null;

    expect(podeTocar(Atributo.forca), isTrue);
    expect(podeTocar(Atributo.inteligencia), isFalse);
    await subir(tester, Atributo.inteligencia);
    expect(find.text('Inteligência: 10'), findsOneWidget);
    expect(find.text('Pontos para usar: 1'), findsOneWidget);
  });

  testWidgets('Desfazer volta só o que não foi confirmado', (tester) async {
    await montarTela(tester, tela(comPontos(3)));
    expect(ligado(tester, 'Desfazer'), isFalse);

    await subir(tester, Atributo.forca);
    await tocarEm(tester, 'Pronto');
    expect(ligado(tester, 'Desfazer'), isFalse);

    await subir(tester, Atributo.forca);
    await subir(tester, Atributo.destreza);
    await tocarEm(tester, 'Desfazer');
    expect(find.text('Destreza: 7'), findsOneWidget);
    expect(find.text('Força: 7'), findsOneWidget);
    await tocarEm(tester, 'Desfazer');
    expect(find.text('Força: 6'), findsOneWidget);
    expect(find.text('Pontos para usar: 2'), findsOneWidget);
    expect(ligado(tester, 'Desfazer'), isFalse);
  });

  testWidgets('sem ponto gasto o reset fica desligado', (tester) async {
    await montarTela(tester, tela(comPontos(3)));
    expect(ligado(tester, 'Recomeçar (3)'), isFalse);

    await subir(tester, Atributo.forca);
    expect(ligado(tester, 'Recomeçar (3)'), isFalse);
  });

  testWidgets('reset pede confirmação, vale na hora e limpa o Desfazer', (
    tester,
  ) async {
    await montarTela(tester, tela(comPontos(3).subir(Atributo.forca)));
    await subir(tester, Atributo.destreza);

    await tocarEm(tester, 'Recomeçar (3)');
    await tocarEm(tester, 'Voltar');
    expect(resetadas, isEmpty);
    expect(find.text('Destreza: 8'), findsOneWidget);

    await tocarEm(tester, 'Recomeçar (3)');
    await tocarEm(tester, 'Sim, recomeçar');
    expect(resetadas.single.pontosDisponiveis, 3);
    expect(resetadas.single.pontosGastos, 0);
    expect(confirmadas, isEmpty);
    expect(find.text('Força: 5'), findsOneWidget);
    expect(find.text('Destreza: 7'), findsOneWidget);
    expect(ligado(tester, 'Desfazer'), isFalse);
    expect(ligado(tester, 'Recomeçar (2)'), isFalse);
  });

  testWidgets('no limite de resets o botão fica desligado', (tester) async {
    var ficha = comPontos(3);
    for (var i = 0; i < 3; i++) {
      ficha = ficha.subir(Atributo.forca).resetar(agora);
    }
    await montarTela(tester, tela(ficha.subir(Atributo.forca)));

    expect(ligado(tester, 'Recomeçar (0)'), isFalse);
  });

  testWidgets('adota a ficha nova que receber', (tester) async {
    await montarTela(tester, tela(comPontos(3)));
    await subir(tester, Atributo.forca);

    await montarTela(tester, tela(comPontos(5)));
    expect(find.text('Pontos para usar: 5'), findsOneWidget);
    expect(find.text('Força: 5'), findsOneWidget);
    expect(ligado(tester, 'Desfazer'), isFalse);
  });

  for (final tamanho in tamanhosDeTela) {
    for (final escala in escalasDeFonte) {
      testWidgets('cabe em $tamanho com fonte $escala', (tester) async {
        await montarTela(
          tester,
          tela(comPontos(9).subir(Atributo.forca), recomendar: true),
          tamanho: tamanho,
          escalaDaFonte: escala,
        );
        await conferirToqueERotulos(tester);
        await subir(tester, Atributo.mana);
        await tocarEm(tester, 'Recomeçar (3)');
        await conferirToqueERotulos(tester);
        await tocarEm(tester, 'Voltar');
        await tocarEm(tester, 'Pronto');
        expect(confirmadas.single.valor(Atributo.mana), 105);
      });
    }
  }
}
