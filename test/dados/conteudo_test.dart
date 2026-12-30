import 'dart:convert';

import 'package:cronicas_dos_feiticeiros/dados/conteudo.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apoio/exemplos.dart';

/// Pacote com o conteúdo de [textos], por caminho.
class _Pacote extends CachingAssetBundle {
  _Pacote(this.textos);

  final Map<String, String> textos;

  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(utf8.encode(textos[key]!));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('lê os JSON reais declarados no app', () async {
    final conteudo = await Conteudo.carregar(rootBundle);

    expect(conteudo.perguntas, hasLength(24));
    expect(conteudo.roteiro.chegada, isNotEmpty);
    expect(conteudo.roteiro.dicas, hasLength(5));
  });

  test('roteiro que não é objeto é recusado', () async {
    final pacote = _Pacote({
      'assets/dados/perguntas/fase_01.json': jsonEncode([
        perguntaDeExemploJson(0),
      ]),
      'assets/dados/roteiro/fase_01.json': '[]',
    });

    await expectLater(Conteudo.carregar(pacote), throwsFormatException);
  });
}
