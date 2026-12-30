/// Tela do desafio de completar frases, com o relógio da pergunta.
library;

import 'dart:async';

import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../dominio/desafio.dart';
import '../dominio/regras.dart';
import 'tema.dart';

/// Mostra a pergunta atual do [desafio] e, depois de encerrada, a explicação.
///
/// Só desenha e conta o tempo: cada quadro com a pergunta aberta avisa
/// [aoPassarTempo] (no máximo 1 s por vez). O relógio para enquanto a dica está
/// na tela, com [pausado], com o aplicativo fora do primeiro plano e com a
/// pergunta encerrada.
class DesafioTela extends StatefulWidget {
  const DesafioTela({
    required this.desafio,
    required this.dica,
    required this.pausado,
    required this.aoPassarTempo,
    required this.aoResponder,
    required this.aoContinuar,
    required this.aoPausar,
    required this.aoRetomar,
    super.key,
  });

  final Desafio desafio;

  /// Mostrada antes da primeira pergunta, sem gastar tempo.
  final String dica;
  final bool pausado;
  final ValueChanged<Duration> aoPassarTempo;
  final ValueChanged<int> aoResponder;
  final VoidCallback aoContinuar;
  final VoidCallback aoPausar;
  final VoidCallback aoRetomar;

  @override
  State<DesafioTela> createState() => _DesafioTelaState();
}

