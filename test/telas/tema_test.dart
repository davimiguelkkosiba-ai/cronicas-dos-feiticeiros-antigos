import 'package:cronicas_dos_feiticeiros/telas/tema.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/tela.dart';

void main() {
  testWidgets('botão tem alvo grande, rótulo, ícone e avisa o toque', (
    tester,
  ) async {
    var toques = 0;
    await montarTela(
      tester,
      Center(
        child: BotaoJogo(
          texto: 'Ir',
          icone: Icons.star,
          aoTocar: () => toques++,
        ),
      ),
    );

    expect(
      tester.getSize(find.byType(FilledButton)).height,
      greaterThanOrEqualTo(48),
    );
    expect(find.byIcon(Icons.star), findsOneWidget);
    await conferirToqueERotulos(tester);
    await tocarEm(tester, 'Ir');
    expect(toques, 1);
  });

  testWidgets('botão sem ação fica desligado', (tester) async {
    await montarTela(
      tester,
      const Center(child: BotaoJogo(texto: 'Ir', aoTocar: null)),
    );

    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).enabled,
      isFalse,
    );
  });

  testWidgets('painel mostra o conteúdo com contraste legível', (tester) async {
    await montarTela(
      tester,
      const Center(child: PainelJogo(child: Text('Olá'))),
    );

    expect(find.text('Olá'), findsOneWidget);
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  });
}
