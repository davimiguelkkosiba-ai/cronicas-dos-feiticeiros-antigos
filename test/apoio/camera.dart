/// Onde um ponto do salão aparece na tela, com a câmera do jogo.
library;

import 'dart:math';

import 'package:cronicas_dos_feiticeiros/dominio/mundo_academia.dart';
import 'package:flutter/painting.dart';

/// Altura de cada modelo, em metros.
const alturas = {
  Figura.elara: 1.5,
  Figura.lira: 1.45,
  Figura.kael: 1.6,
  Figura.thalion: 1.8,
};

/// Retângulo que a [figura] ocupa em uma [tela], com a câmera em perspectiva de
/// 45 graus na vertical (o padrão do `flutter_scene`).
Rect naTela(MundoAcademia mundo, Figura figura, Size tela) {
  final estado = mundo.figuras[figura]!;
  final pes = _projetar(mundo, estado.x, 0, estado.z, tela);
  final alto = _projetar(mundo, estado.x, alturas[figura]!, estado.z, tela);
  // Meia largura do boneco: 0,35 m.
  final lado = _projetar(mundo, estado.x + 0.35, 0, estado.z, tela);
  final meia = (lado.dx - pes.dx).abs();
  return Rect.fromLTRB(pes.dx - meia, alto.dy, pes.dx + meia, pes.dy);
}

Offset _projetar(MundoAcademia mundo, double x, double y, double z, Size tela) {
  final olho = mundo.olho;
  final alvo = mundo.alvo;
  final (fx, fy, fz) = _unitario(
    alvo.x - olho.x,
    alvo.y - olho.y,
    alvo.z - olho.z,
  );
  // Direita = frente x (0, 1, 0); cima = direita x frente.
  final (rx, ry, rz) = _unitario(-fz, 0, fx);
  final (ux, uy, uz) = (
    ry * fz - rz * fy,
    rz * fx - rx * fz,
    rx * fy - ry * fx,
  );
  final (dx, dy, dz) = (x - olho.x, y - olho.y, z - olho.z);
  final fundo = dx * fx + dy * fy + dz * fz;
  final meiaAltura = fundo * tan(pi / 8);
  final direita = (dx * rx + dy * ry + dz * rz) / meiaAltura;
  final cima = (dx * ux + dy * uy + dz * uz) / meiaAltura;
  return Offset(
    tela.width / 2 + direita * tela.height / 2,
    tela.height / 2 - cima * tela.height / 2,
  );
}

(double, double, double) _unitario(double x, double y, double z) {
  final n = sqrt(x * x + y * y + z * z);
  return (x / n, y / n, z / n);
}
