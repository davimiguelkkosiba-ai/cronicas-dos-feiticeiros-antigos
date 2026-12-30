/// Apoio aos testes de fluxo: cena falsa (o PC não tem GPU) e conteúdo real.
library;

import 'dart:io';

import 'package:cronicas_dos_feiticeiros/dominio/mundo_academia.dart';
import 'package:cronicas_dos_feiticeiros/dominio/pergunta.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// O banco de perguntas que vai no aplicativo.
final List<Pergunta> perguntasReais = lerPerguntas(
  File('assets/dados/perguntas/fase_01.json').readAsStringSync(),
);

/// Lê os arquivos do projeto direto do disco.
class PacoteDoDisco extends CachingAssetBundle {
  /// Ligue para simular um conteúdo que não abre.
  bool falhar = false;

  @override
  Future<ByteData> load(String key) async {
    if (falhar) throw Exception('Falha simulada no conteúdo.');
    return ByteData.sublistView(File(key).readAsBytesSync());
  }
}

/// Faz o papel da janela 3D e guarda o que a tela lhe passou.
class CenaFalsa {
  MundoAcademia? mundo;
  var ativa = false;
  ValueChanged<double>? aoTique;

  /// Quantas vezes a tela criou a vista de novo.
  var criacoes = 0;

  Widget construir(
    MundoAcademia mundo, {
    required bool ativa,
    required ValueChanged<double> aoTique,
  }) {
    this.mundo = mundo;
    this.ativa = ativa;
    this.aoTique = aoTique;
    criacoes++;
    return const Center(child: Text('cena'));
  }
}
