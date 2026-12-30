/// A Fase 1 inteira: escolhe o que mostrar pela etapa do progresso, move o
/// salão e cuida da pausa. As regras ficam em `lib/dominio/`.
library;

import 'dart:async';

import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter_scene/kit.dart' show VirtualJoystick;
import 'package:material_ui/material_ui.dart';

import '../dominio/desafio.dart';
import '../dominio/ficha.dart';
import '../dominio/mundo_academia.dart';
import '../dominio/personagem.dart';
import '../dominio/progresso.dart';
import '../dominio/regras.dart';
import '../dominio/roteiro.dart';
import 'atributos_tela.dart';
import 'desafio_tela.dart';
import 'dialogo_painel.dart';
import 'jogo_controle.dart';
import 'tema.dart';

/// Monta a janela 3D. Os testes usam uma falsa, porque o PC não tem GPU.
typedef ConstrutorCena = Widget Function(
  MundoAcademia mundo, {
  required bool ativa,
  required ValueChanged<double> aoTique,
});

typedef _Conversa = ({
  String chave,
  List<Fala> falas,
  VoidCallback aoTerminar,
  VoidCallback? aoPular,
});

/// Joga a Fase 1 a partir do progresso guardado em [controle], que já precisa
/// ter um jogo.
class Fase1Tela extends StatefulWidget {
  const Fase1Tela({
    required this.controle,
    required this.cena,
    required this.aoSair,
    super.key,
  });

  final JogoControle controle;
  final ConstrutorCena cena;

  /// Volta ao título.
  final VoidCallback aoSair;

  @override
  State<Fase1Tela> createState() => _Fase1TelaState();
}

class _Fase1TelaState extends State<Fase1Tela> {
  /// Metros andados para o tutorial passar de "andar" para "conversar".
  static const _distanciaDoTutorial = 1.5;

  /// Faixa do alto reservada ao botão de pausa.
  static const _barraDoAlto = 72.0;

  /// Espaço de baixo ocupado pelo joystick.
  static const _barraDeBaixo = 152.0;

  /// De quanto em quanto tempo de pergunta o relógio é salvo: se o aplicativo
  /// for morto, a criança não ganha de volta mais que isso.
  static const _intervaloDeGravacao = Duration(seconds: 5);

  late final MundoAcademia _mundo;
  late final AppLifecycleListener _cicloDeVida;
  late EtapaFase1 _etapa;

  /// A vista só é recriada quando [_vistaAtiva] muda: assim o 3D não é
  /// redesenhado a cada segundo do desafio.
  Widget? _vista;
  var _vistaAtiva = false;

  /// Falso até o primeiro quadro do 3D. Antes disso nada cobre o aviso de
  /// carregamento ou de falha.
  var _cenaPronta = false;

  var _pausado = false;
  var _verAtributos = false;
  Figura? _conversandoCom;
  Figura? _proxima;
  var _andou = false;

  /// Ativo enquanto os toques são ignorados, logo depois de a tela mudar.
  Timer? _espera;
  var _segurandoToques = false;

  Progresso get _progresso => widget.controle.progresso!;

  Roteiro get _roteiro => widget.controle.conteudo.roteiro;