class _DesafioTelaState extends State<DesafioTela>
    with SingleTickerProviderStateMixin {
  static const _saltoMaximo = Duration(seconds: 1);

  late final Ticker _relogio;
  late final AppLifecycleListener _cicloDeVida;
  late bool _mostrarDica;
  var _noPrimeiroPlano = true;
  var _anterior = Duration.zero;

  /// Já avisamos que este desafio acabou; espera o próximo estado.
  var _avisado = false;

  /// Segura o segundo toque de quem toca duas vezes quando a tela muda.
  Timer? _protecao;

  bool get _aberta => widget.desafio.situacao == SituacaoPergunta.respondendo;

  @override
  void initState() {
    super.initState();
    final desafio = widget.desafio;
    _mostrarDica =
        _aberta &&
        desafio.usadas.length == 1 &&
        desafio.restante == Regras.tempoPorPergunta;
    final estado = WidgetsBinding.instance.lifecycleState;
    _noPrimeiroPlano = estado == null || estado == AppLifecycleState.resumed;
    _relogio = createTicker(_aoQuadro);
    _cicloDeVida = AppLifecycleListener(
      onStateChange: (estado) {
        _noPrimeiroPlano = estado == AppLifecycleState.resumed;
        _ajustarRelogio();
      },
    );
    _ajustarRelogio();
    // O toque duplo em quem abriu o desafio não pode começar o relógio.
    if (_mostrarDica) _protegerToques();
  }

  @override
  void didUpdateWidget(DesafioTela antigo) {
    super.didUpdateWidget(antigo);
    final antes = antigo.desafio;
    final agora = widget.desafio;
    if (!identical(antes, agora)) _avisado = false;
    if (antes.pergunta.id != agora.pergunta.id ||
        antes.situacao != agora.situacao ||
        (antigo.pausado && !widget.pausado)) {
      _protegerToques();
    }
    _ajustarRelogio();
  }

  @override
  void dispose() {
    _protecao?.cancel();
    _cicloDeVida.dispose();
    _relogio.dispose();
    super.dispose();
  }

  void _ajustarRelogio() {
    final contar =
        _noPrimeiroPlano &&
        !widget.pausado &&
        !_mostrarDica &&
        !_avisado &&
        _aberta;
    if (contar == _relogio.isActive) return;
    if (contar) {
      _anterior = Duration.zero;
      unawaited(_relogio.start().orCancel.catchError((Object _) {}));
    } else {
      _relogio.stop();
    }
  }

  void _aoQuadro(Duration decorrido) {
    var delta = decorrido - _anterior;
    _anterior = decorrido;
    if (delta <= Duration.zero) return;
    if (delta > _saltoMaximo) delta = _saltoMaximo;
    if (delta >= widget.desafio.restante) {
      _avisado = true;
      _relogio.stop();
    }
    widget.aoPassarTempo(delta);
  }

  void _protegerToques() {
    _protecao?.cancel();
    _protecao = Timer(kDoubleTapTimeout, () {});
  }

  bool get _toqueValido => !_avisado && !(_protecao?.isActive ?? false);

  void _comecar() {
    if (!_mostrarDica || !_toqueValido || widget.pausado) return;
    _protegerToques();
    setState(() => _mostrarDica = false);
    _ajustarRelogio();
  }

  void _responder(int indice) {
    if (!_toqueValido || widget.pausado || !_aberta) return;
    _avisado = true;
    _ajustarRelogio();
    widget.aoResponder(indice);
  }

  void _continuar() {
    if (!_toqueValido || _aberta) return;
    _avisado = true;
    widget.aoContinuar();
  }

  @override
  Widget build(BuildContext context) {
    final desafio = widget.desafio;
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: PainelJogo(
              child: _mostrarDica
                  ? _Quadro(
                      key: const ValueKey('dica'),
                      corpo: _corpoDaDica(context),
                      rodape: widget.pausado
                          ? _botaoContinuar(widget.aoRetomar)
                          : BotaoJogo(
                              texto: 'Começar',
                              icone: Icons.play_arrow,
                              aoTocar: _comecar,
                            ),
                    )
                  : _Quadro(
                      key: ValueKey((desafio.pergunta.id, desafio.situacao)),
                      topo: _aberta ? _topo(context) : null,
                      corpo: _aberta
                          ? _corpoDaPergunta(context)
                          : _corpoDaExplicacao(context),
                      // Com a pergunta aberta e pausada, "Continuar" vai no
                      // alto, para as alternativas caberem em tela baixa.
                      rodape: _aberta
                          ? null
                          : _botaoContinuar(
                              widget.pausado ? widget.aoRetomar : _continuar,
                            ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _botaoContinuar(VoidCallback aoTocar) =>
      BotaoJogo(texto: 'Continuar', icone: Icons.play_arrow, aoTocar: aoTocar);

  Widget _corpoDaDica(BuildContext context) => Column(
    children: [
      Icon(
        Icons.lightbulb,
        size: 48,
        color: Theme.of(context).colorScheme.primary,
      ),
      const SizedBox(height: 12),
      Text(
        widget.dica,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    ],
  );

  Widget _topo(BuildContext context) {
    final tema = Theme.of(context);
    final restante = widget.desafio.restante;
    final segundos =
        (restante.inMilliseconds + Duration.millisecondsPerSecond - 1) ~/
        Duration.millisecondsPerSecond;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        Text.rich(
          TextSpan(
            children: [
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Icon(
                  widget.pausado ? Icons.pause_circle : Icons.timer,
                  color: tema.colorScheme.primary,
                  size: 28,
                ),
              ),
              TextSpan(
                text: widget.pausado
                    ? ' Pausado: $segundos s'
                    : ' Tempo: $segundos s',
              ),
            ],
          ),
          style: tema.textTheme.titleLarge,
        ),
        if (widget.pausado)
          _botaoContinuar(widget.aoRetomar)
        else
          BotaoJogo(
            texto: 'Pausar',
            icone: Icons.pause,
            aoTocar: widget.aoPausar,
          ),
      ],
    );
  }

  Widget _corpoDaPergunta(BuildContext context) {
    final tema = Theme.of(context);
    final pergunta = widget.desafio.pergunta;
    // Pausada, a criança ainda precisa ler as alternativas para pesquisar.
    final estilo = tema.filledButtonTheme.style?.copyWith(
      foregroundColor: WidgetStateProperty.resolveWith(
        (estados) =>
            estados.contains(WidgetState.disabled) ? Colors.white70 : null,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          pergunta.enunciado,
          textAlign: TextAlign.center,
          style: tema.textTheme.bodyLarge,
        ),
        const SizedBox(height: 12),
        Theme(
          data: tema.copyWith(
            filledButtonTheme: FilledButtonThemeData(style: estilo),
          ),
          child: LayoutBuilder(
            builder: (context, limites) {
              final colunas = limites.maxWidth >= 480 ? 2 : 1;
              final largura = (limites.maxWidth - 8 * (colunas - 1)) / colunas;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (i, texto) in pergunta.alternativas.indexed)
                    SizedBox(
                      width: largura,
                      child: BotaoJogo(
                        texto: texto,
                        aoTocar: widget.pausado ? null : () => _responder(i),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        if (widget.pausado) ...[
          const SizedBox(height: 12),
          Text(
            'O tempo parou. Pesquise com calma e volte quando quiser!',
            textAlign: TextAlign.center,
            style: tema.textTheme.bodyMedium,
          ),
        ],
      ],
    );
  }

  Widget _corpoDaExplicacao(BuildContext context) {
    final tema = Theme.of(context);
    final desafio = widget.desafio;
    final pergunta = desafio.pergunta;
    final escolhida = desafio.escolhida;
    final partes = pergunta.enunciado.split('___');
    final (icone, titulo) = switch (desafio.situacao) {
      SituacaoPergunta.certa => (
        Icons.check_circle,
        'Muito bem! Você acertou.',
      ),
      SituacaoPergunta.tempoEsgotado => (
        Icons.hourglass_bottom,
        'O tempo acabou. Tudo bem!',
      ),
      _ => (Icons.school, 'Quase! Vamos aprender juntos.'),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          liveRegion: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icone, size: 32, color: tema.colorScheme.primary),
              const SizedBox(width: 8),
              Flexible(child: Text(titulo, style: tema.textTheme.titleLarge)),
            ],
          ),
        ),
        const SizedBox(height: 4),
        // A frase já completa, com a resposta certa em destaque.
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: partes.first),
              TextSpan(
                text: pergunta.alternativas[pergunta.correta],
                style: TextStyle(
                  color: tema.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                ),
              ),
              TextSpan(text: partes.skip(1).join('___')),
            ],
          ),
          style: tema.textTheme.bodyMedium,
        ),
        if (desafio.situacao == SituacaoPergunta.errada && escolhida != null)
          Text(
            'Você escolheu: ${pergunta.alternativas[escolhida]}',
            style: tema.textTheme.bodyMedium,
          ),
        const SizedBox(height: 4),
        Text(pergunta.explicacao, style: tema.textTheme.bodyMedium),
        if (desafio.velocidadeTirada case final tirada?) ...[
          const SizedBox(height: 4),
          Text(switch (tirada) {
            0 => 'Velocidade no mínimo: nada foi tirado.',
            1 => 'Velocidade -1: o ponto volta.',
            _ => 'Velocidade -$tirada: os pontos voltam.',
          }, style: tema.textTheme.bodyMedium),
        ],
      ],
    );
  }
}

/// Topo e rodapé ficam sempre à vista; só o meio rola quando não cabe.
class _Quadro extends StatefulWidget {
  const _Quadro({required this.corpo, this.topo, this.rodape, super.key});

  final Widget corpo;
  final Widget? topo;
  final Widget? rodape;

  @override
  State<_Quadro> createState() => _QuadroState();
}

class _QuadroState extends State<_Quadro> {
  final _rolagem = ScrollController();

  @override
  void dispose() {
    _rolagem.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.topo case final topo?) ...[topo, const SizedBox(height: 8)],
        Flexible(
          child: Scrollbar(
            controller: _rolagem,
            thumbVisibility: true,
            child: SingleChildScrollView(
              controller: _rolagem,
              child: widget.corpo,
            ),
          ),
        ),
        if (widget.rodape case final rodape?) ...[
          const SizedBox(height: 8),
          Center(child: rodape),
        ],
      ],
    );
  }
}
