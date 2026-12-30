import 'package:cronicas_dos_feiticeiros/dominio/personagem.dart';
import 'package:cronicas_dos_feiticeiros/telas/escolha_tela.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/tela.dart';

void main() {
  final escolhidos = <Personagem>[];
  var voltas = 0;
  setUp(() {
    escolhidos.clear();
    voltas = 0;
  });

  Widget tela() =>
      EscolhaTela(aoEscolher: escolhidos.add, aoVoltar: () => voltas++);

  testWidgets('mostra os três com descrição e atributos', (tester) async {
    await montarTela(tester, tela());

    for (final personagem in Personagem.values) {
      expect(find.text(personagem.nomeCompleto), findsOneWidget);
      expect(find.text(personagem.descricao), findsOneWidget);
    }
    expect(find.text('Inteligência: 10'), findsOneWidget);
    expect(find.text('Vida: 80'), findsOneWidget);
  });

  testWidgets('escolher avisa qual personagem', (tester) async {
    await montarTela(tester, tela());

    for (final personagem in Personagem.values) {
      await tocarEm(tester, 'Jogar com ${personagem.nome}');
    }
    expect(escolhidos, Personagem.values);
  });

  testWidgets('voltar avisa', (tester) async {
    await montarTela(tester, tela());

    await tocarEm(tester, 'Voltar');
    expect(voltas, 1);
    expect(escolhidos, isEmpty);
  });

  testWidgets('em 640x360 os botões aparecem inteiros sem rolar', (
    tester,
  ) async {
    await montarTela(tester, tela());

    for (final personagem in Personagem.values) {
      final botao = find.ancestor(
        of: find.text('Jogar com ${personagem.nome}'),
        matching: find.byType(FilledButton),
      );
      expect(tester.getRect(botao).bottom, lessThanOrEqualTo(360));
    }
  });

  testWidgets('lado a lado em tela larga e em coluna na estreita', (
    tester,
  ) async {
    Offset posicao(Personagem p) =>
        tester.getTopLeft(find.text(p.nomeCompleto));

    await montarTela(tester, tela());
    expect(posicao(Personagem.elara).dy, posicao(Personagem.kael).dy);

    await montarTela(tester, tela(), tamanho: const Size(360, 640));
    expect(
      posicao(Personagem.kael).dy,
      greaterThan(posicao(Personagem.elara).dy),
    );
  });

  for (final tamanho in tamanhosDeTela) {
    for (final escala in escalasDeFonte) {
      testWidgets('cabe em $tamanho com fonte $escala', (tester) async {
        await montarTela(
          tester,
          tela(),
          tamanho: tamanho,
          escalaDaFonte: escala,
        );
        await conferirToqueERotulos(tester);
        await tocarEm(tester, 'Jogar com Kael');
        expect(escolhidos, [Personagem.kael]);
      });
    }
  }
}