  @override
  void initState() {
    super.initState();
    final progresso = _progresso;
    _mundo = MundoAcademia(progresso.ficha.personagem);
    _etapa = progresso.etapa;
    if (_etapa == EtapaFase1.cenaFinal) _mundo.iniciarCenaFinal();
    // Reaberto no meio de uma pergunta: o relógio espera a criança.
    final desafio = progresso.desafio;
    _pausado =
        _etapa == EtapaFase1.desafio &&
        desafio!.situacao == SituacaoPergunta.respondendo &&
        (desafio.usadas.length > 1 ||
            desafio.restante < Regras.tempoPorPergunta);
    widget.controle.addListener(_aoMudar);
    _cicloDeVida = AppLifecycleListener(
      onStateChange: (estado) {
        if (estado != AppLifecycleState.resumed) _pausar();
      },
    );
    _protegerToques();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _mundo.movimentoReduzido = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void dispose() {
    widget.controle.removeListener(_aoMudar);
    _cicloDeVida.dispose();
    _espera?.cancel();
    super.dispose();
  }

  void _aoMudar() {
    final etapa = _progresso.etapa;
    if (etapa != _etapa) {
      _etapa = etapa;
      _parar();
      if (etapa == EtapaFase1.cenaFinal) _mundo.iniciarCenaFinal();
      if (etapa == EtapaFase1.atributos || etapa == EtapaFase1.concluida) {
        _protegerToques();
      }
    }
    setState(() {});
  }

  void _protegerToques() {
    _espera?.cancel();
    _segurandoToques = true;
    _espera = Timer(kDoubleTapTimeout, () {
      setState(() => _segurandoToques = false);
    });
  }

  void _parar() => _mundo.definirEntrada(0, 0);

  void _aoTique(double dt) {
    if (_pausado) return;
    _mundo.avancar(dt);
    final proxima = _mundo.proxima;
    final andou = _andou || _mundo.distanciaAndada >= _distanciaDoTutorial;
    // Só redesenha a tela quando algo visível muda.
    if (_cenaPronta && proxima == _proxima && andou == _andou) return;
    setState(() {
      _cenaPronta = true;
      _proxima = proxima;
      _andou = andou;
    });
  }

  void _pausar() {
    _parar();
    unawaited(widget.controle.salvar());
    if (!_pausado) setState(() => _pausado = true);
  }

  void _retomar() {
    setState(() {
      _pausado = false;
      _protegerToques();
    });
  }

  void _sair() {
    _parar();
    widget.aoSair();
  }

  /// Botão "voltar" do Android.
  void _voltar() {
    if (_verAtributos) {
      setState(() => _verAtributos = false);
    } else {
      _pausar();
    }
  }

  void _conversar(Figura com) {
    _parar();
    setState(() => _conversandoCom = com);
  }

  void _fimDaConversa(Figura com) {
    setState(() => _conversandoCom = null);
    final progresso = _progresso;
    if (com == Figura.thalion) {
      if (progresso.etapa != EtapaFase1.thalion) return;
      final controle = widget.controle;
      controle.atualizar(
        (p) => p.iniciarDesafio(controle.conteudo.perguntas, controle.sorteio),
      );
    } else if (progresso.etapa == EtapaFase1.colegas) {
      final colega = Personagem.values.byName(com.name);
      if (progresso.conhecidos.contains(colega)) return;
      widget.controle.atualizar((p) => p.conhecer(colega));
    }
  }

  void _terminarChegada() {
    if (_progresso.etapa != EtapaFase1.chegada) return;
    widget.controle.atualizar((p) => p.terminarChegada());
  }

  void _terminarCenaFinal() {
    if (_progresso.etapa != EtapaFase1.cenaFinal) return;
    widget.controle.atualizar((p) => p.terminarCenaFinal());
  }

  void _passarTempo(Duration delta) {
    int intervalos(Desafio d) =>
        (Regras.tempoPorPergunta - d.restante).inMicroseconds ~/
        _intervaloDeGravacao.inMicroseconds;
    final antes = intervalos(_progresso.desafio!);
    final controle = widget.controle
      ..atualizar((p) => p.passarTempo(delta), salvar: false);
    final desafio = controle.progresso!.desafio!;
    // A perda de Velocidade não pode sumir se o app fechar agora.
    if (desafio.situacao == SituacaoPergunta.tempoEsgotado ||
        intervalos(desafio) != antes) {
      unawaited(controle.salvar());
    }
  }

  void _continuarDesafio() {
    final controle = widget.controle;
    controle.atualizar(
      (p) => p.continuarDesafio(controle.conteudo.perguntas, controle.sorteio),
    );
  }

  void _trocarFicha(FichaAtributos ficha) =>
      widget.controle.atualizar((p) => p.trocarFicha(ficha));

  /// "Pronto" nos atributos. Chamar de novo não muda nada.
  void _confirmarAtributos(FichaAtributos ficha) {
    switch (_progresso.etapa) {
      case EtapaFase1.atributos:
        widget.controle.atualizar(
          (p) => p.trocarFicha(ficha).confirmarAtributos(),
        );
      case EtapaFase1.concluida:
        _trocarFicha(ficha);
        setState(() => _verAtributos = false);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tela = switch (_etapa) {
      EtapaFase1.desafio => _desafio(context),
      EtapaFase1.atributos => _atributos(),
      EtapaFase1.concluida => _verAtributos ? _atributos() : _fim(context),
      _ => null,
    };
    final ativa = tela == null && !_pausado;
    if (_vista == null || ativa != _vistaAtiva) {
      _vistaAtiva = ativa;
      _vista = widget.cena(_mundo, ativa: ativa, aoTique: _aoTique);
    }
    // O desafio pausado já tem o próprio "Continuar".
    final menuDePausa = _pausado && _etapa != EtapaFase1.desafio;
    final recuo = _cenaPronta
        ? 0.0
        : _barraDoAlto + MediaQuery.paddingOf(context).top;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) _voltar();
      },
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              top: recuo,
              child: ExcludeSemantics(
                excluding: tela != null || menuDePausa,
                child: _vista,
              ),
            ),
            AbsorbPointer(
              absorbing: _segurandoToques,
              child: ExcludeSemantics(
                excluding: menuDePausa,
                child: tela ?? _salao(),
              ),
            ),
            if (menuDePausa) _MenuDePausa(aoContinuar: _retomar, aoSair: _sair),
          ],
        ),
      ),
    );
  }

  /// Controles, dicas e falas por cima da cena.
  Widget _salao() {
    final conversa = _cenaPronta ? _conversa() : null;
    final andando =
        _cenaPronta &&
        !_pausado &&
        conversa == null &&
        (_etapa == EtapaFase1.colegas || _etapa == EtapaFase1.thalion);
    return Stack(
      fit: StackFit.expand,
      children: [
        if (andando) SafeArea(child: _controles()),
        if (conversa != null)
          Positioned.fill(
            top: _barraDoAlto,
            child: DialogoPainel(
              key: ValueKey(conversa.chave),
              falas: conversa.falas,
              jogador: _progresso.ficha.personagem,
              aoTerminar: conversa.aoTerminar,
              aoPular: conversa.aoPular,
            ),
          ),
        SafeArea(
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: _BotaoRedondo(
                texto: 'Pausar',
                icone: Icons.pause,
                aoTocar: _pausar,
              ),
            ),
          ),
        ),
      ],
    );
  }

  _Conversa? _conversa() {
    if (_etapa == EtapaFase1.chegada) {
      return (
        chave: 'chegada',
        falas: _roteiro.chegada,
        aoTerminar: _terminarChegada,
        aoPular: null,
      );
    }
    if (_etapa == EtapaFase1.cenaFinal) {
      return (
        chave: 'cenaFinal',
        falas: _roteiro.cenaFinal,
        aoTerminar: _terminarCenaFinal,
        aoPular: _terminarCenaFinal,
      );
    }
    final com = _conversandoCom;
    if (com == null) return null;
    final falas = com == Figura.thalion
        ? (_etapa == EtapaFase1.thalion
              ? _roteiro.thalionDesafio
              : _roteiro.thalionEspera)
        : _roteiro.colegas[Personagem.values.byName(com.name)]!;
    return (
      chave: 'conversa-${com.name}',
      falas: falas,
      aoTerminar: () => _fimDaConversa(com),
      aoPular: null,
    );
  }

  Widget _controles() {
    final dica = _etapa == EtapaFase1.thalion
        ? 'thalion'
        : (_andou ? 'conversar' : 'andar');
    final proxima = _mundo.proxima;
    return LayoutBuilder(
      builder: (context, limites) {
        // Em tela estreita "Conversar" vai para cima do joystick.
        final estreita = limites.maxWidth < 480;
        return Stack(
          children: [
            Positioned(
              top: 8,
              left: 8,
              right: _barraDoAlto,
              bottom: _barraDeBaixo,
              child: Align(
                alignment: Alignment.topCenter,
                child: PainelJogo(
                  child: SingleChildScrollView(
                    child: Text(
                      _roteiro.dicas[dica]!,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 16,
              bottom: 16,
              child: Semantics(
                label: 'Controle de andar',
                child: VirtualJoystick(
                  // Para cima na tela é Y negativo: o fundo do salão.
                  onChanged: (direcao) =>
                      _mundo.definirEntrada(direcao.x, direcao.y),
                ),
              ),
            ),
            if (proxima != null)
              Positioned(
                left: estreita ? 16 : _barraDeBaixo,
                right: 16,
                bottom: estreita ? _barraDeBaixo : 16,
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: BotaoJogo(
                    texto: 'Conversar',
                    icone: Icons.chat_bubble,
                    aoTocar: () => _conversar(proxima),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _desafio(BuildContext context) {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: EdgeInsets.only(top: _pausado ? 56 : 0),
            child: DesafioTela(
              desafio: _progresso.desafio!,
              dica: _roteiro.dicas['desafio']!,
              pausado: _pausado,
              aoPassarTempo: _passarTempo,
              aoResponder: (indice) =>
                  widget.controle.atualizar((p) => p.responder(indice)),
              aoContinuar: _continuarDesafio,
              aoPausar: _pausar,
              aoRetomar: _retomar,
            ),
          ),
          if (_pausado)
            SafeArea(
              child: Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: _BotaoRedondo(
                    texto: 'Voltar ao início',
                    icone: Icons.home,
                    aoTocar: _sair,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _atributos() {
    final progresso = _progresso;
    return AtributosTela(
      ficha: progresso.ficha,
      dica: _roteiro.dicas['atributos']!,
      recomendarInteligencia: progresso.desafio?.tudoCerto ?? false,
      agora: widget.controle.agora,
      aoResetar: _trocarFicha,
      aoConfirmar: _confirmarAtributos,
    );
  }

  Widget _fim(BuildContext context) {
    final tema = Theme.of(context);
    return Material(
      color: tema.scaffoldBackgroundColor,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.emoji_events,
                  size: 64,
                  color: tema.colorScheme.primary,
                ),
                Semantics(
                  header: true,
                  child: Text(
                    'Fim da Fase 1',
                    textAlign: TextAlign.center,
                    style: tema.textTheme.headlineMedium,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Parabéns, ${_progresso.ficha.personagem.nome}! '
                  'A próxima aula será a de poções.',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  alignment: WrapAlignment.center,
                  children: [
                    BotaoJogo(
                      texto: 'Ver atributos',
                      icone: Icons.bar_chart,
                      aoTocar: () => setState(() {
                        _verAtributos = true;
                        _protegerToques();
                      }),
                    ),
                    BotaoJogo(
                      texto: 'Voltar ao início',
                      icone: Icons.home,
                      aoTocar: _sair,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Botão só com ícone, de tamanho fixo, para o alto da tela.
class _BotaoRedondo extends StatelessWidget {
  const _BotaoRedondo({
    required this.texto,
    required this.icone,
    required this.aoTocar,
  });

  final String texto;
  final IconData icone;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => IconButton.filled(
    tooltip: texto,
    iconSize: 32,
    constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
    onPressed: aoTocar,
    icon: Icon(icone),
  );
}

class _MenuDePausa extends StatelessWidget {
  const _MenuDePausa({required this.aoContinuar, required this.aoSair});

  final VoidCallback aoContinuar;
  final VoidCallback aoSair;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black87,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: PainelJogo(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Jogo pausado',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    alignment: WrapAlignment.center,
                    children: [
                      BotaoJogo(
                        key: const ValueKey('pausa_continuar'),
                        texto: 'Continuar',
                        icone: Icons.play_arrow,
                        aoTocar: aoContinuar,
                      ),
                      BotaoJogo(
                        texto: 'Voltar ao início',
                        icone: Icons.home,
                        aoTocar: aoSair,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
