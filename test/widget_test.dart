import 'package:cronicas_dos_feiticeiros/app.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio/jogo.dart';
import 'apoio/repositorio_memoria.dart';
import 'apoio/tela.dart';

void main() {
  testWidgets('só mostra os botões do título depois de carregar', (
    tester,
  ) async {
    await tester.pumpWidget(
      CronicasApp(
        pacote: PacoteDoDisco(),
        criarRepositorio: (_) => RepositorioMemoria(),
      ),
    );
    expect(find.text('Carregando…'), findsOneWidget);
    expect(find.text('Novo jogo'), findsNothing);

    await tester.pump();
    expect(find.text('Novo jogo'), findsOneWidget);
    expect(find.text('Continuar'), findsNothing);
  });

  testWidgets('falha ao abrir avisa e deixa tentar de novo', (tester) async {
    final pacote = PacoteDoDisco()..falhar = true;
    await tester.pumpWidget(
      CronicasApp(
        pacote: pacote,
        criarRepositorio: (_) => RepositorioMemoria(),
      ),
    );
    await tester.pump();
    expect(find.textContaining('Não conseguimos abrir'), findsOneWidget);
    await conferirToqueERotulos(tester);

    pacote.falhar = false;
    await tocarEm(tester, 'Tentar de novo');
    expect(find.text('Novo jogo'), findsOneWidget);
  });

  // Sem o armazenamento do aparelho o repositório padrão não existe.
  testWidgets('sem armazenamento o app não quebra', (tester) async {
    await tester.pumpWidget(CronicasApp(pacote: PacoteDoDisco()));
    await tester.pump();

    expect(find.textContaining('Não conseguimos abrir'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
