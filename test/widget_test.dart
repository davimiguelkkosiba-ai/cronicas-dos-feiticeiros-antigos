import 'package:cronicas_dos_feiticeiros/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // O computador de testes não tem GPU do Flutter: a tela precisa abrir
  // mesmo assim, mostrando o carregamento ou a mensagem de falha.
  testWidgets('o app abre sem quebrar quando não há GPU', (tester) async {
    await tester.pumpWidget(const CronicasApp());
    await tester.pump();
    expect(
      find.textContaining(RegExp('Carregando|Falha ao iniciar o 3D')),
      findsOneWidget,
    );
  });
}
