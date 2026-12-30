/// Onde o progresso é guardado.
library;

import '../dominio/progresso.dart';

/// Save do jogo. A interface permite trocar o armazenamento (e testar sem ele).
abstract interface class RepositorioProgresso {
  /// Lê o jogo salvo. Devolve nulo se não há jogo ou se não sobrou cópia válida.
  Future<Progresso?> ler();

  /// Grava o progresso. As gravações são feitas na ordem das chamadas.
  Future<void> gravar(Progresso p);

  /// Apaga o jogo salvo.
  Future<void> apagar();
}
