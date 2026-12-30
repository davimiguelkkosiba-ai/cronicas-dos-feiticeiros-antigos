/// Sorteio previsível para os testes.
library;

import 'dart:math';

/// Gerador congruente linear: a mesma [semente] dá sempre a mesma sequência.
/// Só para testes; o jogo usa `Random.secure()`.
class SorteioFixo implements Random {
  SorteioFixo(int semente) : _estado = semente;

  int _estado;

  @override
  int nextInt(int max) => _avancar() % max;

  @override
  double nextDouble() => _avancar() / 0x8000;

  @override
  bool nextBool() => nextInt(2) == 1;

  /// Devolve 15 bits.
  int _avancar() {
    _estado = (_estado * 1103515245 + 12345) & 0x7fffffff;
    return _estado >> 16;
  }
}
