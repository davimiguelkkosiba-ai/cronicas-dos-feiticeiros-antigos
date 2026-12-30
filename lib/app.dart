/// O aplicativo: abre o jogo salvo e troca entre título, escolha e fase.
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'cena3d/academia_vista.dart';
import 'dados/conteudo.dart';
import 'dados/repositorio_local.dart';
import 'dados/repositorio_progresso.dart';
import 'dominio/mundo_academia.dart';
import 'dominio/pergunta.dart';
import 'dominio/personagem.dart';
import 'telas/escolha_tela.dart';
import 'telas/fase1_tela.dart';
import 'telas/jogo_controle.dart';
import 'telas/tema.dart';
import 'telas/titulo_tela.dart';

Widget _academia(
  MundoAcademia mundo, {
  required bool ativa,
  required ValueChanged<double> aoTique,
}) => AcademiaVista(mundo: mundo, ativa: ativa, aoTique: aoTique);

/// Os parâmetros existem para os testes; o jogo usa os padrões.
class CronicasApp extends StatelessWidget {
  const CronicasApp({
    this.pacote,
    this.criarRepositorio = RepositorioLocal.new,
    this.cena = _academia,
    this.sorteio,
    this.agora,
    super.key,
  });

  /// De onde vem o conteúdo; nulo usa o do aplicativo.
  final AssetBundle? pacote;
  final RepositorioProgresso Function(List<Pergunta> banco) criarRepositorio;
  final ConstrutorCena cena;
  final Random? sorteio;
  final DateTime Function()? agora;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crônicas dos Feiticeiros Antigos',
      debugShowCheckedModeBanner: false,
      theme: temaDoJogo(),
      home: _Inicio(this),
    );
  }
}

enum _Tela { titulo, escolha, fase }

class _Inicio extends StatefulWidget {
  const _Inicio(this.app);

  final CronicasApp app;

  @override
  State<_Inicio> createState() => _InicioState();
}

class _InicioState extends State<_Inicio> {
  /// Nulo até o conteúdo e o jogo salvo serem lidos.
  JogoControle? _controle;
  var _falhou = false;
  var _tela = _Tela.titulo;
  late final AppLifecycleListener _cicloDeVida;

  @override
  void initState() {
    super.initState();
    // O Android pode devolver as barras do sistema ao voltar para o jogo.
    _cicloDeVida = AppLifecycleListener(onResume: _ocuparTelaToda);
    _ocuparTelaToda();
    unawaited(_abrir());
  }

  /// Esconde as barras do sistema; um arrasto da borda as mostra por instantes.
  void _ocuparTelaToda() => unawaited(
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky),
  );

  @override
  void dispose() {
    _cicloDeVida.dispose();
    _controle?.dispose();
    super.dispose();
  }

  Future<void> _abrir() async {
    final app = widget.app;
    final pacote = app.pacote ?? rootBundle;
    try {
      final conteudo = await Conteudo.carregar(pacote);
      final controle = JogoControle(
        repositorio: app.criarRepositorio(conteudo.perguntas),
        conteudo: conteudo,
        sorteio: app.sorteio,
        agora: app.agora,
      );
      await controle.carregar();
      if (!mounted) return controle.dispose();
      setState(() => _controle = controle);
    } catch (erro, pilha) {
      debugPrint('Falha ao abrir o jogo: $erro');
      debugPrintStack(stackTrace: pilha, maxFrames: 8);
      // Sem isto, a nova tentativa receberia a mesma falha guardada.
      pacote.clear();
      if (mounted) setState(() => _falhou = true);
    }
  }

  void _tentarDeNovo() {
    setState(() => _falhou = false);
    unawaited(_abrir());
  }

  void _ir(_Tela tela) => setState(() => _tela = tela);

  void _escolher(JogoControle controle, Personagem personagem) {
    unawaited(controle.novoJogo(personagem));
    _ir(_Tela.fase);
  }

  @override
  Widget build(BuildContext context) {
    final controle = _controle;
    if (controle == null) {
      return _Abertura(falhou: _falhou, aoTentarDeNovo: _tentarDeNovo);
    }
    // O "voltar" do Android: a escolha volta ao título, o título sai do jogo e
    // a fase decide sozinha (abre a pausa).
    return PopScope(
      canPop: _tela != _Tela.escolha,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu && _tela == _Tela.escolha) _ir(_Tela.titulo);
      },
      child: switch (_tela) {
        _Tela.titulo => TituloTela(
          temJogo: controle.progresso != null,
          aoContinuar: () => _ir(_Tela.fase),
          aoNovoJogo: () => _ir(_Tela.escolha),
        ),
        _Tela.escolha => EscolhaTela(
          aoEscolher: (personagem) => _escolher(controle, personagem),
          aoVoltar: () => _ir(_Tela.titulo),
        ),
        _Tela.fase => Fase1Tela(
          controle: controle,
          cena: widget.app.cena,
          aoSair: () => _ir(_Tela.titulo),
        ),
      },
    );
  }
}

/// Enquanto o jogo abre, ou quando não dá para abrir.
class _Abertura extends StatelessWidget {
  const _Abertura({required this.falhou, required this.aoTentarDeNovo});

  final bool falhou;
  final VoidCallback aoTentarDeNovo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: falhou
                ? PainelJogo(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Ops! Não conseguimos abrir o jogo. '
                          'Vamos tentar mais uma vez?',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        BotaoJogo(
                          texto: 'Tentar de novo',
                          icone: Icons.refresh,
                          aoTocar: aoTentarDeNovo,
                        ),
                      ],
                    ),
                  )
                : const Text('Carregando…', textAlign: TextAlign.center),
          ),
        ),
      ),
    );
  }
}
