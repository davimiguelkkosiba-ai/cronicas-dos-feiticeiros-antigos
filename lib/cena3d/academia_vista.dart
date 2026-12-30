/// Janela 3D da Academia. Só desenha; não decide nada.
library;

import 'dart:async';

import 'package:flutter_scene/scene.dart';
import 'package:material_ui/material_ui.dart';

import '../dominio/mundo_academia.dart';
import '../telas/tema.dart';
import 'academia_cena.dart';

/// Mostra o [mundo] em 3D, com carregamento e falha em texto.
class AcademiaVista extends StatefulWidget {
  const AcademiaVista({
    required this.mundo,
    required this.ativa,
    required this.aoTique,
    super.key,
  });

  final MundoAcademia mundo;

  /// Falso para parar de redesenhar (pausa, desafio, atributos).
  final bool ativa;

  /// Chamado a cada quadro, em segundos, antes de o mundo ser desenhado.
  final ValueChanged<double> aoTique;

  @override
  State<AcademiaVista> createState() => _AcademiaVistaState();
}

class _AcademiaVistaState extends State<AcademiaVista> {
  AcademiaCena? _cena;
  bool _falhou = false;

  @override
  void initState() {
    super.initState();
    unawaited(_carregar());
  }

  @override
  void dispose() {
    _cena?.liberar();
    super.dispose();
  }

  Future<void> _carregar() async {
    try {
      final cena = await AcademiaCena.carregar();
      if (!mounted) return cena.liberar();
      setState(() => _cena = cena);
    } catch (erro, pilha) {
      debugPrint('Falha ao iniciar o 3D: $erro');
      debugPrintStack(stackTrace: pilha, maxFrames: 8);
      if (mounted) setState(() => _falhou = true);
    }
  }

  void _tentarDeNovo() {
    setState(() => _falhou = false);
    unawaited(_carregar());
  }

  void _aoQuadro(Duration decorrido, double dt) {
    widget.aoTique(dt);
    // O aviso acima pode ter tirado esta vista da tela.
    if (mounted) _cena?.sincronizar(widget.mundo, dt);
  }

  @override
  Widget build(BuildContext context) {
    final cena = _cena;
    if (cena == null) {
      return ColoredBox(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: _falhou
                ? _Aviso(aoTentarDeNovo: _tentarDeNovo)
                : const Text(
                    'Carregando a Academia…',
                    textAlign: TextAlign.center,
                  ),
          ),
        ),
      );
    }
    // Parada não há quadros: atualiza aqui o que mudou no mundo.
    cena.sincronizar(widget.mundo, 0);
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SceneView(
        cena.cena,
        camera: cena.camera,
        autoTick: widget.ativa,
        onTick: _aoQuadro,
      ),
    );
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso({required this.aoTentarDeNovo});

  final VoidCallback aoTentarDeNovo;

  @override
  Widget build(BuildContext context) {
    return PainelJogo(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Não foi possível mostrar a Academia neste aparelho.',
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
    );
  }
}
