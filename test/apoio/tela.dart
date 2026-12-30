/// Monta uma tela nos testes em um tamanho e uma escala de fonte.
library;

import 'dart:io';

import 'package:cronicas_dos_feiticeiros/telas/tema.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Tamanhos em que nenhuma tela pode estourar.
const tamanhosDeTela = [Size(640, 360), Size(360, 640), Size(1280, 800)];

/// Escalas de fonte em que nenhuma tela pode estourar.
const escalasDeFonte = [1.0, 2.0];

/// Troca a fonte quadrada dos testes (bem mais larga) pela Roboto do SDK, a do
/// Android. Vale para o resto do arquivo de teste que a chamar.
Future<void> carregarRoboto() async {
  final pasta =
      '${Platform.environment['FLUTTER_ROOT']}'
      '/bin/cache/artifacts/material_fonts';
  final fonte = FontLoader('Roboto');
  for (final peso in ['regular', 'bold']) {
    fonte.addFont(
      File('$pasta/roboto-$peso.ttf').readAsBytes().then(ByteData.sublistView),
    );
  }
  await fonte.load();
}

/// Mostra [tela] com o tema do jogo. Um estouro de layout falha o teste.
Future<void> montarTela(
  WidgetTester tester,
  Widget tela, {
  Size tamanho = const Size(640, 360),
  double escalaDaFonte = 1,
}) async {
  tester.view
    ..physicalSize = tamanho
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = escalaDaFonte;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    MaterialApp(
      theme: temaDoJogo(),
      home: Material(child: tela),
    ),
  );
}

/// Rola até o texto, se preciso, toca nele e espera as animações.
Future<void> tocarEm(WidgetTester tester, String texto) async {
  await tester.ensureVisible(find.text(texto));
  await tester.pumpAndSettle();
  await tester.tap(find.text(texto));
  await tester.pumpAndSettle();
}

/// Confere alvos de toque de 48 dp ou mais e com rótulo de semântica.
Future<void> conferirToqueERotulos(WidgetTester tester) async {
  final semantica = tester.ensureSemantics();
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  semantica.dispose();
}
