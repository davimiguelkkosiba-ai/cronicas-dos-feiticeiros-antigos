# Guia para agentes e pessoas

RPG 3D educativo para **crianças de 7 a 12 anos**, em Flutter/Dart: Android primeiro, depois
iPhone. Escreva textos do jogo, documentação e commits em português do Brasil.

## Regras obrigatórias
1. **Antes de desenvolver ou corrigir**, registre a atividade no [TODO.md](TODO.md).
2. **Planejar → executar → validar**: Sonnet/Opus monta a estratégia, subagentes
   mais baratos executam e **outro** subagente valida antes do aceite. Vale para
   código, personagem, som, voz, texto e arte. Ver
   [processo](docs/desenvolvimento/processo.md).
3. Toda mudança leva junto os **testes unitários** (quando possível) e os **docs**.
4. **Segurança e desempenho** são prioridade: sem anúncios, coleta de dados,
   compras ou permissões desnecessárias; segredos fora do git.
5. Regras de jogo ficam em Dart puro, separadas da renderização, com testes.
6. Só entram assets próprios ou com licença compatível, registrados em
   [assets/CREDITOS.md](assets/CREDITOS.md).
7. Os documentos de design do responsável são a fonte da verdade:
   [game-design.md](game-design.md), [roadmap.md](roadmap.md),
   [licença.md](licença.md), [desafios](docs/desafios.md),
   [feitiços](docs/feitiços.md), [itens](docs/itens.md), [mapas](docs/mapas.md),
   `docs/historia/`, `docs/personagens/` e `README.md`. Pergunte antes de
   mudá-los.
8. Sem violência extrema nem cenas muito assustadoras: o vilão é redimido, não
   destruído.

## Onde está o que
| Assunto | Local |
|---|---|
| Preparar o computador e contribuir | [CONTRIBUTING.md](CONTRIBUTING.md) |
| Processo de trabalho | [processo](docs/desenvolvimento/processo.md) |
| Boas práticas de jogo mobile | [boas práticas](docs/desenvolvimento/boas-praticas-mobile.md) |
| Segurança e privacidade | [segurança](docs/desenvolvimento/seguranca.md) |
| Desempenho | [desempenho](docs/desenvolvimento/desempenho.md) |
| Portões de qualidade | [qualidade](docs/desenvolvimento/qualidade.md) |
| Assets: o que existe e como produzir | [inventário](docs/assets/inventario.md), [produção](docs/assets/producao.md) |
| Visão geral e etapas | [game design](game-design.md), [roadmap](roadmap.md) |
| História, fases e mecânicas | [história](docs/historia/README.md), [fases](docs/historia/fases.md), [mecânicas](docs/historia/mecânicas.md) |
| Personagens e mapas | [personagens](docs/personagens/README.md), [mapas](docs/mapas.md) |
| Desafios, feitiços e itens | [desafios](docs/desafios.md), [feitiços](docs/feitiços.md), [itens](docs/itens.md) |

Código: `lib/main.dart` (entrada), `lib/app.dart` (montagem do app), `lib/dominio/`
(regras de jogo em Dart puro), `lib/dados/` (conteúdo e gravação), `lib/telas/`
(telas e widgets), `lib/cena3d/` (cenas 3D). `test/` tem testes por área e
`test/apoio/` com auxiliares. `assets/` guarda `.glb` e `.fmat`, convertidos por
`hook/build.dart`; os dados do jogo (perguntas e roteiro) são JSON em
`assets/dados/`, e os modelos provisórios ficam em `assets/modelos/`, gerados
por `tools/blender/gerar.ps1`. Não edite nem versione `flutter_scene_generated/`.

## Stack
- Flutter **3.50.4 stable ou mais novo** (Dart 3.14). Não use o canal master.
- 3D: [`flutter_scene`](https://pub.dev/packages/flutter_scene) sobre Flutter GPU
  (ativado no `AndroidManifest.xml`).
- Widgets Material: `package:material_ui/material_ui.dart`.
- Matemática: `package:vector_math/vector_math.dart` (nunca `vector_math_64`).
- Build para iPhone exige macOS com Xcode.

## Comandos
| Objetivo | Comando |
|---|---|
| Dependências | `flutter pub get` |
| Executar | `flutter run --enable-flutter-gpu` |
| Medir desempenho (aparelho real) | `flutter run --profile --enable-flutter-gpu` |
| **Portões de qualidade** | `powershell -ExecutionPolicy Bypass -File tools\qualidade.ps1` |
| Portões com SonarQube (Docker) | o mesmo, acrescentando `-Sonar` |
| Recriar os modelos provisórios (Blender) | `powershell -ExecutionPolicy Bypass -File tools\blender\gerar.ps1` |

Só diga que terminou com os portões passando e, se mudou o visual, depois de ver
no emulador ou aparelho (os testes de PC não têm GPU).

## Ferramentas: use antes de fazer à mão
| Para | Use |
|---|---|
| Começar uma atividade | skill `nova-atividade` |
| Aceitar uma entrega | skill `validar-entrega` |
| Planejar, executar, validar | agentes `planejador`, `executor`, `executor-simples`, `validador` |
| Análise, testes e cobertura | `dart-run-static-analysis`, `dart-add-unit-test`, `dart-collect-coverage` |
| Testes de tela e de fluxo | `flutter-add-widget-test`, `flutter-add-integration-test` |
| Arquitetura e layout | `flutter-apply-architecture-best-practices`, `flutter-build-responsive-layout`, `flutter-fix-layout-issues` |
| Código 3D | leia `flutter_scene-idioms` antes; depois `-kit`, `-looks`, `-procedural`, `-audio` |
| 3D lento ou travando | `flutter_scene-performance` |
| Conferir o visual 3D | `flutter_scene-verification-loop` |
| Revisar segurança do diff | `/security-review` e `/code-review` |
| Analisar, formatar, pub.dev | MCP do `dart` |
| Modelar em 3D | MCP `blender` (salve o `.blend` antes: executa Python no Blender) |

As skills `dart-*` e `flutter-*` e o MCP do Dart vêm do plugin `dart-flutter`
(`.claude/settings.json`; exige `dart` no PATH). As `flutter_scene-*` estão em
`.claude/skills/`; após atualizar o pacote, rode `dart run flutter_scene:skills`.

Para poupar tokens: busque em vez de ler tudo, delegue varreduras e passe aos
subagentes caminhos de arquivos, não o conteúdo.
