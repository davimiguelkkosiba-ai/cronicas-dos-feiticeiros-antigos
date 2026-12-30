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
| A | Portões: formatação, análise estrita, testes com cobertura, CPD, Sonar em Docker, CI | executor (sonnet) | `analysis_options.yaml`, `tools/qualidade.ps1`, `tools/sonar.ps1`, `docker-compose.sonar.yml`, `sonar-project.properties`, `.github/` | `tools/qualidade.ps1 -Sonar` passa nesta máquina e falha quando há erro | em andamento |
| B | Processo, boas práticas, segurança, desempenho, agentes e skills | executor (sonnet) | `AGENTS.md`, `CONTRIBUTING.md`, `docs/desenvolvimento/`, `.claude/agents/`, `.claude/skills/` | links válidos; nada afirmado que não exista | em andamento |
| C | Inventário de assets e recursos de produção | executor (sonnet) | `docs/assets/`, `assets/CREDITOS.md` | cobre as 20 fases e os 5 personagens; licenças registradas | em andamento |
| V | Validação independente de A, B e C | validador (sonnet) | somente leitura | sem pendências graves | pendente |

## Próximas atividades
- [ ] Regras de atributos e penalidade em Dart puro, com testes (valores
      iniciais em `docs/personagens/`).
- [ ] Fase 1: Academia, escolha de personagem, desafio de completar frases.
- [ ] Assinatura de release própria (hoje o release usa a chave de depuração).
- [ ] Salvamento do progresso no aparelho.
- [ ] Decidir as questões abertas de assets (vozes, cutscenes, personagens
      jogáveis, faixa etária); ver `docs/assets/producao.md`.
- [ ] Testar em celular Android físico; preparar build iOS (exige macOS).
