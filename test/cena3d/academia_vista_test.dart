// O computador de testes não tem GPU do Flutter: a vista precisa avisar, sem
// quebrar, e deixar tentar de novo.
import 'package:cronicas_dos_feiticeiros/cena3d/academia_vista.dart';
import 'package:cronicas_dos_feiticeiros/dominio/mundo_academia.dart';
import 'package:cronicas_dos_feiticeiros/dominio/personagem.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apoio/tela.dart';

void main() {
  Future<void> esperarFalha(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Não foi possível'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }

  for (final tamanho in tamanhosDeTela) {
    testWidgets('sem GPU mostra o aviso em $tamanho', (tester) async {
      await montarTela(
        tester,
        AcademiaVista(
          mundo: MundoAcademia(Personagem.lira),
          ativa: true,
          aoTique: (_) {},
        ),
        tamanho: tamanho,
        escalaDaFonte: 2,
      );
      expect(find.text('Carregando a Academia…'), findsOneWidget);
      await esperarFalha(tester);

      await tocarEm(tester, 'Tentar de novo');
      await esperarFalha(tester);
      await conferirToqueERotulos(tester);
    });
  }
}
