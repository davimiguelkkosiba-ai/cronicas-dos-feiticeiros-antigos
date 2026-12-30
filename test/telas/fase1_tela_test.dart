import 'package:cronicas_dos_feiticeiros/app.dart';
import 'package:cronicas_dos_feiticeiros/dominio/desafio.dart';
import 'package:cronicas_dos_feiticeiros/dominio/mundo_academia.dart';
import 'package:cronicas_dos_feiticeiros/dominio/personagem.dart';
import 'package:cronicas_dos_feiticeiros/dominio/progresso.dart';
import 'package:cronicas_dos_feiticeiros/telas/desafio_tela.dart';
import 'package:cronicas_dos_feiticeiros/telas/tema.dart';
import 'package:flutter_scene/kit.dart' show VirtualJoystick;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/camera.dart';
import '../apoio/jogo.dart';
import '../apoio/repositorio_memoria.dart';
import '../apoio/sorteio.dart';
import '../apoio/tela.dart';

const _depoisDaProtecao = Duration(milliseconds: 400);

void main() {
  late RepositorioMemoria repositorio;
  late CenaFalsa cena;

  setUp(() {
    repositorio = RepositorioMemoria();
    cena = CenaFalsa();
  });

  Widget app() => CronicasApp(
    pacote: PacoteDoDisco(),
    criarRepositorio: (_) => repositorio,
    cena: cena.construir,
    sorteio: SorteioFixo(1),
  );

  Future<void> abrir(
    WidgetTester tester, {
    Size tamanho = const Size(640, 360),
    double escala = 1,
  }) async {
    tester.view
      ..physicalSize = tamanho
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = escala;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(app());
    await tester.pump();
  }

  /// Toca depois da proteção do toque duplo, sem esperar animações sem fim.
  Future<void> tocar(WidgetTester tester, Finder alvo) async {
    await tester.pump(_depoisDaProtecao);
    await tester.ensureVisible(alvo);
    await tester.pump();
    await tester.tap(alvo);
    await tester.pump();
  }

  Future<void> tocarTexto(WidgetTester tester, String texto) =>
      tocar(tester, find.text(texto));

  final pausar = find.byTooltip('Pausar');
  final joystick = find.byType(VirtualJoystick);

  Future<void> tique(WidgetTester tester, [double dt = 0.1]) async {
    cena.aoTique!(dt);
    await tester.pump();
  }

  Future<void> conversa(WidgetTester tester) async {
    while (find.text('Próximo').evaluate().isNotEmpty) {
      await tocarTexto(tester, 'Próximo');
    }
    await tocarTexto(tester, 'Continuar');
    await tester.pump();
  }

  Future<void> andarAte(WidgetTester tester, Figura alvo) async {
    final mundo = cena.mundo!;
    for (var i = 0; i < 200 && mundo.proxima != alvo; i++) {
      final eu = mundo.figuras[mundo.figuraDoJogador]!;
      final la = mundo.figuras[alvo]!;
      mundo.definirEntrada(la.x - eu.x, la.z - eu.z);
      cena.aoTique!(0.1);
    }
    mundo.definirEntrada(0, 0);
    expect(mundo.proxima, alvo);
    await tique(tester);
  }

  Future<void> conversarCom(WidgetTester tester, Figura alvo) async {
    await andarAte(tester, alvo);
    await tocarTexto(tester, 'Conversar');
    expect(joystick, findsNothing);
  }

  Progresso salvo() => repositorio.salvo!;

  String respostaCerta() {
    final pergunta = salvo().desafio!.pergunta;
    return pergunta.alternativas[pergunta.correta];
  }

  Future<void> novoJogo(WidgetTester tester, Personagem quem) async {
    await abrir(tester);
    await tocarTexto(tester, 'Novo jogo');
    await tocarTexto(tester, 'Jogar com ${quem.nome}');
  }

  for (final personagem in Personagem.values) {
    testWidgets('joga a fase inteira com ${personagem.nome}', (tester) async {
      await novoJogo(tester, personagem);
      expect(salvo().etapa, EtapaFase1.chegada);
      expect(cena.mundo!.jogador, personagem);

      // Antes do primeiro quadro nada cobre o aviso do 3D.
      expect(find.text('Próximo'), findsNothing);
      expect(pausar, findsOneWidget);
      await tique(tester);
      expect(joystick, findsNothing);
      await conversa(tester);

      expect(salvo().etapa, EtapaFase1.colegas);
      await tique(tester);
      expect(joystick, findsOneWidget);
      expect(find.textContaining('Arraste o controle'), findsOneWidget);
      expect(find.text('Conversar'), findsNothing);
      cena.mundo!.definirEntrada(0, -1);
      for (var i = 0; i < 6; i++) {
        await tique(tester);
      }
      expect(find.textContaining('Arraste o controle'), findsNothing);
      expect(find.textContaining('Chegue perto'), findsOneWidget);

      await conversarCom(tester, Figura.thalion);
      expect(find.textContaining('vá conhecer'), findsNothing);
      await conversa(tester);
      expect(salvo().etapa, EtapaFase1.colegas);

      final colegas = [
        for (final c in personagem.colegas) Figura.values.byName(c.name),
      ];
      await conversarCom(tester, colegas.first);
      await conversa(tester);
      // Conversar de novo com o mesmo colega não conta duas vezes.
      await conversarCom(tester, colegas.first);
      await conversa(tester);
      expect(salvo().conhecidos, hasLength(1));
      await conversarCom(tester, colegas.last);
      await conversa(tester);

      expect(salvo().etapa, EtapaFase1.thalion);
      expect(find.textContaining('tapete roxo'), findsOneWidget);
      await conversarCom(tester, colegas.first);
      await conversa(tester);
      expect(salvo().etapa, EtapaFase1.thalion);
      await conversarCom(tester, Figura.thalion);
      await conversa(tester);

      expect(salvo().etapa, EtapaFase1.desafio);
      expect(cena.ativa, isFalse);
      expect(joystick, findsNothing);
      await tocarTexto(tester, 'Começar');
      final criacoes = cena.criacoes;
      while (salvo().etapa == EtapaFase1.desafio) {
        await tocarTexto(tester, respostaCerta());
        await tocarTexto(tester, 'Continuar');
      }

      expect(cena.criacoes, criacoes, reason: 'a vista 3D não é recriada');
      expect(salvo().etapa, EtapaFase1.atributos);
      expect(cena.ativa, isFalse);
      expect(find.textContaining('Inteligência?'), findsOneWidget);
      await tocarTexto(tester, 'Pronto');

      expect(salvo().etapa, EtapaFase1.cenaFinal);
      expect(cena.ativa, isTrue);
      expect(joystick, findsNothing);
      await tique(tester);
      expect(cena.mundo!.alvo.z, -7);
      await tocarTexto(tester, 'Pular');

      expect(salvo().etapa, EtapaFase1.concluida);
      expect(find.text('Fim da Fase 1'), findsOneWidget);
      expect(cena.ativa, isFalse);

      // Pontos guardados ainda podem ser usados.
      final pontos = salvo().ficha.pontosDisponiveis;
      await tocarTexto(tester, 'Ver atributos');
      await tocar(tester, find.byKey(const ValueKey('subir_forca')));
      await tocarTexto(tester, 'Pronto');
      expect(salvo().etapa, EtapaFase1.concluida);
      expect(salvo().ficha.pontosDisponiveis, lessThan(pontos));
      expect(find.text('Fim da Fase 1'), findsOneWidget);

      await tocarTexto(tester, 'Voltar ao início');
      await tocarTexto(tester, 'Continuar');
      expect(find.text('Fim da Fase 1'), findsOneWidget);
    });
  }

  /// Jogo salvo no meio de uma pergunta, 10 s depois de ela abrir.
  Progresso noMeioDaPergunta() =>
      Progresso.novo(Personagem.elara)
          .terminarChegada()
          .conhecer(Personagem.lira)
          .conhecer(Personagem.kael)
          .iniciarDesafio(perguntasReais, SorteioFixo(1))
          .passarTempo(const Duration(seconds: 10));

  Future<void> continuarDoTitulo(WidgetTester tester) async {
    await abrir(tester);
    await tocarTexto(tester, 'Continuar');
  }

  void ciclo(WidgetTester tester, List<AppLifecycleState> estados) {
    for (final estado in estados) {
      tester.binding.handleAppLifecycleStateChanged(estado);
    }
  }

  const sair = [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ];
  const voltar = [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ];

  testWidgets('fechar e reabrir mantém a pergunta e o tempo', (tester) async {
    repositorio.salvo = noMeioDaPergunta();
    final pergunta = salvo().desafio!.pergunta;
    await continuarDoTitulo(tester);

    expect(find.text('Pausado: 50 s'), findsNothing);
    expect(find.textContaining('Pausado: 50 s'), findsOneWidget);
    await tester.pump(const Duration(seconds: 30));
    await tocarTexto(tester, 'Continuar');
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    // Por quadro não se grava: antes dos 5 s o save não muda.
    final gravacoes = repositorio.gravados.length;
    expect(salvo().desafio!.restante, const Duration(seconds: 50));

    ciclo(tester, sair);
    await tester.pump();
    expect(repositorio.gravados.length, greaterThan(gravacoes));
    final restante = salvo().desafio!.restante;
    expect(restante, lessThan(const Duration(seconds: 48)));
    ciclo(tester, voltar);
    await tester.pump(const Duration(seconds: 5));
    expect(find.textContaining('Pausado'), findsOneWidget);
    expect(salvo().desafio!.restante, restante);

    await tester.pumpWidget(const SizedBox());
    cena = CenaFalsa();
    await continuarDoTitulo(tester);

    expect(find.text(pergunta.enunciado), findsOneWidget);
    expect(salvo().desafio!.restante, restante);
    final segundos = (restante.inMilliseconds / 1000).ceil();
    expect(find.textContaining('Pausado: $segundos s'), findsOneWidget);
  });

  testWidgets('o relógio da pergunta é salvo a cada 5 s', (tester) async {
    repositorio.salvo = noMeioDaPergunta(); // restam 50 s
    await continuarDoTitulo(tester);
    await tocarTexto(tester, 'Continuar'); // tira a pausa
    await tester.pump(_depoisDaProtecao);
    repositorio.gravados.clear();

    Future<void> passar(int segundos) async {
      for (var i = 0; i < segundos; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
    }

    await passar(3);
    expect(repositorio.gravados, isEmpty);
    await passar(3);
    expect(repositorio.gravados, hasLength(1));
    expect(salvo().desafio!.restante.inSeconds, inInclusiveRange(44, 45));
    await passar(10);
    expect(repositorio.gravados, hasLength(3));
  });

  testWidgets('o tempo esgotado é salvo na hora', (tester) async {
    repositorio.salvo = noMeioDaPergunta();
    final velocidade = salvo().ficha.valor(Atributo.velocidade);
    await continuarDoTitulo(tester);
    await tocarTexto(tester, 'Continuar');
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(seconds: 1));
    }

    expect(salvo().desafio!.situacao, SituacaoPergunta.tempoEsgotado);
    expect(salvo().ficha.valor(Atributo.velocidade), velocidade - 2);
  });

  testWidgets('pausado no desafio dá para voltar ao título', (tester) async {
    repositorio.salvo = noMeioDaPergunta();
    await continuarDoTitulo(tester);

    await tocar(tester, find.byTooltip('Voltar ao início'));
    expect(find.text('Novo jogo'), findsOneWidget);

    await tocarTexto(tester, 'Continuar');
    expect(find.textContaining('Pausado: 50 s'), findsOneWidget);
  });

  testWidgets('dois toques em "Continuar" não respondem', (tester) async {
    repositorio.salvo = noMeioDaPergunta();
    await continuarDoTitulo(tester);
    await tester.pump(_depoisDaProtecao);

    final onde = tester.getCenter(find.text('Continuar'));
    await tester.tapAt(onde);
    await tester.pump();
    await tester.tapAt(onde);
    await tester.pump();

    expect(salvo().desafio!.situacao, SituacaoPergunta.respondendo);
    expect(find.byType(DesafioTela), findsOneWidget);
  });

  testWidgets('voltar do Android: escolha, título e pausa', (tester) async {
    await abrir(tester);
    await tocarTexto(tester, 'Novo jogo');
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Novo jogo'), findsOneWidget);

    await tocarTexto(tester, 'Novo jogo');
    await tocarTexto(tester, 'Jogar com Kael');
    await tique(tester);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Jogo pausado'), findsOneWidget);
    expect(cena.ativa, isFalse);

    await tocar(tester, find.byKey(const ValueKey('pausa_continuar')));
    expect(find.text('Jogo pausado'), findsNothing);
    expect(cena.ativa, isTrue);
    expect(find.text('Próximo'), findsOneWidget);

    await tocar(tester, pausar);
    await tocarTexto(tester, 'Voltar ao início');
    expect(find.text('Novo jogo'), findsOneWidget);
  });

  testWidgets('sair do primeiro plano pausa o salão até "Continuar"', (
    tester,
  ) async {
    repositorio.salvo = Progresso.novo(Personagem.lira).terminarChegada();
    await continuarDoTitulo(tester);
    await tique(tester);
    final gravacoes = repositorio.gravados.length;

    // No meio de um arrasto, que é o caso difícil.
    await tester.pump(_depoisDaProtecao);
    final gesto = await tester.startGesture(tester.getCenter(joystick));
    await gesto.moveBy(const Offset(0, -50));
    await gesto.moveBy(const Offset(0, -10));
    await tique(tester);
    expect(cena.mundo!.distanciaAndada, greaterThan(0));
    ciclo(tester, sair);
    await tester.pump();
    ciclo(tester, voltar);
    await tester.pump();
    await gesto.up();

    expect(tester.takeException(), isNull);
    expect(repositorio.gravados.length, greaterThan(gravacoes));
    expect(find.text('Jogo pausado'), findsOneWidget);
    expect(joystick, findsNothing);
    final antes = cena.mundo!.distanciaAndada;
    await tique(tester);
    await tocar(tester, find.byKey(const ValueKey('pausa_continuar')));
    await tique(tester);
    expect(cena.mundo!.distanciaAndada, antes, reason: 'a entrada zerou');
  });

  testWidgets('o joystick anda para o fundo do salão', (tester) async {
    repositorio.salvo = Progresso.novo(Personagem.lira).terminarChegada();
    await continuarDoTitulo(tester);
    await tique(tester);
    await tester.pump(_depoisDaProtecao);

    final gesto = await tester.startGesture(tester.getCenter(joystick));
    await gesto.moveBy(const Offset(0, -30));
    await gesto.moveBy(const Offset(0, -30));
    await tique(tester);
    final eu = cena.mundo!.figuras[Figura.lira]!;
    expect(eu.z, lessThan(9));
    expect(eu.x, closeTo(0, 0.01));
    await gesto.up();
    await tique(tester);
    expect(cena.mundo!.figuras[Figura.lira]!.andando, isFalse);
  });

  /// Jogo salvo já na cena final, pelas regras do próprio domínio.
  Progresso naCenaFinal() {
    var progresso = noMeioDaPergunta().responder(0);
    while (!progresso.desafio!.terminou) {
      progresso = progresso
          .continuarDesafio(perguntasReais, SorteioFixo(1))
          .responder(0);
    }
    return progresso
        .continuarDesafio(perguntasReais, SorteioFixo(1))
        .confirmarAtributos();
  }

  Progresso faseConcluida() => naCenaFinal().terminarCenaFinal();

  for (final personagem in Personagem.values) {
    testWidgets('cena final de ${personagem.nome}: todos visíveis acima da '
        'fala', (tester) async {
      // 2400x1080 a 420 dpi.
      const tamanho = Size(914, 411);
      var progresso = Progresso.novo(personagem).terminarChegada();
      for (final colega in personagem.colegas) {
        progresso = progresso.conhecer(colega);
      }
      progresso = progresso
          .iniciarDesafio(perguntasReais, SorteioFixo(1))
          .responder(0);
      while (!progresso.desafio!.terminou) {
        progresso = progresso
            .continuarDesafio(perguntasReais, SorteioFixo(1))
            .responder(0);
      }
      repositorio.salvo = progresso
          .continuarDesafio(perguntasReais, SorteioFixo(1))
          .confirmarAtributos();
      await abrir(tester, tamanho: tamanho);
      await tocarTexto(tester, 'Continuar');
      await tique(tester);
      final mundo = cena.mundo!;

      var fim = false;
      while (!fim) {
        final fala = tester.getRect(find.byType(PainelJogo));
        // Começo, meio e fim do passeio da câmera.
        for (var passo = 0; passo <= 120; passo += 20) {
          final areas = [
            for (final figura in Figura.values) naTela(mundo, figura, tamanho),
          ]..sort((a, b) => a.left.compareTo(b.left));
          for (final (i, area) in areas.indexed) {
            expect(area.top, greaterThan(0));
            expect(area.bottom, lessThan(fala.top));
            expect(area.left, greaterThan(0));
            expect(area.right, lessThan(tamanho.width));
            if (i > 0) expect(area.left, greaterThan(areas[i - 1].right));
          }
          for (var i = 0; i < 20; i++) {
            mundo.avancar(0.1);
          }
        }
        fim = find.text('Próximo').evaluate().isEmpty;
        if (!fim) await tocarTexto(tester, 'Próximo');
      }
    });
  }

  testWidgets('redução de movimento e cena final restaurada', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    repositorio.salvo = naCenaFinal();
    await continuarDoTitulo(tester);

    expect(cena.mundo!.movimentoReduzido, isTrue);
    expect(cena.mundo!.olho.z, 1.5);
    await tique(tester);
    expect(find.textContaining('Você se saiu bem'), findsOneWidget);
  });

  for (final tamanho in tamanhosDeTela) {
    for (final escala in escalasDeFonte) {
      testWidgets('salão e pausa cabem em $tamanho com fonte $escala', (
        tester,
      ) async {
        repositorio.salvo = Progresso.novo(Personagem.elara).terminarChegada();
        await abrir(tester, tamanho: tamanho, escala: escala);
        await tocarTexto(tester, 'Continuar');
        await tique(tester);
        await andarAte(tester, Figura.lira);
        await tester.pump(_depoisDaProtecao);
        await conferirToqueERotulos(tester);

        // Nada se sobrepõe ao botão de pausa nem ao joystick.
        final botoes = [
          tester.getRect(pausar),
          tester.getRect(joystick),
          tester.getRect(find.byType(FilledButton)),
        ];
        for (final (i, um) in botoes.indexed) {
          for (final outro in botoes.skip(i + 1)) {
            expect(um.overlaps(outro), isFalse);
          }
        }

        await tocarTexto(tester, 'Conversar');
        await conferirToqueERotulos(tester);
        await tocar(tester, pausar);
        await conferirToqueERotulos(tester);
        expect(tester.takeException(), isNull);
      });

      testWidgets('desafio pausado e fim cabem em $tamanho, fonte $escala', (
        tester,
      ) async {
        repositorio.salvo = noMeioDaPergunta();
        await abrir(tester, tamanho: tamanho, escala: escala);
        await tocarTexto(tester, 'Continuar');
        await tester.pump(_depoisDaProtecao);
        await conferirToqueERotulos(tester);
        expect(
          tester
              .getRect(find.byTooltip('Voltar ao início'))
              .overlaps(tester.getRect(find.byType(FilledButton).last)),
          isFalse,
        );
        await tester.pumpWidget(const SizedBox());

        repositorio.salvo = faseConcluida();
        await abrir(tester, tamanho: tamanho, escala: escala);
        await tocarTexto(tester, 'Continuar');
        await tester.pump(_depoisDaProtecao);
        await conferirToqueERotulos(tester);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
