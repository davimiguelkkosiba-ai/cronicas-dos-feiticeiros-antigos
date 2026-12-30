/// Cores, letras e peças visuais usadas por todas as telas do jogo.
library;

import 'package:material_ui/material_ui.dart';

const _noite = Color(0xFF1A0F36);
const _roxo = Color(0xFF2E1B5B);
const _dourado = Color(0xFFFFD166);
const _tinta = Color(0xFF231045);

/// Tema do jogo: fundo escuro, texto claro e grande, destaque dourado.
ThemeData temaDoJogo() {
  final cores =
      ColorScheme.fromSeed(
        seedColor: const Color(0xFF6A3FB5),
        brightness: Brightness.dark,
      ).copyWith(
        primary: _dourado,
        onPrimary: _tinta,
        surface: _roxo,
        onSurface: Colors.white,
      );
  return ThemeData(
    colorScheme: cores,
    scaffoldBackgroundColor: _noite,
    textTheme: const TextTheme(
      headlineMedium: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
      titleLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      bodyLarge: TextStyle(fontSize: 20, height: 1.35),
      bodyMedium: TextStyle(fontSize: 18, height: 1.35),
      labelLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    ),
    filledButtonTheme: const FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(64, 56)),
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      ),
    ),
  );
}

/// Botão grande do jogo, com texto e ícone. Sem [aoTocar] fica desligado.
class BotaoJogo extends StatelessWidget {
  const BotaoJogo({
    required this.texto,
    required this.aoTocar,
    this.icone,
    super.key,
  });

  final String texto;
  final IconData? icone;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: aoTocar,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icone != null) ...[
            Icon(icone, size: 28),
            const SizedBox(width: 8),
          ],
          Flexible(child: Text(texto, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}

/// Quadro com borda dourada onde ficam textos e botões.
class PainelJogo extends StatelessWidget {
  const PainelJogo({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        side: BorderSide(color: _dourado, width: 2),
      ),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }
}
