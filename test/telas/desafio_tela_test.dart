import 'dart:io';

import 'package:cronicas_dos_feiticeiros/dominio/desafio.dart';
import 'package:cronicas_dos_feiticeiros/dominio/pergunta.dart';
import 'package:cronicas_dos_feiticeiros/telas/desafio_tela.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/exemplos.dart';
import '../apoio/sorteio.dart';
import '../apoio/tela.dart';

const _dica = 'Complete a frase.';

/// Faz o papel do jogo: aplica as ações no desafio e redesenha a tela.
class _Jogo extends StatefulWidget {
  const _Jogo({required this.inicial, super.key});

  final Desafio inicial;

  @override
  State<_Jogo> createState() => _JogoState();
}

class _JogoState extends State<_Jogo> {
  late Desafio desafio = widget.inicial;
  var pausado = false;
  var respostas = 0;
  var continuacoes = 0;
  var passado = Duration.zero;
  var maiorSalto = Duration.zero;

  void mudar(VoidCallback mudanca) => setState(mudanca);

  @override
  Widget build(BuildContext context) => DesafioTela(
    desafio: desafio,
    dica: _dica,
    pausado: pausado,
    aoPassarTempo: (delta) => mudar(() {
      passado += delta;
      if (delta > maiorSalto) maiorSalto = delta;
      desafio = desafio.passarTempo(delta);
      // O jogo anota quanto a ficha perdeu.
      if (desafio.situacao == SituacaoPergunta.tempoEsgotado) {
        desafio = desafio.comVelocidadeTirada(2);
      }
    }),
    aoResponder: (indice) => mudar(() {
      respostas++;
      desafio = desafio.responder(indice);
    }),
    aoContinuar: () => mudar(() {
      continuacoes++;
      desafio = desafio.proxima(perguntasDeExemplo, SorteioFixo(1));
    }),
    aoPausar: () => mudar(() => pausado = true),
    aoRetomar: () => mudar(() => pausado = false),
  );
}

