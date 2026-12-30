// Posição, frente e passada das figuras e câmera. Nós sem malha não usam GPU.
import 'package:cronicas_dos_feiticeiros/cena3d/academia_cena.dart';
import 'package:cronicas_dos_feiticeiros/dominio/mundo_academia.dart';
import 'package:cronicas_dos_feiticeiros/dominio/personagem.dart';
import 'package:flutter_scene/scene.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_math/vector_math.dart' as vm;

const _membros = ['perna_e', 'perna_d', 'braco_e', 'braco_d'];

/// Árvore como a dos `.glb`: `raiz` com os membros a 1 m do chão.
Node _modelo() {
  final raiz = Node(name: 'raiz');
  for (final nome in _membros) {
    raiz.add(
      Node(name: nome, localTransform: vm.Matrix4.translationValues(0, 1, 0)),
    );
  }
  return Node()..add(raiz);
}

/// Onde a ponta de um membro (1 m abaixo da articulação) está.
vm.Vector3 _ponta(Boneco boneco, String nome) => boneco.no
    .getChildByName(nome)!
    .localTransform
    .transform3(vm.Vector3(0, -1, 0));

const _andando = EstadoFigura(x: 0, z: 0, direcao: 0, andando: true);
const _parado = EstadoFigura(x: 0, z: 0, direcao: 0);

void main() {
  test('leva a figura ao lugar e vira a frente para a direção', () {
    final boneco = Boneco(_modelo());
    boneco.atualizar(
      const EstadoFigura(x: 2, z: -3, direcao: 1.5707963267948966),
      0,
    );

    final frente = boneco.no.localTransform.transform3(vm.Vector3(0, 0, 1));
    expect(frente.x, closeTo(3, 1e-6), reason: 'olhando para +X');
    expect(frente.y, closeTo(0, 1e-6));
    expect(frente.z, closeTo(-3, 1e-6));
  });

  test('pernas e braços balançam ao andar, cruzados, sem sair do lugar', () {
    final boneco = Boneco(_modelo());
    boneco.atualizar(_andando, 0.1);

    final perna = _ponta(boneco, 'perna_e').z;
    expect(perna.abs(), greaterThan(0.1));
    expect(_ponta(boneco, 'perna_d').z, closeTo(-perna, 1e-6));
    expect(_ponta(boneco, 'braco_e').z, closeTo(-perna, 1e-6));
    expect(_ponta(boneco, 'braco_d').z, closeTo(perna, 1e-6));
    final ombro = boneco.no.getChildByName('braco_e')!.localTransform;
    expect(ombro.getTranslation(), vm.Vector3(0, 1, 0));
  });

  test('parado, volta à pose de repouso', () {
    final boneco = Boneco(_modelo());
    boneco.atualizar(_andando, 0.1);
    for (var i = 0; i < 10; i++) {
      boneco.atualizar(_parado, 0.1);
    }

    for (final nome in _membros) {
      expect(_ponta(boneco, nome).z, closeTo(0, 1e-6), reason: nome);
      expect(_ponta(boneco, nome).y, closeTo(0, 1e-6), reason: nome);
    }
  });

  test('modelo sem um membro é recusado', () {
    expect(() => Boneco(Node(name: 'raiz')), throwsStateError);
  });

  test('a câmera copia o olho e o alvo do mundo', () {
    final mundo = MundoAcademia(Personagem.elara);
    final camera = PerspectiveCamera();
    final posicao = camera.position;
    apontarCamera(camera, mundo);

    expect(camera.position, same(posicao), reason: 'sem objeto novo');
    expect(
      camera.position,
      vm.Vector3(mundo.olho.x, mundo.olho.y, mundo.olho.z),
    );
    expect(camera.target, vm.Vector3(mundo.alvo.x, mundo.alvo.y, mundo.alvo.z));
  });
}
