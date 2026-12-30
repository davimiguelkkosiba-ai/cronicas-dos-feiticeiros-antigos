import 'package:cronicas_dos_feiticeiros/dominio/personagem.dart';
import 'package:cronicas_dos_feiticeiros/dominio/roteiro.dart';
import 'package:cronicas_dos_feiticeiros/telas/dialogo_painel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/tela.dart';

void main() {
  const falas = [
    Fala(quem: Falante.narrador, texto: 'Os portões se abrem para {jogador}.'),
    Fala(quem: Falante.thalion, texto: 'Olá, {jogador}!'),
    Fala(quem: Falante.jogador, texto: 'Oi!'),
  ];
  var terminou = 0;
  var pulou = 0;
  setUp(() => terminou = pulou = 0);

  Widget painel({List<Fala> conversa = falas, bool comPular = false}) =>
      DialogoPainel(
        falas: conversa,
        jogador: Personagem.lira,
        aoTerminar: () => terminou++,
        aoPular: comPular ? () => pulou++ : null,
      );

  /// Espera o painel voltar a aceitar toques e toca no texto.
  Future<void> tocar(WidgetTester tester, String texto) async {
    await tester.pump(const Duration(milliseconds: 300));
    await tocarEm(tester, texto);
  }

  testWidgets('toque duplo não pula fala', (tester) async {
    await montarTela(tester, painel(comPular: true));
    Future<void> tocarApos(int milissegundos, String texto) async {
      await tester.pump(Duration(milliseconds: milissegundos));
      await tester.tap(find.text(texto));
      await tester.pump();
    }

    // Logo ao abrir.
    await tocarApos(0, 'Próximo');
    await tocarApos(0, 'Pular');
    expect(find.text('Os portões se abrem para Lira.'), findsOneWidget);
    expect(pulou, 0);

    await tocarApos(300, 'Próximo');
    await tocarApos(100, 'Próximo');
    await tocarApos(100, 'Olá, Lira!');
    expect(find.text('Olá, Lira!'), findsOneWidget);

    await tocarApos(100, 'Próximo');
    expect(find.text('Oi!'), findsOneWidget);
    await tocarApos(100, 'Continuar');
    expect(terminou, 0);
    await tocarApos(200, 'Continuar');
    expect(terminou, 1);
  });

  testWidgets('texto que não cabe: o quadro só avança no fim', (tester) async {
    final longa = Fala(quem: Falante.thalion, texto: 'palavra ' * 17);
    await montarTela(
      tester,
      painel(conversa: [longa, falas.last]),
      escalaDaFonte: 2,
    );
    await tester.pump(const Duration(milliseconds: 300));

    final nome = find.text('Mestre Thalion');
    await tester.tap(nome);
    await tester.pump(const Duration(milliseconds: 300));
    expect(nome, findsOneWidget);

    final rolagem = tester
        .widget<SingleChildScrollView>(find.byType(SingleChildScrollView))
        .controller!;
    rolagem.jumpTo(rolagem.position.maxScrollExtent);
    await tester.pump();
    await tester.tapAt(tester.getCenter(find.byType(SingleChildScrollView)));
    await tester.pump();
    expect(find.text('Oi!'), findsOneWidget);
  });

  testWidgets('texto que não cabe: o botão avança', (tester) async {
    final longa = Fala(quem: Falante.thalion, texto: 'palavra ' * 17);
    await montarTela(tester, painel(conversa: [longa]), escalaDaFonte: 2);

    await tocar(tester, 'Continuar');
    expect(terminou, 1);
  });

  testWidgets('mostra quem fala e troca o nome do jogador', (tester) async {
    await montarTela(tester, painel());

    expect(find.text('Os portões se abrem para Lira.'), findsOneWidget);
    expect(find.text('Lira'), findsNothing);

    await tocar(tester, 'Próximo');
    expect(find.text('Mestre Thalion'), findsOneWidget);
    expect(find.text('Olá, Lira!'), findsOneWidget);

    await tocar(tester, 'Próximo');
    expect(find.text('Lira'), findsOneWidget);
    expect(find.text('Pular'), findsNothing);
  });

  testWidgets('avança por toque no quadro e termina uma única vez', (
    tester,
  ) async {
    await montarTela(tester, painel());

    await tocar(tester, 'Os portões se abrem para Lira.');
    await tocar(tester, 'Olá, Lira!');
    expect(terminou, 0);

    await tocar(tester, 'Continuar');
    await tocar(tester, 'Continuar');
    await tocar(tester, 'Oi!');
    expect(terminou, 1);
  });

  testWidgets('pular avisa uma vez e não termina depois', (tester) async {
    await montarTela(tester, painel(comPular: true));

    await tocar(tester, 'Pular');
    await tocar(tester, 'Pular');
    await tocar(tester, 'Próximo');

    expect(pulou, 1);
    expect(terminou, 0);
  });

  testWidgets('conversa nova recomeça; a mesma continua', (tester) async {
    await montarTela(tester, painel());
    await tocar(tester, 'Próximo');
    await montarTela(tester, painel(conversa: [...falas]));
    expect(find.text('Olá, Lira!'), findsOneWidget);

    await montarTela(
      tester,
      painel(
        conversa: const [Fala(quem: Falante.kael, texto: 'Hum.')],
      ),
    );
    expect(find.text('Hum.'), findsOneWidget);
    await tocar(tester, 'Continuar');
    expect(terminou, 1);
  });

  testWidgets('toque fora do quadro passa para a cena', (tester) async {
    var toquesNaCena = 0;
    await montarTela(
      tester,
      Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => toquesNaCena++,
            ),
          ),
          painel(),
        ],
      ),
    );

    await tester.tapAt(const Offset(10, 10));
    await tester.pump();

    expect(toquesNaCena, 1);
    expect(find.text('Os portões se abrem para Lira.'), findsOneWidget);
  });

  for (final tamanho in tamanhosDeTela) {
    for (final escala in escalasDeFonte) {
      testWidgets('cabe em $tamanho com fonte $escala', (tester) async {
        // Fala no limite de 140 caracteres do roteiro.
        final longa = Fala(quem: Falante.thalion, texto: 'palavra ' * 17);
        await montarTela(
          tester,
          painel(conversa: [longa], comPular: true),
          tamanho: tamanho,
          escalaDaFonte: escala,
        );

        await conferirToqueERotulos(tester);
        await tocar(tester, 'Continuar');
        expect(terminou, 1);
      });
    }
  }
}
