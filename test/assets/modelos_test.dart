// Confere o contrato dos modelos (TODO.md) lendo os .glb, sem Blender nem GPU.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

typedef Json = Map<String, Object?>;

const _partes = ['corpo', 'cabeca', 'braco_e', 'braco_d', 'perna_e', 'perna_d'];

List<Json> _lista(Json json, String chave) =>
    ((json[chave] as List<Object?>?) ?? const []).cast<Json>();

List<double> _numeros(Object? valor) =>
    (valor! as List<Object?>).map((n) => (n! as num).toDouble()).toList();

/// Parte JSON de um glTF binário e os limites de cada nó no mundo.
class _Glb {
  _Glb(this.caminho) {
    final bytes = File(caminho).readAsBytesSync();
    tamanho = bytes.length;
    final dados = ByteData.sublistView(bytes);
    expect(dados.getUint32(0, Endian.little), 0x46546C67, reason: 'não é GLB');
    final comprimento = dados.getUint32(12, Endian.little);
    json = jsonDecode(utf8.decode(bytes.sublist(20, 20 + comprimento))) as Json;
    nos = _lista(json, 'nodes');
    malhas = _lista(json, 'meshes');
    acessores = _lista(json, 'accessors');
  }

  final String caminho;
  late final int tamanho;
  late final Json json;
  late final List<Json> nos, malhas, acessores;

  Json no(String nome) => nos.singleWhere((n) => n['name'] == nome);

  List<String> filhos(Json no) => [
    for (final i in (no['children'] as List<Object?>?) ?? const [])
      nos[i! as int]['name']! as String,
  ];

  List<Json> primitivas(Json no) => no['mesh'] == null
      ? const []
      : _lista(malhas[no['mesh']! as int], 'primitives');

  int get triangulos => nos.expand(primitivas).fold(0, (soma, p) {
    return soma + (acessores[p['indices']! as int]['count']! as int) ~/ 3;
  });

  /// Posição do nó no mundo (os modelos não têm rotação nem escala).
  List<double> posicao(Json no) {
    final indice = nos.indexOf(no);
    final pai = nos
        .where(
          (n) => (n['children'] as List<Object?>?)?.contains(indice) ?? false,
        )
        .firstOrNull;
    final base = pai == null ? [0.0, 0.0, 0.0] : posicao(pai);
    final local = no['translation'] == null
        ? [0.0, 0.0, 0.0]
        : _numeros(no['translation']);
    return [for (var i = 0; i < 3; i++) base[i] + local[i]];
  }

  /// Caixa envolvente (mínimos, máximos) dos nós dados, no mundo.
  (List<double>, List<double>) limites(Iterable<Json> escolhidos) {
    final menor = List.filled(3, double.infinity);
    final maior = List.filled(3, double.negativeInfinity);
    for (final n in escolhidos) {
      final origem = posicao(n);
      for (final p in primitivas(n)) {
        final atributos = p['attributes']! as Json;
        final acessor = acessores[atributos['POSITION']! as int];
        final a = _numeros(acessor['min']), b = _numeros(acessor['max']);
        for (var i = 0; i < 3; i++) {
          menor[i] = min(menor[i], origem[i] + a[i]);
          maior[i] = max(maior[i], origem[i] + b[i]);
        }
      }
    }
    return (menor, maior);
  }
}

void _conferirComum(_Glb glb, {required int triangulos, required int bytes}) {
  expect(glb.tamanho, lessThanOrEqualTo(bytes));
  expect(glb.triangulos, lessThanOrEqualTo(triangulos));
  for (final proibido in ['images', 'textures', 'cameras', 'skins']) {
    expect(glb.json[proibido], isNull, reason: proibido);
  }
  expect(glb.json['animations'], isNull);
  expect(glb.json['extensionsUsed'].toString(), isNot(contains('lights')));
  for (final material in _lista(glb.json, 'materials')) {
    expect(material['doubleSided'], isNot(true), reason: '${material['name']}');
  }
  for (final no in glb.nos) {
    expect(no['rotation'], isNull, reason: '${no['name']}');
    expect(no['scale'], isNull, reason: '${no['name']}');
  }
}

void main() {
  const alturas = {'elara': 1.50, 'lira': 1.45, 'kael': 1.60, 'thalion': 1.80};

  for (final MapEntry(key: nome, value: altura) in alturas.entries) {
    test('personagem $nome segue o contrato', () {
      final glb = _Glb('assets/modelos/personagens/$nome.glb');
      _conferirComum(glb, triangulos: 5000, bytes: 300 * 1024);

      final raiz = glb.no('raiz');
      expect(glb.filhos(raiz), unorderedEquals(_partes));
      expect(glb.posicao(raiz), [0, 0, 0]);
      expect(glb.filhos(glb.no('cabeca')), ['rosto']);
      for (final no in glb.nos) {
        expect(glb.primitivas(no).length, lessThanOrEqualTo(2));
      }

      final (menor, maior) = glb.limites(glb.nos);
      expect(menor[1], closeTo(0, 0.001), reason: 'pés no chão');
      expect(maior[1], closeTo(altura, 0.001));

      // Frente em +Z (o rosto) e lado esquerdo em +X.
      final (rosto, _) = glb.limites([glb.no('rosto')]);
      expect(rosto[2], greaterThan(glb.posicao(glb.no('cabeca'))[2] + 0.1));
      expect(glb.posicao(glb.no('braco_e'))[0], greaterThan(0));
      expect(glb.posicao(glb.no('braco_d'))[0], lessThan(0));
      expect(glb.posicao(glb.no('perna_e'))[0], greaterThan(0));
      expect(glb.posicao(glb.no('perna_d'))[0], lessThan(0));

      // Origem de cada membro na articulação: a malha fica quase toda abaixo.
      for (final membro in ['braco_e', 'braco_d', 'perna_e', 'perna_d']) {
        final (_, topo) = glb.limites([glb.no(membro)]);
        expect(topo[1], closeTo(glb.posicao(glb.no(membro))[1], 0.05));
      }
    });
  }

  test('cenário da Academia segue o contrato', () {
    final glb = _Glb('assets/modelos/cenarios/f01_academia.glb');
    _conferirComum(glb, triangulos: 20000, bytes: 1536 * 1024);

    final materiais = _lista(glb.json, 'materials');
    expect(materiais.length, lessThanOrEqualTo(10));
    final usados = [
      for (final no in glb.nos)
        for (final p in glb.primitivas(no)) p['material']! as int,
    ];
    expect(usados, unorderedEquals(List.generate(materiais.length, (i) => i)));
    expect(
      glb.malhas.every((m) => _lista(m, 'primitives').length == 1),
      isTrue,
    );

    final (menor, maior) = glb.limites(glb.nos);
    expect(menor[0], closeTo(-8.3, 0.001));
    expect(maior[0], closeTo(8.3, 0.001));
    expect(menor[1], closeTo(0, 0.001));
    expect(maior[1], closeTo(5, 0.001), reason: 'paredes de 5 m');
    expect(menor[2], closeTo(-12.3, 0.001), reason: 'parede do fundo');
    expect(maior[2], closeTo(12, 0.001), reason: 'sem parede na frente');
  });
}