void main() {
  Desafio novo([List<Pergunta>? banco]) =>
      Desafio.novo(banco ?? perguntasDeExemplo, SorteioFixo(1));
  final certa = novo().pergunta.alternativas[novo().pergunta.correta];
  final errada =
      novo().pergunta.alternativas[(novo().pergunta.correta + 1) % 4];

  Future<_JogoState> montar(
    WidgetTester tester, {
    Desafio? desafio,
    Size tamanho = const Size(640, 360),
    double escala = 1,
  }) async {
    final chave = GlobalKey<_JogoState>();
    await montarTela(
      tester,
      _Jogo(key: chave, inicial: desafio ?? novo()),
      tamanho: tamanho,
      escalaDaFonte: escala,
    );
    return chave.currentState!;
  }

  /// Toca sem esperar o relógio parar, depois da proteção do toque duplo.
  Future<void> tocar(WidgetTester tester, String texto) async {
    await tester.pump(kDoubleTapTimeout);
    await tester.ensureVisible(find.text(texto));
    await tester.pump();
    await tester.tap(find.text(texto));
    await tester.pump();
  }

  Future<void> passar(WidgetTester tester, int segundos) async {
    for (var i = 0; i < segundos; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
  }

  /// Passa da dica e deixa o relógio dar o primeiro quadro.
  Future<_JogoState> comecar(WidgetTester tester) async {
    final jogo = await montar(tester);
    await tocar(tester, 'Começar');
    await tester.pump();
    return jogo;
  }

  testWidgets('a dica vem antes e não gasta tempo', (tester) async {
    final jogo = await montar(tester);
    await passar(tester, 5);

    expect(find.text(_dica), findsOneWidget);
    expect(find.text(jogo.desafio.pergunta.enunciado), findsNothing);
    expect(jogo.passado, Duration.zero);

    await tocar(tester, 'Começar');
    await tester.pump();
    await passar(tester, 3);

    expect(find.textContaining('Tempo: 57 s'), findsOneWidget);
  });

  testWidgets('desafio já em andamento não repete a dica', (tester) async {
    await montar(
      tester,
      desafio: novo().passarTempo(const Duration(seconds: 10)),
    );

    expect(find.text(_dica), findsNothing);
    expect(find.textContaining('Tempo: 50 s'), findsOneWidget);
  });

  testWidgets('cada quadro desconta no máximo 1 segundo', (tester) async {
    final jogo = await comecar(tester);

    await tester.pump(const Duration(seconds: 30));

    expect(jogo.maiorSalto, const Duration(seconds: 1));
    expect(jogo.desafio.restante, const Duration(seconds: 59));
  });

  testWidgets('pausado mostra a pergunta, trava e não conta', (tester) async {
    final jogo = await comecar(tester);
    await passar(tester, 2);

    await tocar(tester, 'Pausar');
    final antes = jogo.desafio.restante;
    await passar(tester, 90);

    expect(jogo.desafio.restante, antes);
    expect(tester.binding.transientCallbackCount, 0);
    expect(find.text(jogo.desafio.pergunta.enunciado), findsOneWidget);
    await tocar(tester, certa);
    expect(jogo.respostas, 0);

    await tocar(tester, 'Continuar');
    await tester.pump();
    await passar(tester, 1);
    expect(jogo.desafio.restante, antes - const Duration(seconds: 1));
  });

  testWidgets('fora do primeiro plano o tempo não anda', (tester) async {
    final jogo = await comecar(tester);
    await passar(tester, 2);
    final antes = jogo.desafio.restante;

    for (final estado in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(estado);
    }
    await passar(tester, 90);
    for (final estado in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(estado);
    }
    await tester.pump();

    expect(jogo.desafio.restante, antes);
    await passar(tester, 1);
    expect(jogo.desafio.restante, antes - const Duration(seconds: 1));
  });

  testWidgets('acerto mostra ícone, texto e explicação e para o relógio', (
    tester,
  ) async {
    final jogo = await comecar(tester);
    final explicacao = jogo.desafio.pergunta.explicacao;

    await tocar(tester, certa);

    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.text('Muito bem! Você acertou.'), findsOneWidget);
    expect(find.text(explicacao), findsOneWidget);
    final antes = jogo.passado;
    await passar(tester, 90);
    expect(jogo.passado, antes);
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('erro mostra ícone, texto e a frase certa', (tester) async {
    await comecar(tester);

    await tocar(tester, errada);

    expect(find.byIcon(Icons.school), findsOneWidget);
    expect(find.text('Quase! Vamos aprender juntos.'), findsOneWidget);
    expect(find.text('Você escolheu: $errada'), findsOneWidget);
    final frase = novo().pergunta.enunciado.replaceFirst('___', certa);
    expect(find.text(frase, findRichText: true), findsOneWidget);
    expect(find.textContaining('Velocidade'), findsNothing);
  });

  testWidgets('tempo esgotado explica a perda de Velocidade', (tester) async {
    final jogo = await comecar(tester);

    await passar(tester, 70);

    expect(jogo.desafio.situacao, SituacaoPergunta.tempoEsgotado);
    expect(jogo.passado, const Duration(seconds: 60));
    expect(find.text('O tempo acabou. Tudo bem!'), findsOneWidget);
    expect(find.textContaining('Velocidade'), findsOneWidget);
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('toque duplo não responde duas vezes nem pula a explicação', (
    tester,
  ) async {
    final jogo = await comecar(tester);
    await tester.pump(kDoubleTapTimeout);

    final botao = tester.getCenter(find.text(certa));
    await tester.tapAt(botao);
    await tester.tapAt(botao);
    await tester.pump();
    expect(jogo.respostas, 1);

    await tester.tap(find.text('Continuar'));
    await tester.pump();
    expect(jogo.continuacoes, 0);

    await tocar(tester, 'Continuar');
    expect(jogo.continuacoes, 1);
    expect(jogo.desafio.situacao, SituacaoPergunta.respondendo);
    await tester.tap(find.text(jogo.desafio.pergunta.alternativas.first));
    expect(jogo.respostas, 1);
  });

  testWidgets('dois toques em "Continuar" da pausa não passam adiante', (
    tester,
  ) async {
    final jogo = await comecar(tester);
    await tocar(tester, 'Pausar');
    await tester.pump(kDoubleTapTimeout);

    final continuar = tester.getCenter(find.text('Continuar'));
    await tester.tapAt(continuar);
    await tester.pump();
    await tester.tap(find.text(certa));
    expect(jogo.respostas, 0);

    // Depois de encerrada, o segundo toque não pula a explicação.
    await tocar(tester, certa);
    jogo.mudar(() => jogo.pausado = true);
    await tester.pump(kDoubleTapTimeout);
    await tester.tap(find.text('Continuar'));
    await tester.pump();
    await tester.tap(find.text('Continuar'));
    expect(jogo.continuacoes, 0);
  });

  testWidgets('dois toques em "Continuar" não pulam a dica', (tester) async {
    final jogo = await montar(tester);
    jogo.mudar(() => jogo.pausado = true);
    await tester.pump(kDoubleTapTimeout);

    await tester.tap(find.text('Continuar'));
    await tester.pump();
    await tester.tap(find.text('Começar'));
    await tester.pump();

    expect(find.text(_dica), findsOneWidget);
    await tocar(tester, 'Começar');
    expect(find.text(_dica), findsNothing);
  });

  testWidgets('sem resposta do jogo, avisa uma única vez', (tester) async {
    var respostas = 0;
    var tempos = 0;
    final desafio = novo().passarTempo(const Duration(milliseconds: 59500));
    await montarTela(
      tester,
      DesafioTela(
        desafio: desafio,
        dica: _dica,
        pausado: false,
        aoPassarTempo: (_) => tempos++,
        aoResponder: (_) => respostas++,
        aoContinuar: () {},
        aoPausar: () {},
        aoRetomar: () {},
      ),
    );

    await passar(tester, 5);
    await tocar(tester, certa);

    expect(tempos, 1);
    expect(respostas, 0);
  });

  for (final tamanho in tamanhosDeTela) {
    for (final escala in escalasDeFonte) {
      testWidgets('cabe em $tamanho com fonte $escala', (tester) async {
        final jogo = await montar(tester, tamanho: tamanho, escala: escala);
        await conferirToqueERotulos(tester);

        await tocar(tester, 'Começar');
        await conferirToqueERotulos(tester);
        await tocar(tester, 'Pausar');
        await conferirToqueERotulos(tester);
        await tocar(tester, 'Continuar');
        await tocar(tester, errada);
        await conferirToqueERotulos(tester);
        await tocar(tester, 'Continuar');
        expect(jogo.continuacoes, 1);
      });
    }
  }

  testWidgets('mostra a Velocidade que foi realmente perdida', (tester) async {
    final esgotado = novo().passarTempo(const Duration(seconds: 60));
    for (final (tirada, texto) in [
      (0, 'Velocidade no mínimo: nada foi tirado.'),
      (1, 'Velocidade -1: o ponto volta.'),
      (2, 'Velocidade -2: os pontos voltam.'),
    ]) {
      await montar(tester, desafio: esgotado.comVelocidadeTirada(tirada));

      expect(find.text(texto), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('pausado em celular deitado mostra todas as alternativas', (
    tester,
  ) async {
    final banco = lerPerguntas(
      File('assets/dados/perguntas/fase_01.json').readAsStringSync(),
    );
    // 2400x1080 a 420 dpi com as barras do sistema (48) ainda visíveis, menos
    // a faixa do "Voltar ao início" (56).
    for (final pergunta in banco) {
      final jogo = await montar(
        tester,
        desafio: Desafio.novo([
          pergunta,
        ], SorteioFixo(1)).passarTempo(const Duration(seconds: 1)),
        tamanho: const Size(914, 411 - 48 - 56),
      );
      jogo.mudar(() => jogo.pausado = true);
      await tester.pump();

      final janela = tester.getRect(find.byType(Scrollable));
      for (final alternativa in pergunta.alternativas) {
        final botao = tester.getRect(
          find.widgetWithText(FilledButton, alternativa),
        );
        expect(janela.expandToInclude(botao), janela, reason: pergunta.id);
      }
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('perguntas reais cabem em 640x360 sem rolar nem cortar', (
    tester,
  ) async {
    final banco = lerPerguntas(
      File('assets/dados/perguntas/fase_01.json').readAsStringSync(),
    );
    const tela = Rect.fromLTWH(0, 0, 640, 360);

    void conferir(String id) {
      for (final botao in find.byType(FilledButton).evaluate()) {
        final area = tester.getRect(find.byWidget(botao.widget));
        expect(tela.expandToInclude(area), tela, reason: id);
      }
      final rolagem = tester.state<ScrollableState>(find.byType(Scrollable));
      expect(rolagem.position.maxScrollExtent, 0, reason: id);
    }

    for (final pergunta in banco) {
      final aberta = Desafio.novo([pergunta], SorteioFixo(1));
      for (final desafio in [
        aberta.passarTempo(const Duration(seconds: 1)),
        aberta.responder((pergunta.correta + 1) % 4),
        aberta.passarTempo(const Duration(seconds: 60)).comVelocidadeTirada(0),
        aberta.passarTempo(const Duration(seconds: 60)).comVelocidadeTirada(2),
      ]) {
        await montar(tester, desafio: desafio);
        await tester.pump();
        conferir('${pergunta.id} ${desafio.situacao.name}');
        await tester.pumpWidget(const SizedBox());
      }
    }
  });
}
