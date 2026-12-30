# TODO

Fluxo de cada atividade em [docs/desenvolvimento/processo.md](docs/desenvolvimento/processo.md).

## Atividade atual: processo, portões de qualidade e plano de assets

**Objetivo:** qualquer pessoa (ou agente) continuar o desenvolvimento com o mesmo
processo, as mesmas ferramentas e os mesmos portões.

**Fatos levantados**
- PMD não tem regras para Dart; só o CPD (código duplicado) funciona.
- SonarQube Community não analisa Dart sozinho: precisa do plugin
  `insideapp-fr/sonar-flutter` 0.7.0 (suporta 26.x).
- O `sobi-sonar` desta máquina é de outro projeto e não deve ser alterado.

| # | Entrega | Quem | Arquivos | Aceite | Estado |
|---|---|---|---|---|---|
| A | Portões: formatação, análise estrita, testes com cobertura, CPD, Sonar em Docker, CI | executor (sonnet) | `analysis_options.yaml`, `tools/qualidade.ps1`, `tools/sonar.ps1`, `docker-compose.sonar.yml`, `sonar-project.properties`, `.github/` | `tools/qualidade.ps1 -Sonar` passa nesta máquina e falha quando há erro | concluída |
| B | Processo, boas práticas, segurança, desempenho, agentes e skills | executor (sonnet) | `AGENTS.md`, `CONTRIBUTING.md`, `docs/desenvolvimento/`, `.claude/agents/`, `.claude/skills/` | links válidos; nada afirmado que não exista | concluída |
| C | Inventário de assets e recursos de produção | executor (sonnet) | `docs/assets/`, `assets/CREDITOS.md` | cobre as 20 fases e os 5 personagens; licenças registradas | concluída |
| V | Validação independente de A, B e C | validador (sonnet) | somente leitura | sem pendências graves | aprovado com ressalvas |

## Atividade: alinhar os docs ao design do responsável

**Objetivo:** nenhum documento de desenvolvimento contradizer o design novo nem
listar como aberto o que já foi respondido.

| # | Entrega | Quem | Arquivos | Aceite | Estado |
|---|---|---|---|---|---|
| A | Atualizar docs, AGENTS.md e TODO.md | executor (sonnet) | `AGENTS.md`, `TODO.md`, `docs/assets/`, `docs/desenvolvimento/` | sem contradição com o design; links válidos | concluída |
| V | Validação de A | validador (sonnet) | somente leitura | sem pendências graves | aprovado com ressalvas |

## Atividade: corrigir as ressalvas da validação

| # | Entrega | Quem | Aceite | Estado |
|---|---|---|---|---|
| A | `tools/setup.ps1`: JDK para o CPD, aviso de Docker e de Command-line Tools, aviso de Flutter antigo no PATH da máquina | executor | sintaxe válida no PowerShell 5.1 | concluída |
| B | `.gitignore` (chaves de assinatura, `*.blend1`), `producao.md` sem dados desta máquina, regras que faltam no TODO | executor | conferido com `git check-ignore` | concluída |
| V | Validação de A e B | validador | sem pendências graves | aprovado |

## Próximas atividades

Seguem as etapas do [roadmap](roadmap.md). A etapa 1 (planejamento) está
concluída.

### Etapa 2: desenvolvimento básico
- [ ] Atributos em Dart puro, com testes: valores iniciais de
      `docs/personagens/`, penalidade de 2 de Velocidade com redistribuição
      manual e no máximo 3 resets de pontos por hora.
- [ ] Ganho de pontos, com testes: ao completar cada fase, ao acertar cada
      pergunta e durante os combates; subir uma habilidade custa cada vez mais
      pontos. Quem acerta todas as perguntas não perde Velocidade e recebe a
      recomendação de investir em Inteligência
      ([mecânicas](docs/historia/mecânicas.md)).
- [ ] Poções e feitiços ([itens](docs/itens.md), [feitiços](docs/feitiços.md)).
- [ ] Primeiros desafios: cronômetro de 60 s que para com o jogo pausado ou
      fechado; explicação curta ao errar.
- [ ] Salvamento local versionado (o servidor vem depois).
- [ ] Mapas 3D ([mapas](docs/mapas.md)), começando pela Academia (Fase 1).
- [ ] Controles (joystick virtual ou toque) e tutorial inicial.

### Etapa 3: desenvolvimento avançado
- [ ] As 20 fases, chefes e subchefes.
- [ ] Cenas de transição dentro do próprio jogo.
- [ ] Caixas de recompensa gratuitas, fases secretas e pós-jogo.
- [ ] Repetição de fases ([fases](docs/historia/fases.md)): as normais podem ser
      repetidas à vontade, para obter itens aleatórios que faltam; uma fase
      secreta concluída **não** pode ser jogada de novo.
- [ ] Testar toda a história.

### Etapa 4: testes e lançamento (Android)
- [ ] Correção de defeitos e testes em celular Android físico.
- [ ] Testes com crianças (com autorização dos responsáveis, sem coletar dados).
- [ ] Assinatura de release própria (hoje o release usa a chave de depuração).
- [ ] Política de privacidade e requisitos da Play
      ([segurança](docs/desenvolvimento/seguranca.md)).

### Depois do lançamento no Android
- [ ] Servidor (Java ou PHP) para salvar o progresso na nuvem.
- [ ] Build para iPhone (exige macOS).

- [ ] `tools/setup.ps1` só acha o SDK do Android em `ANDROID_HOME` ou na pasta
      padrão; considerar `ANDROID_SDK_ROOT` e a configuração do Flutter.

## Aguardando o responsável pelo projeto
- [ ] `docs/personagens/morgath.md` está cortado no meio de uma frase no
      repositório remoto ("Os outros feiticeiros consegue"). O texto completo,
      inclusive os atributos iniciais, pode ser recuperado do commit `77c9cc2`
      (`git show 77c9cc2:docs/personagens/morgath.md`); **não restaurar sem o OK
      do responsável**.
- [ ] `Protego Maior` e `Revelio` lembram feitiços de Harry Potter (e `Lumen`
      lembra *Lumos*), o que conflita com a originalidade da
      [licença](licença.md). Confirmar ou renomear antes de gravar vozes.
- [ ] Backup: o manifesto tem `allowBackup="false"`, então o progresso **não** vai
      para a nuvem do Google; desinstalar ou trocar de aparelho perde o jogo até
      existir o servidor. Confirmar.
- [ ] O jogador escolhe um personagem (`README.md`) ou é um novo aluno que
      conhece Elara (Fase 1), que é descrita como a protagonista?
- [ ] Vozes: só a narração ou todos os personagens? Sintéticas ou gravadas?
- [ ] Tempo esgotado conta como erro? A partir de quanto tempo é "demorou muito"
      (perde Velocidade)?
- [ ] Varinha exigida para abrir porta pode depender de sorte na caixa de
      recompensa? (Proposta: não, garantir por outro caminho.)
- [ ] Fases secretas (quantas, onde, o que dão) e conteúdo do pós-jogo.
