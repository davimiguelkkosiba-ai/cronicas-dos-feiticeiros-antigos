import 'package:cronicas_dos_feiticeiros/dominio/regras.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('custo muda depois do 10 e depois do 20', () {
    expect(Regras.custo(1), 1);
    expect(Regras.custo(10), 1);
    expect(Regras.custo(11), 2);
    expect(Regras.custo(20), 2);
    expect(Regras.custo(21), 3);
    expect(Regras.custo(99), 3);
  });

  test('números decididos pelo responsável', () {
    expect(Regras.tempoPorPergunta, const Duration(seconds: 60));
    expect(Regras.perdaDeVelocidade, 2);
    expect(Regras.velocidadeMinima, 1);
    expect(Regras.acertosPorPonto, 2);
    expect(Regras.pontosPorFase, 2);
    expect(Regras.passoVidaMana, 5);
    expect(Regras.resetsPorJanela, 3);
    expect(Regras.janelaDeReset, const Duration(hours: 1));
    expect(Regras.acertosParaConcluir, 4);
    expect(Regras.maximoDePerguntas, 8);
    expect(Regras.dificuldadeMaxima, 3);
  });
}
