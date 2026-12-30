import 'dart:io';

import 'package:cronicas_dos_feiticeiros/dominio/personagem.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const arquivos = {
    Personagem.elara: 'elara_voss',
    Personagem.lira: 'lira_bramble',
    Personagem.kael: 'kael_morn',
  };

  for (final personagem in Personagem.values) {
    test('atributos de ${personagem.name} iguais aos do documento', () {
      final doc = File('docs/personagens/${arquivos[personagem]}.md')
          .readAsStringSync();
      for (final atributo in Atributo.values) {
        final achado = RegExp('${atributo.rotulo}: (\\d+)').firstMatch(doc);
        expect(achado, isNotNull, reason: atributo.rotulo);
        expect(
          personagem.iniciais[atributo],
          int.parse(achado!.group(1)!),
          reason: atributo.rotulo,
        );
      }
    });
  }

  test('só Vida e Mana sobem de 5 em 5', () {
    for (final atributo in Atributo.values) {
      final esperado = atributo == Atributo.vida || atributo == Atributo.mana
          ? 5
          : 1;
      expect(atributo.passo, esperado, reason: atributo.name);
      expect(atributo.descricao, isNotEmpty);
    }
  });

  test('colegas são os outros dois, na ordem do enum', () {
    expect(Personagem.elara.colegas, [Personagem.lira, Personagem.kael]);
    expect(Personagem.lira.colegas, [Personagem.elara, Personagem.kael]);
    expect(Personagem.kael.colegas, [Personagem.elara, Personagem.lira]);
  });

  test('nomes', () {
    expect(
      [for (final p in Personagem.values) p.nomeCompleto],
      ['Elara Voss', 'Lira Bramble', 'Kael Morn'],
    );
    for (final p in Personagem.values) {
      expect(p.nomeCompleto, startsWith(p.nome));
      expect(p.descricao, isNotEmpty);
    }
  });
}
