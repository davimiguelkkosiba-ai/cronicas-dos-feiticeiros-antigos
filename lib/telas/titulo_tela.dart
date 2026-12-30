/// Primeira tela: nome do jogo, continuar e novo jogo.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'tema.dart';

/// Tela de título. Com jogo salvo ([temJogo]), pede confirmação antes de chamar
/// [aoNovoJogo], porque o jogo salvo será apagado.
class TituloTela extends StatelessWidget {
  const TituloTela({
    required this.temJogo,
    required this.aoContinuar,
    required this.aoNovoJogo,
    super.key,
  });

  final bool temJogo;
  final VoidCallback aoContinuar;
  final VoidCallback aoNovoJogo;

  Future<void> _confirmarNovoJogo(BuildContext context) async {
    final apagar = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        scrollable: true,
        title: const Text('Começar um novo jogo?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('O jogo salvo será apagado e não dá para recuperar.'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                BotaoJogo(
                  texto: 'Voltar',
                  icone: Icons.arrow_back,
                  aoTocar: () => Navigator.of(dialogo).pop(false),
                ),
                // Sem fundo, para não competir com "Voltar".
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(dialogo).colorScheme.onSurface,
                    minimumSize: const Size(64, 48),
                  ),
                  icon: const Icon(Icons.delete_forever),
                  label: const Text('Apagar e começar'),
                  onPressed: () => Navigator.of(dialogo).pop(true),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (apagar == true && context.mounted) aoNovoJogo();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.auto_stories,
                  size: 64,
                  color: tema.colorScheme.primary,
                ),
                const SizedBox(height: 8),
                Semantics(
                  header: true,
                  child: Text(
                    'Crônicas dos Feiticeiros Antigos',
                    textAlign: TextAlign.center,
                    style: tema.textTheme.headlineMedium,
                  ),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  alignment: WrapAlignment.center,
                  children: [
                    if (temJogo)
                      BotaoJogo(
                        texto: 'Continuar',
                        icone: Icons.play_arrow,
                        aoTocar: aoContinuar,
                      ),
                    BotaoJogo(
                      texto: 'Novo jogo',
                      icone: Icons.auto_awesome,
                      aoTocar: temJogo
                          ? () => unawaited(_confirmarNovoJogo(context))
                          : aoNovoJogo,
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
