/// Movimento, colisão e câmera no salão da Academia (Fase 1).
///
/// Medidas em metros. `x` positivo à direita, `z` positivo na direção da câmera
/// e chão em `y = 0`. Ângulo `direcao = atan2(dx, dz)`: 0 olha para +Z.
library;

import 'dart:collection';
import 'dart:math';

import 'personagem.dart';

/// Quem aparece no salão.
enum Figura { elara, lira, kael, thalion }

/// Onde uma figura está. Cada mudança gera um objeto novo: leia de novo em
/// [MundoAcademia.figuras] a cada quadro.
class EstadoFigura {
  const EstadoFigura({
    required this.x,
    required this.z,
    required this.direcao,
    this.andando = false,
  });

  final double x;
  final double z;

  /// Para onde a figura olha, em radianos.
  final double direcao;

  /// Se saiu do lugar no último [MundoAcademia.avancar].
  final bool andando;
}

/// Um ponto do salão, com altura `y`.
typedef _Ponto = ({double x, double y, double z});

/// Estado do salão: o único objeto mutável do domínio.
class MundoAcademia {
  MundoAcademia(this.jogador) {
    _estados[figuraDoJogador] = const EstadoFigura(
      x: 0,
      z: 9,
      direcao: _paraOFundo,
    );
    for (final (i, colega) in _figurasDosColegas.indexed) {
      final (x, z) = _lugaresDosColegas[i];
      _estados[colega] = EstadoFigura(x: x, z: z, direcao: _paraACamera);
    }
    _estados[Figura.thalion] = const EstadoFigura(
      x: 0,
      z: -8,
      direcao: _paraACamera,
    );
  }

  static const _paraACamera = 0.0;
  static const _paraOFundo = pi;

  static const _velocidade = 3.0;
  static const _maiorPasso = 0.1; // segundos
  static const _raioDoJogador = 0.4;

  /// Colegas e Thalion têm o mesmo raio.
  static const _raioDoObstaculo = 0.5;
  static const _distanciaParaConversar = 2.0;

  /// As colunas (x = -6 e 6) ficam fora desta faixa: nem o jogador nem a câmera,
  /// que o acompanha no mesmo `x`, chegam a elas.
  static const _menorX = -5.0, _maiorX = 5.0;
  static const _menorZ = -10.5, _maiorZ = 11.0;

  static const _lugaresDosColegas = <(double, double)>[(-4, 2), (4, -1)];

  static const _duracaoDaCena = 12.0;
  // Na cena final todos ficam lado a lado, de frente para a câmera, para
  // ninguém esconder ninguém. O alvo abaixo do chão deixa as figuras na metade
  // de cima da tela, acima da caixa de fala.
  static const _lugarDoJogadorNaCena = (-0.8, -7.2);
  static const _lugaresDosColegasNaCena = <(double, double)>[
    (-2.2, -6.8),
    (2.2, -6.8),
  ];
  static const _lugarDeThalionNaCena = (0.8, -7.4);
  static const _Ponto _olhoNoComeco = (x: -2.5, y: 3.4, z: 2.5);
  static const _Ponto _olhoNoFim = (x: 0, y: 2.5, z: 1.5);
  static const _Ponto _alvoDaCena = (x: 0, y: -0.9, z: -7);

  /// Personagem escolhido.
  final Personagem jogador;

  /// Com movimento reduzido, a câmera da cena final já começa parada no fim.
  bool movimentoReduzido = false;

  final Map<Figura, EstadoFigura> _estados = {};

  /// Visão somente leitura das quatro figuras, sempre atualizada.
  late final Map<Figura, EstadoFigura> figuras = UnmodifiableMapView(_estados);

  double _entradaX = 0;
  double _entradaZ = 0;
  double _distanciaAndada = 0;

  /// Segundos de cena final; `null` enquanto se joga.
  double? _tempoDaCena;

  Figura get figuraDoJogador => Figura.values.byName(jogador.name);

  /// Metros que o jogador realmente percorreu.
  double get distanciaAndada => _distanciaAndada;

  /// Com quem dá para conversar agora; `null` se não há ninguém perto ou se a
  /// cena final começou.
  Figura? get proxima {
    if (_tempoDaCena != null) return null;
    final eu = _estados[figuraDoJogador]!;
    Figura? escolhida;
    var menor = _distanciaParaConversar;
    for (final MapEntry(key: figura, value: outro) in _estados.entries) {
      if (figura == figuraDoJogador) continue;
      final distancia = _distancia(eu.x - outro.x, eu.z - outro.z);
      if (distancia <= menor) {
        escolhida = figura;
        menor = distancia;
      }
    }
    return escolhida;
  }

