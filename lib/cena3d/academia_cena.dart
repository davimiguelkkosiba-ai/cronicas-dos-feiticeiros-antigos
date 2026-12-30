/// Grafo 3D da Academia. Só desenha o que o [MundoAcademia] diz: nenhuma regra
/// de jogo aqui. Apenas [AcademiaCena] precisa de GPU.
library;

import 'dart:math' as math;

import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

import '../dominio/mundo_academia.dart';

// Os caminhos são literais: o build rastreia as chamadas de `loadScene`.
const _cenario = 'assets/modelos/cenarios/f01_academia.glb';
const _elara = 'assets/modelos/personagens/elara.glb';
const _lira = 'assets/modelos/personagens/lira.glb';
const _kael = 'assets/modelos/personagens/kael.glb';
const _thalion = 'assets/modelos/personagens/thalion.glb';

/// Uma figura do salão: põe o modelo no lugar e balança braços e pernas.
class Boneco {
  Boneco(Node modelo) {
    // O nó de fora recebe a posição, sem mexer no que o importador montou.
    no.add(modelo);
    _membros = [
      _Membro(modelo, 'perna_e', 1),
      _Membro(modelo, 'perna_d', -1),
      _Membro(modelo, 'braco_e', -1),
      _Membro(modelo, 'braco_d', 1),
    ];
  }

  static const _anguloMaximo = 0.6; // radianos
  static const _ritmo = 9.0; // radianos de passada por segundo
  static const _suavidade = 6.0; // quanto o balanço entra ou sai por segundo

  /// Nó a colocar na cena.
  final Node no = Node();

  late final List<_Membro> _membros;
  EstadoFigura? _estado;
  double _fase = 0;
  double _forca = 0;
  double _angulo = 0;

  /// Copia o [estado] para os nós, avançando a passada em [dt] segundos.
  void atualizar(EstadoFigura estado, double dt) {
    // O mundo cria um objeto novo a cada mudança: igual é porque não mudou.
    if (!identical(estado, _estado)) {
      _estado = estado;
      no.mutateLocalTransform(
        (matriz) => matriz
          ..setIdentity()
          ..setTranslationRaw(estado.x, 0, estado.z)
          // A frente do modelo é +Z, o zero de `direcao`.
          ..rotateY(estado.direcao),
      );
    }
    _balancar(estado.andando, dt);
  }

  void _balancar(bool andando, double dt) {
    final passo = _suavidade * dt;
    _forca = andando
        ? math.min(1, _forca + passo)
        : math.max(0, _forca - passo);
    _fase = _forca == 0 ? 0 : (_fase + _ritmo * dt) % (2 * math.pi);
    final angulo = math.sin(_fase) * _anguloMaximo * _forca;
    if (angulo == _angulo) return;
    _angulo = angulo;
    for (final membro in _membros) {
      membro.girar(angulo);
    }
  }
}

/// Braço ou perna: gira em torno da articulação, a origem do nó.
class _Membro {
  factory _Membro(Node modelo, String nome, double sentido) {
    final no = modelo.getChildByName(nome);
    if (no == null) throw StateError('modelo sem o nó $nome');
    return _Membro._(no, no.localTransform.clone(), sentido);
  }

  _Membro._(this.no, this.repouso, this.sentido);

  final Node no;
  final vm.Matrix4 repouso;
  final double sentido;

  void girar(double angulo) {
    no.mutateLocalTransform(
      (matriz) => matriz
        ..setFrom(repouso)
        ..rotateX(angulo * sentido),
    );
  }
}

/// Leva a [camera] para o olho e o alvo do [mundo], sem criar objetos.
void apontarCamera(PerspectiveCamera camera, MundoAcademia mundo) {
  final olho = mundo.olho;
  final alvo = mundo.alvo;
  camera.position.setValues(olho.x, olho.y, olho.z);
  camera.target.setValues(alvo.x, alvo.y, alvo.z);
}

/// Cena carregada: salão, as quatro figuras, a luz e a câmera.
class AcademiaCena {
  AcademiaCena._(Node cenario, this._bonecos) {
    cena.add(cenario);
    for (final boneco in _bonecos.values) {
      cena.add(boneco.no);
    }
    // Sem sombra em tempo real: pesa em celular modesto.
    cena.directionalLight = DirectionalLight(
      direction: vm.Vector3(-0.3, -1, -0.5),
      intensity: 2,
    );
  }

  /// Liga o motor 3D e lê os modelos. Falha em aparelho sem Flutter GPU.
  static Future<AcademiaCena> carregar() async {
    // Geometria e materiais só podem ser criados depois dos shaders.
    await Scene.initializeStaticResources();
    try {
      final modelos = await Future.wait([
        loadScene(_cenario),
        loadScene(_elara),
        loadScene(_lira),
        loadScene(_kael),
        loadScene(_thalion),
      ]);
      return AcademiaCena._(modelos[0], {
        Figura.elara: Boneco(modelos[1]),
        Figura.lira: Boneco(modelos[2]),
        Figura.kael: Boneco(modelos[3]),
        Figura.thalion: Boneco(modelos[4]),
      });
    } catch (_) {
      _soltarModelos();
      rethrow;
    }
  }

  final Scene cena = Scene();
  final PerspectiveCamera camera = PerspectiveCamera(fovFar: 60);
  final Map<Figura, Boneco> _bonecos;

  /// Copia o [mundo] para a cena; [dt] em segundos anima a passada.
  void sincronizar(MundoAcademia mundo, double dt) {
    for (final MapEntry(key: figura, value: boneco) in _bonecos.entries) {
      boneco.atualizar(mundo.figuras[figura]!, dt);
    }
    apontarCamera(camera, mundo);
  }

  /// Libera a cena e os modelos. Não use o objeto depois.
  void liberar() {
    cena
      ..removeAll()
      ..dispose();
    _soltarModelos();
  }

  static void _soltarModelos() {
    for (final caminho in [_cenario, _elara, _lira, _kael, _thalion]) {
      releaseScene(caminho).ignore();
    }
  }
}
