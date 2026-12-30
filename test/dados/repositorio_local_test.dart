import 'dart:convert';

import 'package:cronicas_dos_feiticeiros/dados/repositorio_local.dart';
import 'package:cronicas_dos_feiticeiros/dominio/personagem.dart';
import 'package:cronicas_dos_feiticeiros/dominio/progresso.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../apoio/exemplos.dart';
import '../apoio/sorteio.dart';

/// Preferências em memória, só com o que o repositório usa.
class _Preferencias implements SharedPreferencesAsync {
  final valores = <String, Object>{};

  /// Atraso de cada gravação, na ordem das chamadas.
  final atrasos = <Duration>[];

  /// Gravações que ainda vão falhar.
  final falhas = <Exception>[];

  @override
  Future<String?> getString(String key) async => valores[key] as String?;

  @override
  Future<void> setString(String key, String value) async {
    if (falhas.isNotEmpty) throw falhas.removeAt(0);
    if (atrasos.isNotEmpty) await Future<void>.delayed(atrasos.removeAt(0));
    valores[key] = value;
  }

  @override
  Future<void> remove(String key) async => valores.remove(key);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Preferencias preferencias;
  late RepositorioLocal repositorio;

  final primeiro = Progresso.novo(Personagem.elara);
  final segundo = primeiro.terminarChegada();
  final terceiro = segundo.conhecer(Personagem.lira);

  setUp(() {
    preferencias = _Preferencias();
    repositorio = RepositorioLocal(
      perguntasDeExemplo,
      preferencias: preferencias,
    );
  });

  Future<Map<String, Object?>?> lido() async =>
      (await repositorio.ler())?.toJson();

  test('jogo apagado não volta quando a principal se corrompe', () async {
    await repositorio.gravar(primeiro);
    await repositorio.gravar(segundo);

    await repositorio.apagar();
    await repositorio.gravar(Progresso.novo(Personagem.kael));
    preferencias.valores['progresso'] = 'lixo';

    expect(await repositorio.ler(), isNull);
  });

  test('sem jogo salvo, devolve nulo', () async {
    expect(await repositorio.ler(), isNull);
  });

  test('grava e lê, inclusive no meio de um desafio', () async {
    final desafio = terceiro
        .conhecer(Personagem.kael)
        .iniciarDesafio(perguntasDeExemplo, SorteioFixo(1))
        .passarTempo(const Duration(seconds: 25));

    await repositorio.gravar(desafio);

    expect(await lido(), desafio.toJson());
  });

  test('guarda a cópia anterior antes de sobrescrever', () async {
    await repositorio.gravar(primeiro);
    expect(preferencias.valores.keys, ['progresso']);

    await repositorio.gravar(segundo);

    expect(
      preferencias.valores['progresso_anterior'],
      jsonEncode(primeiro.toJson()),
    );
  });

  for (final (caso, estrago) in <(String, Object)>[
    ('texto cortado', '{"versao": 1,'),
    ('não é um objeto', '[1]'),
    ('versão desconhecida', '{"versao": 99}'),
    ('outro tipo', 7),
  ]) {
    test('principal corrompida ($caso) usa a anterior', () async {
      await repositorio.gravar(primeiro);
      await repositorio.gravar(segundo);
      preferencias.valores['progresso'] = estrago;

      expect(await lido(), primeiro.toJson());
    });
  }

  test('gravar sobre uma principal corrompida preserva a anterior', () async {
    await repositorio.gravar(primeiro);
    await repositorio.gravar(segundo);
    preferencias.valores['progresso'] = 'lixo';

    await repositorio.gravar(terceiro);

    expect(
      preferencias.valores['progresso_anterior'],
      jsonEncode(primeiro.toJson()),
    );
    expect(await lido(), terceiro.toJson());
  });

  test('as duas cópias corrompidas dão nulo', () async {
    preferencias.valores['progresso'] = 'lixo';
    preferencias.valores['progresso_anterior'] = '{}';

    expect(await repositorio.ler(), isNull);
  });

  test('grava na ordem das chamadas, mesmo com a primeira lenta', () async {
    preferencias.atrasos.add(const Duration(milliseconds: 30));

    final gravacoes = [
      repositorio.gravar(primeiro),
      repositorio.gravar(segundo),
    ];
    // Ler sem esperar também respeita a fila.
    expect(await lido(), segundo.toJson());
    await Future.wait(gravacoes);

    expect(
      preferencias.valores['progresso_anterior'],
      jsonEncode(primeiro.toJson()),
    );
  });

  test('uma falha chega a quem chamou e não trava a fila', () async {
    preferencias.falhas.add(Exception('disco cheio'));

    final falha = repositorio.gravar(primeiro);
    final seguinte = repositorio.gravar(segundo);

    await expectLater(falha, throwsException);
    await seguinte;
    expect(await lido(), segundo.toJson());
  });

  test('apagar remove as duas cópias', () async {
    await repositorio.gravar(primeiro);
    await repositorio.gravar(segundo);

    await repositorio.apagar();

    expect(preferencias.valores, isEmpty);
    expect(await repositorio.ler(), isNull);
  });
}
