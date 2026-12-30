import 'package:cronicas_dos_feiticeiros/dados/conteudo.dart';
import 'package:cronicas_dos_feiticeiros/dominio/personagem.dart';
import 'package:cronicas_dos_feiticeiros/dominio/progresso.dart';
import 'package:cronicas_dos_feiticeiros/telas/jogo_controle.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apoio/exemplos.dart';
import '../apoio/repositorio_memoria.dart';

void main() {
  late RepositorioMemoria repositorio;
  late JogoControle controle;
  late int avisos;

  JogoControle criar() => JogoControle(
    repositorio: repositorio,
    conteudo: Conteudo(
      perguntas: perguntasDeExemplo,
      roteiro: roteiroDeExemplo,
    ),
  )..addListener(() => avisos++);

  setUp(() {
    repositorio = RepositorioMemoria();
    avisos = 0;
    controle = criar();
  });

  test('carrega o jogo salvo e avisa', () async {
    repositorio.salvo = Progresso.novo(Personagem.kael);

    await controle.carregar();

    expect(controle.progresso, same(repositorio.salvo));
    expect(avisos, 1);
  });

  test('falha ao ler abre sem progresso', () async {
    repositorio.falhar = true;

    await controle.carregar();

    expect(controle.progresso, isNull);
    expect(avisos, 1);
  });

  test('descartado durante a leitura não quebra', () async {
    final leitura = controle.carregar();
    controle.dispose();

    await expectLater(leitura, completes);
  });

  test('novo jogo salva o personagem escolhido', () async {
    await controle.novoJogo(Personagem.lira);

    expect(controle.progresso!.ficha.personagem, Personagem.lira);
    expect(repositorio.salvo, same(controle.progresso));
    expect(avisos, 1);
  });

  test('novo jogo chamado duas vezes vale o último', () async {
    await Future.wait([
      controle.novoJogo(Personagem.elara),
      controle.novoJogo(Personagem.kael),
    ]);

    expect(controle.progresso!.ficha.personagem, Personagem.kael);
    expect(repositorio.salvo!.ficha.personagem, Personagem.kael);
  });

  test('novo jogo apaga o anterior antes de gravar', () async {
    repositorio.salvo = Progresso.novo(Personagem.elara);
    final apagou = <bool>[];
    repositorio.aoApagar = () => apagou.add(repositorio.gravados.isEmpty);

    await controle.novoJogo(Personagem.kael);

    expect(apagou, [true]);
    expect(repositorio.salvo!.ficha.personagem, Personagem.kael);
  });

  test('falha ao apagar não impede o jogo novo', () async {
    repositorio.aoApagar = () => throw Exception('Falha simulada.');

    await controle.novoJogo(Personagem.lira);

    expect(repositorio.salvo!.ficha.personagem, Personagem.lira);
  });

  test('atualizar muda, avisa e salva', () async {
    await controle.novoJogo(Personagem.elara);

    controle.atualizar((p) => p.terminarChegada());
    await pumpEventQueue();

    expect(controle.progresso!.etapa, EtapaFase1.colegas);
    expect(repositorio.salvo!.etapa, EtapaFase1.colegas);
    expect(avisos, 2);
  });

  test('atualizar sem salvar só muda em memória', () async {
    await controle.novoJogo(Personagem.elara);

    controle.atualizar((p) => p.terminarChegada(), salvar: false);
    await pumpEventQueue();

    expect(controle.progresso!.etapa, EtapaFase1.colegas);
    expect(repositorio.gravados, hasLength(1));

    await controle.salvar();
    expect(repositorio.salvo!.etapa, EtapaFase1.colegas);
  });

  test('ação inválida ou sem jogo lança e não muda nada', () async {
    expect(() => controle.atualizar((p) => p), throwsStateError);

    await controle.novoJogo(Personagem.elara);
    final antes = controle.progresso;

    expect(
      () => controle.atualizar((p) => p.confirmarAtributos()),
      throwsStateError,
    );
    expect(controle.progresso, same(antes));
    expect(repositorio.gravados, hasLength(1));
    expect(avisos, 1);
  });

  test('salvar sem jogo não grava', () async {
    await controle.salvar();

    expect(repositorio.gravados, isEmpty);
  });

  test('erro ao gravar não derruba o jogo', () async {
    repositorio.falhar = true;

    await controle.novoJogo(Personagem.elara);
    controle.atualizar((p) => p.terminarChegada());
    await pumpEventQueue();

    expect(controle.progresso!.etapa, EtapaFase1.colegas);

    repositorio.falhar = false;
    await controle.salvar();
    expect(repositorio.salvo!.etapa, EtapaFase1.colegas);
  });
}