  /// Direção pedida pelo joystick, cada eixo de -1 a 1. O tamanho é limitado a
  /// 1, para a diagonal não ser mais rápida. Ignorada durante a cena final.
  void definirEntrada(double dx, double dz) {
    final tamanho = _distancia(dx, dz);
    if (_tempoDaCena != null || !tamanho.isFinite) {
      _entradaX = 0;
      _entradaZ = 0;
      return;
    }
    final escala = tamanho > 1 ? 1 / tamanho : 1.0;
    _entradaX = dx * escala;
    _entradaZ = dz * escala;
  }

  /// Avança [dt] segundos (no máximo 0,1 por chamada).
  void avancar(double dt) {
    if (!(dt > 0)) return; // também descarta NaN
    final passo = min(dt, _maiorPasso);
    final cena = _tempoDaCena;
    if (cena != null) {
      _tempoDaCena = min(cena + passo, _duracaoDaCena);
      return;
    }
    _andar(passo);
  }

  /// Leva todos para os lugares da cena final e começa o passeio da câmera.
  /// Chamar de novo não reinicia a cena.
  void iniciarCenaFinal() {
    if (_tempoDaCena != null) return;
    _tempoDaCena = 0;
    _entradaX = 0;
    _entradaZ = 0;
    _colocarNaCena(figuraDoJogador, _lugarDoJogadorNaCena);
    for (final (i, colega) in _figurasDosColegas.indexed) {
      _colocarNaCena(colega, _lugaresDosColegasNaCena[i]);
    }
    _colocarNaCena(Figura.thalion, _lugarDeThalionNaCena);
  }

  /// Posição da câmera.
  ({double x, double y, double z}) get olho {
    final cena = _tempoDaCena;
    if (cena == null) {
      final eu = _estados[figuraDoJogador]!;
      return (x: eu.x, y: 4.5, z: eu.z + 6.5);
    }
    final t = movimentoReduzido ? 1.0 : cena / _duracaoDaCena;
    return (
      x: _entre(_olhoNoComeco.x, _olhoNoFim.x, t),
      y: _entre(_olhoNoComeco.y, _olhoNoFim.y, t),
      z: _entre(_olhoNoComeco.z, _olhoNoFim.z, t),
    );
  }

  /// Ponto para onde a câmera olha.
  ({double x, double y, double z}) get alvo {
    if (_tempoDaCena != null) return _alvoDaCena;
    final eu = _estados[figuraDoJogador]!;
    return (x: eu.x, y: 1.2, z: eu.z - 1);
  }

  Iterable<Figura> get _figurasDosColegas =>
      jogador.colegas.map((colega) => Figura.values.byName(colega.name));

  void _andar(double dt) {
    final antes = _estados[figuraDoJogador]!;
    final querAndar = _entradaX != 0 || _entradaZ != 0;
    if (!querAndar && !antes.andando) return;

    var x = antes.x + _entradaX * _velocidade * dt;
    var z = antes.z + _entradaZ * _velocidade * dt;

    // Empurrar para a borda do círculo faz deslizar. Uma passada basta: o maior
    // passo (0,3 m) não atravessa um obstáculo e as zonas não se sobrepõem.
    for (final (ox, oz) in _obstaculos) {
      const minimo = _raioDoObstaculo + _raioDoJogador;
      final distancia = _distancia(x - ox, z - oz);
      if (distancia < minimo) {
        x = ox + (x - ox) * minimo / distancia;
        z = oz + (z - oz) * minimo / distancia;
      }
    }
    x = x.clamp(_menorX, _maiorX);
    z = z.clamp(_menorZ, _maiorZ);

    final andado = _distancia(x - antes.x, z - antes.z);
    _distanciaAndada += andado;
    _estados[figuraDoJogador] = EstadoFigura(
      x: x,
      z: z,
      direcao: querAndar ? atan2(_entradaX, _entradaZ) : antes.direcao,
      andando: andado > 1e-6,
    );
  }

  Iterable<(double, double)> get _obstaculos sync* {
    for (final MapEntry(key: figura, value: estado) in _estados.entries) {
      if (figura != figuraDoJogador) yield (estado.x, estado.z);
    }
  }

  void _colocarNaCena(Figura figura, (double, double) lugar) {
    final (x, z) = lugar;
    _estados[figura] = EstadoFigura(x: x, z: z, direcao: _paraACamera);
  }

  static double _distancia(double dx, double dz) => sqrt(dx * dx + dz * dz);

  static double _entre(double a, double b, double t) => a + (b - a) * t;
}
