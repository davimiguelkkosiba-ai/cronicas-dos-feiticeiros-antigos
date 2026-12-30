import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_scene/scene.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vector_math/vector_math.dart' as vm;

/// Cena mínima que prova que o pipeline 3D funciona no aparelho.
/// Será substituída pela Fase 1 (A Chegada à Academia).
class SmokeScene extends StatefulWidget {
  const SmokeScene({super.key});

  @override
  State<SmokeScene> createState() => _SmokeSceneState();
}

class _SmokeSceneState extends State<SmokeScene> {
  late final Scene _scene;
  late final Node _cube;
  bool _ready = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      // Geometria e materiais só podem ser criados depois dos shaders.
      await Scene.initializeStaticResources();
      final material = PhysicallyBasedMaterial()
        ..baseColorFactor = const Color(0xFF7E57C2).toLinearRgba();
      _cube = Node(
        mesh: Mesh(CuboidGeometry(vm.Vector3(1.5, 1.5, 1.5)), material),
      );
      _scene = Scene()..add(_cube);
      if (mounted) setState(() => _ready = true);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF12101F),
      body: Stack(
        children: [
          if (_ready)
            Positioned.fill(
              child: SceneView(
                _scene,
                camera: PerspectiveCamera(position: vm.Vector3(3.5, 3, 7)),
                onTick: (elapsed, _) {
                  final seconds = elapsed.inMicroseconds / 1e6;
                  _cube.rotation = vm.Quaternion.axisAngle(
                    vm.Vector3(0, 1, 0),
                    seconds % (2 * math.pi),
                  );
                },
              ),
            ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 32,
            child: Text(
              _error != null
                  ? 'Falha ao iniciar o 3D: $_error'
                  : _ready
                  ? 'Crônicas dos Feiticeiros Antigos'
                  : 'Carregando…',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
          ),
        ],
      ),
    );
  }
}
