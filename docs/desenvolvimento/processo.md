# Processo de desenvolvimento

Vale para toda atividade de desenvolvimento ou correção, feita por pessoa ou
agente: código, personagem, cenário, som, voz, texto ou desenho.

## Ciclo

1. **Registrar** no [TODO.md](../../TODO.md), antes de mexer em qualquer arquivo.
2. **Planejar** com um modelo mais capaz (Sonnet ou Opus): agente `planejador`.
3. **Executar** com o modelo mais barato que dê conta: `executor` (Sonnet) ou
   `executor-simples` (Haiku).
4. **Validar** com um agente **diferente** de quem executou: `validador`.
5. **Aceitar**: só com o laudo aprovado. Reprovou, volta ao passo 3 com o laudo.
6. **Fechar**: atualizar TODO.md, docs e testes.

A skill `nova-atividade` conduz os passos 1 a 3; a `validar-entrega`, os passos 4
a 6. Sem Claude Code, siga o mesmo ciclo: quem revisa não é quem fez.

## O que registrar no TODO.md

```markdown
## Atividade atual: <título curto>

**Objetivo:** o que muda para o jogador ou para o projeto.

**Fatos levantados**
- o que foi conferido no código, nos docs ou em fontes oficiais.

| # | Entrega | Quem | Arquivos | Aceite | Estado |
|---|---|---|---|---|---|
| A | ... | executor (sonnet) | `lib/...`, `test/...` | condição verificável | pendente |
| V | Validação de A | validador (sonnet) | somente leitura | sem pendências graves | pendente |
```

Estados: `pendente`, `em andamento`, `em validação`, `aceito`, `reprovado`.
Ideias fora do escopo vão para **Próximas atividades**.

## Quem executa o quê

| Trabalho | Agente |
|---|---|
| Estratégia, arquitetura, decisão de design técnico | `planejador` (Opus; Sonnet serve em tarefa pequena) |
| Funcionalidade, correção, testes, 3D, asset que exige critério | `executor` |
| Mecânico e bem especificado: renomear, mover textos, atualizar links, registrar créditos | `executor-simples` |
| Conferir qualquer entrega | `validador` |

Entregas paralelas só se não tocarem os mesmos arquivos.

## Pronto quer dizer

- [ ] Critério de aceite do TODO.md cumprido.
- [ ] [Portões de qualidade](qualidade.md) passando.
- [ ] Testes unitários do que mudou, ou o motivo de não haver.
- [ ] Docs atualizados.
- [ ] Visual visto no emulador ou aparelho, com captura de tela.
- [ ] Asset: origem e licença em [assets/CREDITOS.md](../../assets/CREDITOS.md).
- [ ] Aprovado pelo validador.

## Validação por tipo de entrega

| Entrega | O validador confere |
|---|---|
| Código | portões, testes que falhariam sem a mudança, [segurança](seguranca.md), [desempenho](desempenho.md) |
| Personagem, cenário, item 3D | fidelidade a `docs/`, orçamento de malha e textura, renderização no aparelho |
| Voz e som | texto igual ao roteiro, pronúncia em pt-BR, volume, cortes, formato e tamanho |
| Texto | português, adequação à idade, coerência com a história, gabarito dos desafios |
| Desenho e UI | legibilidade em tela pequena, contraste, alvos de toque, coerência visual |

Especificações de asset em [produção](../assets/producao.md). Se o agente não
consegue verificar algo (ouvir um áudio, ver a cena), o laudo diz isso e uma
pessoa confere: não se aprova no escuro.
