import 'package:cronicas_dos_feiticeiros/telas/titulo_tela.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/tela.dart';

void main() {
  var continuou = 0;
  var novos = 0;
  setUp(() => continuou = novos = 0);

  Widget tela({required bool temJogo}) => TituloTela(
    temJogo: temJogo,
    aoContinuar: () => continuou++,
    aoNovoJogo: () => novos++,
  );

  testWidgets('sem jogo salvo começa direto e não oferece continuar', (
    tester,
  ) async {
    await montarTela(tester, tela(temJogo: false));

    expect(find.text('Continuar'), findsNothing);
    await tocarEm(tester, 'Novo jogo');
    expect(novos, 1);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('continuar avisa sem pedir confirmação', (tester) async {
    await montarTela(tester, tela(temJogo: true));

    await tocarEm(tester, 'Continuar');
    expect(continuou, 1);
    expect(novos, 0);
  });

  testWidgets('novo jogo pede confirmação e pode ser cancelado', (
    tester,
  ) async {
    await montarTela(tester, tela(temJogo: true));

    await tocarEm(tester, 'Novo jogo');
    expect(novos, 0);
    await tocarEm(tester, 'Voltar');
    expect(novos, 0);
    expect(find.byType(AlertDialog), findsNothing);

    await tocarEm(tester, 'Novo jogo');
    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();
    expect(novos, 0);
  });

  testWidgets('apagar aparece com menos destaque que voltar', (tester) async {
    await montarTela(tester, tela(temJogo: true));
    await tocarEm(tester, 'Novo jogo');

    Finder botao<T>(String texto) => find.ancestor(
      of: find.text(texto),
      matching: find.byWidgetPredicate((w) => w is T),
    );
    expect(botao<FilledButton>('Voltar'), findsOneWidget);
    expect(botao<FilledButton>('Apagar e começar'), findsNothing);
    expect(botao<TextButton>('Apagar e começar'), findsOneWidget);
  });

  testWidgets('confirmar apaga e começa uma única vez', (tester) async {
    await montarTela(tester, tela(temJogo: true));

    await tocarEm(tester, 'Novo jogo');
    await tocarEm(tester, 'Apagar e começar');
    expect(novos, 1);
  });

  for (final tamanho in tamanhosDeTela) {
    for (final escala in escalasDeFonte) {
      testWidgets('cabe em $tamanho com fonte $escala', (tester) async {
        await montarTela(
          tester,
          tela(temJogo: true),
          tamanho: tamanho,
          escalaDaFonte: escala,
        );
        await conferirToqueERotulos(tester);
        await tocarEm(tester, 'Novo jogo');
        await conferirToqueERotulos(tester);
        await tocarEm(tester, 'Apagar e começar');
        expect(novos, 1);
      });
    }
  }
}
