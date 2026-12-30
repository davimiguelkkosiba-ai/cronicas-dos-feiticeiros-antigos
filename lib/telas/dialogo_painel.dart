/// Caixa de conversa na parte de baixo da tela.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../dominio/personagem.dart';
import '../dominio/roteiro.dart';
import 'tema.dart';

/// Mostra uma fala por vez. Avança ao tocar no quadro ou no botão; [aoTerminar]
/// é chamado uma única vez, depois da última. Com [aoPular], oferece "Pular".
///
/// Toques logo depois de a fala aparecer são ignorados, para um toque duplo não
/// pular uma fala. Se o texto não couber, o quadro só avança depois de rolado
/// até o fim; o botão avança sempre.
///
/// Fica sobre a cena: só o quadro recebe toques.
class DialogoPainel extends StatefulWidget {
  const DialogoPainel({
    required this.falas,
    required this.jogador,
    required this.aoTerminar,
    this.aoPular,
    super.key,
  }) : assert(falas.length > 0, 'A conversa não pode ser vazia.');

  final List<Fala> falas;
  final Personagem jogador;
  final VoidCallback aoTerminar;
  final VoidCallback? aoPular;

  @override
  State<DialogoPainel> createState() => _DialogoPainelState();
}

class _DialogoPainelState extends State<DialogoPainel> {
  final _rolagem = ScrollController();
  var _indice = 0;
  var _encerrado = false;

  /// Ativo enquanto os toques são ignorados.
  Timer? _espera;

  static const _tempoDeEspera = Duration(milliseconds: 300);

  bool get _ignorarToque => _encerrado || (_espera?.isActive ?? false);

  @override
  void initState() {
    super.initState();
    _esperar();
  }

  @override
  void didUpdateWidget(DialogoPainel antigo) {
    super.didUpdateWidget(antigo);
    if (!listEquals(antigo.falas, widget.falas)) {
      _encerrado = false;
      _irPara(0);
    }
  }

  @override
  void dispose() {
    _espera?.cancel();
    _rolagem.dispose();
    super.dispose();
  }

  void _esperar() {
    _espera?.cancel();
    _espera = Timer(_tempoDeEspera, () {});
  }

  void _irPara(int indice) {
    _indice = indice;
    if (_rolagem.hasClients) _rolagem.jumpTo(0);
    _esperar();
  }

  void _tocarNoQuadro() {
    // Ainda há texto escondido: a criança não leu até o fim.
    if (_rolagem.hasClients && _rolagem.position.extentAfter > 0.5) return;
    _avancar();
  }

  void _avancar() {
    if (_ignorarToque) return;
    if (_indice < widget.falas.length - 1) {
      setState(() => _irPara(_indice + 1));
    } else {
      _encerrado = true;
      widget.aoTerminar();
    }
  }

  void _pular() {
    if (_ignorarToque) return;
    _encerrado = true;
    widget.aoPular?.call();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final fala = widget.falas[_indice];
    final nome = fala.nomePara(widget.jogador);
    final ultima = _indice == widget.falas.length - 1;
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              // O leitor de tela usa o botão, que tem rótulo.
              excludeFromSemantics: true,
              onTap: _tocarNoQuadro,
              child: PainelJogo(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Flexible(
                      child: Scrollbar(
                        controller: _rolagem,
                        thumbVisibility: true,
                        child: SingleChildScrollView(
                          controller: _rolagem,
                          padding: const EdgeInsets.only(right: 12),
                          child: Semantics(
                            container: true,
                            liveRegion: true,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (nome.isNotEmpty)
                                  Text(
                                    nome,
                                    style: tema.textTheme.titleLarge?.copyWith(
                                      color: tema.colorScheme.primary,
                                    ),
                                  ),
                                Text(
                                  fala.textoPara(widget.jogador),
                                  style: tema.textTheme.bodyLarge,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      alignment: WrapAlignment.end,
                      children: [
                        if (widget.aoPular != null)
                          BotaoJogo(
                            texto: 'Pular',
                            icone: Icons.skip_next,
                            aoTocar: _pular,
                          ),
                        BotaoJogo(
                          texto: ultima ? 'Continuar' : 'Próximo',
                          icone: ultima ? Icons.check : Icons.arrow_forward,
                          aoTocar: _avancar,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
