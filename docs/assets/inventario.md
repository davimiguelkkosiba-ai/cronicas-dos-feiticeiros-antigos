# Inventário de assets

Tudo o que o jogo precisa ter criado, derivado do
[game design](../../game-design.md), de [`docs/historia/`](../historia/),
[`docs/personagens/`](../personagens/), [desafios](../desafios.md),
[feitiços](../feitiços.md), [itens](../itens.md) e [mapas](../mapas.md).
Como produzir cada tipo: [producao.md](producao.md).

**Vale para tudo:** público de 7 a 12 anos; visual 3D colorido e amigável;
sem violência extrema nem cenas muito assustadoras. Inimigos nunca morrem de forma
gráfica: desistem, se acalmam ou desaparecem em magia.

## Como ler

- **Base:** `D` = está nos documentos de design; `P` = **proposta**, a confirmar
  com o responsável pelo projeto. Em um item `D`, a aparência, os nomes de
  arquivo e os detalhes não escritos no design também são propostas.
- **Prioridade:** `P0` = Fase 1 · `P1` = Fases 2–5 · `P2` = Fases 6–10 ·
  `P3` = Fases 11–20 e publicação.
- **Status:** `pendente` → `produção` → `validação` → `aceito`. Só vira `aceito`
  depois de revisado por um agente ou pessoa **diferente** de quem produziu.
  `validação (provisório)` = já existe na primeira versão (gerada por script ou
  escrita por agente), ainda sem a revisão final; detalhes em
  [`assets/CREDITOS.md`](../../assets/CREDITOS.md).
- **ID:** não muda depois de criado; use-o no commit e em
  [`assets/CREDITOS.md`](../../assets/CREDITOS.md).

### Nomes de arquivo

Minúsculas, sem acentos nem espaços, com `_`. O caminho é a pasta da tabela mais
o nome indicado.

| Tipo | Pasta | Formato |
|---|---|---|
| Modelos 3D | `assets/modelos/{personagens,inimigos,cenarios,itens}/` | `.glb` |
| Materiais e efeitos | `assets/materiais/` | `.fmat` |
| Imagens de interface | `assets/ui/` | `.png` / `.webp` |
| Música e efeitos | `assets/audio/{musica,sfx}/` | `.ogg` / `.wav` |
| Vozes | `assets/audio/voz/<personagem>/` | `.ogg` |
| Cutscenes (roteiro) | `assets/dados/cutscenes/` | `.json` |
| Perguntas e falas | `assets/dados/{perguntas,roteiro}/` | `.json` |

Fontes editáveis (`.blend`, texturas em alta, gravações originais) ficam **fora**
de `assets/` (proposta: `arte/`).

## 0. Base (antes de produzir em quantidade)

| ID | Item | Arquivo | Base | Prior. | Status |
|---|---|---|---|---|---|
| DIR-01 | Guia de estilo (formas, paleta, proporções) | `docs/assets/estilo.md` | P | P0 | pendente |
| DIR-02 | Folhas de conceito dos 5 personagens | `arte/conceito/` | P | P0 | pendente |
| DIR-03 | Roteiro de diálogos e tutorial da Fase 1 | `assets/dados/roteiro/fase_01.json` | P | P0 | validação (provisório) |
| DIR-04 | Roteiros das Fases 2–20 | `assets/dados/roteiro/fase_NN.json` | P | P1–P3 | pendente |

## 1. Personagens principais

Animações propostas: `parado`, `andar`, `correr`, `conjurar`, `atacar`, `dano`,
`derrota`, `falar`, `comemorar`.

| ID | Personagem | Arquivo | Fases | Base | Prior. | Status |
|---|---|---|---|---|---|---|
| PER-01 | Elara Voss | `elara.glb` | 1–20 | D | P0 | validação (provisório) |
| PER-02 | Kael Morn | `kael.glb` | 1–20 | D | P0 | validação (provisório) |
| PER-03 | Lira Bramble | `lira.glb` | 1–20 | D | P0 | validação (provisório) |
| PER-04 | Mestre Thalion | `thalion.glb` | 1, 9 e cenas | D | P0 | validação (provisório) |
| PER-05 | Morgath (forma sombria) | `morgath_sombrio.glb` | 19–20 | D | P3 | pendente |
| PER-06 | Morgath jovem, bondoso | `morgath_jovem.glb` | 12–14 | P | P3 | pendente |
| PER-07 | Morgath redimido (variação de material) | `morgath_redimido.fmat` | 20 | P | P3 | pendente |

## 2. Subchefes e chefes

A Fase 1 não tem inimigo. As Fases 19 e 20 usam `PER-05`.

| ID | Inimigo | Arquivo | Fase | Base | Prior. | Status |
|---|---|---|---|---|---|---|
| INI-02 | Calouro atrapalhado | `calouro.glb` | 2 | D | P1 | pendente |
| INI-03 | Boneco de treino mágico | `boneco_treino.glb` | 3 | D | P1 | pendente |
| INI-04 | Criatura de jardim assustada | `criatura_jardim.glb` | 4 | D | P1 | pendente |
| INI-05 | **Chefe:** Guardião de pedra do portão | `guardiao_portao.glb` | 5 | D | P1 | pendente |
| INI-06 | Espírito da floresta | `espirito_floresta.glb` | 6 | D | P2 | pendente |
| INI-07 | Curandeira zangada | `curandeira.glb` | 7 | D | P2 | pendente |
| INI-08 | Espectro esquecido | `espectro.glb` | 8 | D | P2 | pendente |
| INI-09 | Boneco de treino poderoso (variação de INI-03) | `boneco_forte.glb` | 9 | D | P2 | pendente |
| INI-10 | **Chefe:** Seguidor menor de Morgath | `seguidor.glb` | 10 | D | P2 | pendente |
| INI-11 | Morcego mágico gigante | `morcego_gigante.glb` | 11 | D | P3 | pendente |
| INI-12 | Protetor do fragmento | `protetor_fragmento.glb` | 12 | D | P3 | pendente |
| INI-13 | Livros mágicos vivos | `livro_vivo.glb` | 13 | D | P3 | pendente |
| INI-14 | Visão do passado | `visao_passado.glb` | 14 | D | P3 | pendente |
| INI-15 | Soldado sombrio | `soldado_sombrio.glb` | 15 | D | P3 | pendente |
| INI-16 | Guardião da torre | `guardiao_torre.glb` | 16 | D | P3 | pendente |
| INI-17 | **Chefe:** Fiel servo de Morgath | `servo_fiel.glb` | 17 | D | P3 | pendente |
| INI-18 | Ondas de energia sombria (efeito) | `onda_sombria.fmat` | 18 | D | P3 | pendente |

## 3. Cenários

Um por fase. Montar com peças modulares reaproveitáveis (paredes, pisos,
arcos, árvores, rochas). Os locais estão em [mapas](../mapas.md); a associação
de alguns deles às fases é deduzida (`P`).

| ID | Cenário | Arquivo | Fase | Base | Prior. | Status |
|---|---|---|---|---|---|---|
| CEN-00 | Kit modular da Academia | `kit_academia.glb` | 1–3, 9, 13 | P | P0 | pendente |
| CEN-01 | Entrada e salão da Academia de Veridia | `f01_academia.glb` | 1 | P | P0 | validação (provisório) |
| CEN-02 | Laboratório de poções | `f02_sala_pocoes.glb` | 2 | D | P1 | pendente |
| CEN-03 | Sala de feitiços | `f03_sala_feiticos.glb` | 3 | P | P1 | pendente |
| CEN-04 | Jardins da Academia (com o símbolo antigo) | `f04_jardins.glb` | 4 | D | P1 | pendente |
| CEN-05 | Portão da floresta | `f05_portao.glb` | 5 | D | P1 | pendente |
| CEN-06 | Floresta Antiga (árvores gigantes, criaturas) | `f06_floresta.glb` | 6 | D | P2 | pendente |
| CEN-07 | Cabana da curandeira (plantas e ervas raras) | `f07_cabana.glb` | 7 | D | P2 | pendente |
| CEN-08 | Ruínas pequenas, escondidas na floresta | `f08_ruinas.glb` | 8 | D | P2 | pendente |
| CEN-09 | Sala de defesa | `f09_sala_defesa.glb` | 9 | P | P2 | pendente |
| CEN-10 | Pátio do confronto | `f10_patio.glb` | 10 | P | P2 | pendente |
| CEN-11 | Caverna escondida (morcegos, fragmentos) | `f11_caverna.glb` | 11 | D | P3 | pendente |
| CEN-12 | Santuário do segundo fragmento | `f12_santuario.glb` | 12 | P | P3 | pendente |
| CEN-13 | Biblioteca proibida | `f13_biblioteca.glb` | 13 | D | P3 | pendente |
| CEN-14 | Memória do passado | `f14_passado.glb` | 14 | P | P3 | pendente |
| CEN-15 | Acampamento dos seguidores | `f15_acampamento.glb` | 15 | D | P3 | pendente |
| CEN-16 | Torre escura (Morgath selado) | `f16_torre.glb` | 16 | D | P3 | pendente |
| CEN-17 | Câmara do último fragmento | `f17_camara.glb` | 17 | P | P3 | pendente |
| CEN-18 | Local do selo, enfraquecendo | `f18_selo.glb` | 18 | P | P3 | pendente |
| CEN-19 | Arena do duelo final | `f19_arena.glb` | 19 | P | P3 | pendente |
| CEN-20 | Arena em paz (variação de CEN-19) | `f20_redencao.glb` | 20 | P | P3 | pendente |
| CEN-21 | Dormitórios dos alunos | `dormitorios.glb` | — | D | P2 | pendente |
| CEN-22 | Fases secretas (quantidade **não definida**) | `secreta_NN.glb` | — | D | P3 | pendente |

As salas de aula (CEN-03, CEN-09) e a biblioteca da Academia saem do kit
`CEN-00`; a Biblioteca Proibida é a `CEN-13`.

## 4. Itens, poções, armas e varinhas

| ID | Item | Arquivo | Fases | Base | Prior. | Status |
|---|---|---|---|---|---|---|
| ITM-01 | Poção de Vida | `pocao_vida.glb` | 2+ | D | P1 | pendente |
| ITM-02 | Poção de Mana | `pocao_mana.glb` | 2+ | D | P1 | pendente |
| ITM-03 | Poção de Velocidade | `pocao_velocidade.glb` | 2+ | D | P1 | pendente |
| ITM-04 | Poção de Sabedoria | `pocao_sabedoria.glb` | 2+ | D | P1 | pendente |
| ARM-01 | Varinha de madeira | `varinha_madeira.glb` | 3+ | D | P1 | pendente |
| ARM-02 | Varinha de carvalho | `varinha_carvalho.glb` | — | D | P2 | pendente |
| ARM-03 | Varinha de cristal | `varinha_cristal.glb` | — | D | P2 | pendente |
| ARM-04 | Varinha antiga (rara, das ruínas) | `varinha_antiga.glb` | — | D | P3 | pendente |
| ARM-05 | Espada curta | `espada.glb` | — | D | P2 | pendente |
| ARM-06 | Bastão de madeira | `bastao.glb` | — | D | P2 | pendente |
| ARM-07 | Arco simples | `arco.glb` | — | D | P2 | pendente |
| ITM-05 | Ervas mágicas (conjunto de 6) | `ervas.glb` | 2, 7 | P | P1 | pendente |
| ITM-06 | Símbolo antigo | `simbolo_antigo.glb` | 4 | D | P1 | pendente |
| ITM-07 | Fragmentos das Crônicas (3 partes) | `fragmentos.glb` | 8, 12, 17 | D | P2 | pendente |
| ITM-08 | Livro das Crônicas completo | `cronicas.glb` | 17–20 | P | P3 | pendente |
| ITM-09 | Caixa de recompensa (nunca paga) | `caixa_recompensa.glb` | todas | D | P1 | pendente |

Poções e itens saem das caixas de recompensa, com raridade maior nas fases
avançadas. Algumas varinhas especiais abrem portas e caminhos. As fases em que
cada varinha e arma é obtida (`—`) não estão definidas.

## 5. Efeitos visuais (feitiços e jogo)

Os feitiços estão em [feitiços](../feitiços.md). Os arquivos têm nome pela função,
para não mudar se um feitiço for renomeado. A fase em que se aprende cada um não
está definida (`—`), salvo a iluminação (Fase 3).

| ID | Efeito | Arquivo | Fases | Base | Prior. | Status |
|---|---|---|---|---|---|---|
| VFX-01 | **Lumen** (iluminação) | `feitico_luz.fmat` | 3+ | D | P1 | pendente |
| VFX-02 | **Ignis** (bola de fogo) | `feitico_fogo.fmat` | — | D | P1 | pendente |
| VFX-03 | **Scutum** (pequeno escudo) | `feitico_escudo.fmat` | — | D | P1 | pendente |
| VFX-04 | **Sanare** (cura leve) | `feitico_cura.fmat` | — | D | P1 | pendente |
| VFX-10 | **Aer** (rajada de vento) | `feitico_vento.fmat` | — | D | P1 | pendente |
| VFX-11 | **Terra** (ondas de pedra) | `feitico_pedra.fmat` | — | D | P1 | pendente |
| VFX-12 | **Protego Maior** (escudo poderoso) | `feitico_escudo_maior.fmat` | — | D | P2 | pendente |
| VFX-13 | **Revelio** (revela segredos e símbolos) | `feitico_revelar.fmat` | — | D | P2 | pendente |
| VFX-05 | Impacto e dano (sem sangue) | `impacto.fmat` | 2+ | P | P1 | pendente |
| VFX-06 | Uso de poção | `pocao_uso.fmat` | 2+ | P | P1 | pendente |
| VFX-07 | Brilho de item e de interação | `brilho.fmat` | 1+ | P | P0 | pendente |
| VFX-08 | Selo se rachando | `selo.fmat` | 18 | D | P3 | pendente |
| VFX-09 | Transformação de Morgath | `redencao.fmat` | 20 | P | P3 | pendente |

## 6. Interface

Preferir widgets Flutter; imagem só onde necessário. Todas são propostas, salvo
indicação.

| ID | Tela ou elemento | Arquivo | Base | Prior. | Status |
|---|---|---|---|---|---|
| UI-01 | Menu principal, continuar e logotipo | `logo.png` | P | P0 | pendente |
| UI-02 | Escolha de personagem e retratos | `retrato_<nome>.png` | D | P0 | pendente |
| UI-03 | Caixa de diálogo com legenda | widget | P | P0 | pendente |
| UI-04 | Pergunta, alternativas e cronômetro de 60 s (para se pausar) | widget | D | P0 | pendente |
| UI-05 | Acerto, erro e explicação curta | `icone_resposta_*.png` | D | P0 | pendente |
| UI-06 | Ícones dos 6 atributos e distribuição de pontos | `icone_atributo_*.png` | D | P0 | pendente |
| UI-07 | HUD: vida, mana, ações, joystick virtual e toque na tela | `hud_*.png` | D | P1 | pendente |
| UI-08 | Inventário: poções, armas, varinhas | `icone_item_*.png` | D | P1 | pendente |
| UI-09 | Ícones de feitiços | `icone_feitico_*.png` | D | P1 | pendente |
| UI-10 | Pausa e ajustes (volumes, legendas, texto maior) | widget | P | P0 | pendente |
| UI-11 | Mapa de fases | `mapa.png` | P | P1 | pendente |
| UI-12 | Derrota e tentar de novo | widget | P | P1 | pendente |
| UI-13 | Créditos (inclui atribuições exigidas) | widget | P | P0 | pendente |
| UI-14 | Ícone do app e tela de abertura | `icone_app.png` | P | P0 | pendente |
| UI-15 | Fonte legível, com licença registrada | `assets/fontes/` | P | P0 | pendente |
| UI-16 | Capturas e arte da loja | `arte/loja/` | P | P3 | pendente |
| UI-17 | Tutorial inicial completo | widget | D | P0 | pendente |
| UI-18 | Abertura de caixa de recompensa | widget | D | P1 | pendente |
| UI-19 | Fases secretas e conteúdo pós-jogo | widget | D | P3 | pendente |

## 7. Vozes

O design pede **narração suave** para ajudar as crianças. Todas as falas aparecem
também como texto. ID de fala:
`VOZ-<PERSONAGEM>-F<fase>-<número>` (ex.: `VOZ-LIRA-F01-003`, arquivo
`voz/lira/f01_003.ogg`). Quem dubla cada um: ver
[producao.md](producao.md#vozes).

| Grupo | Conteúdo | Fases | Base | Prior. | Status |
|---|---|---|---|---|---|
| VOZ-NAR | Narração suave e passagem entre fases | 1–20 | D | P0 | pendente |
| VOZ-ELARA | Apresentação, reações, diálogos | 1–20 | D/P | P0 | pendente |
| VOZ-LIRA | Boas-vindas, dicas, ervas | 1–20 | D/P | P0 | pendente |
| VOZ-KAEL | Desconfiança, segredo da família (10, 11) | 1–20 | D/P | P0 | pendente |
| VOZ-THALION | Aulas, alertas, segredo | 1, 9+ | D/P | P0 | pendente |
| VOZ-MORGATH | Presságios, duelo, redenção | 12–14, 19, 20 | D/P | P3 | pendente |
| VOZ-NPC | Calouro, curandeira, seguidor, soldado, servo, guardiões | por fase | P | P1–P3 | pendente |
| VOZ-SIS | "Muito bem!", "Tente de novo", leitura das perguntas | 1–20 | P | P0 | pendente |

## 8. Música

O design pede músicas **calmas e mágicas**; os temas abaixo são propostas. Mesmo
combates e o duelo não devem ser agressivos ou assustadores.

| ID | Tema | Arquivo | Fases | Prior. | Status |
|---|---|---|---|---|---|
| MUS-01 | Menu | `menu.ogg` | — | P0 | pendente |
| MUS-02 | Academia | `academia.ogg` | 1–3, 9 | P0 | pendente |
| MUS-03 | Desafio de perguntas (calma) | `desafio.ogg` | todas | P0 | pendente |
| MUS-04 | Exploração: jardins e floresta | `floresta.ogg` | 4–7 | P1 | pendente |
| MUS-05 | Combate de subchefe | `subchefe.ogg` | 2–18 | P1 | pendente |
| MUS-06 | Combate de chefe | `chefe.ogg` | 5, 10, 17 | P1 | pendente |
| MUS-07 | Ruínas, caverna e biblioteca | `misterio.ogg` | 8, 11–13 | P2 | pendente |
| MUS-08 | O passado de Morgath | `memoria.ogg` | 14 | P3 | pendente |
| MUS-09 | Território sombrio | `sombrio.ogg` | 15–18 | P3 | pendente |
| MUS-10 | Duelo com Morgath | `morgath.ogg` | 19 | P3 | pendente |
| MUS-11 | Redenção e encerramento | `redencao.ogg` | 20 | P3 | pendente |
| MUS-12 | Vinhetas de vitória e derrota | `vinheta_*.ogg` | todas | P0 | pendente |

## 9. Efeitos sonoros

O design pede sons de magia, poções e criaturas.

| ID | Conjunto | Prefixo do arquivo | Base | Prior. | Status |
|---|---|---|---|---|---|
| SFX-01 | Interface: toque, abrir, fechar | `ui_` | P | P0 | pendente |
| SFX-02 | Resposta certa, errada, tempo acabando | `resposta_` | P | P0 | pendente |
| SFX-03 | Passos (pedra, madeira, grama, caverna) | `passo_` | P | P0 | pendente |
| SFX-04 | Ambientes em loop (academia, floresta, caverna, torre) | `ambiente_` | P | P0–P3 | pendente |
| SFX-05 | Os 8 feitiços da seção 5 | `feitico_` | P | P1 | pendente |
| SFX-06 | Poções e coleta de itens | `item_` | P | P1 | pendente |
| SFX-07 | Armas: espada, bastão, arco | `arma_` | P | P2 | pendente |
| SFX-08 | Vozes não verbais dos inimigos | `inimigo_` | P | P1–P3 | pendente |
| SFX-09 | Selo, ondas sombrias, portão de pedra | `evento_` | P | P1–P3 | pendente |

## 10. Cutscenes de transição (uma ao fim de cada fase)

Cenas feitas **dentro do próprio jogo**, com os modelos 3D dos personagens
([mecânicas](../historia/mecânicas.md)), apresentando o próximo local e inimigo.
Formato de produção: ver [producao.md](producao.md#cutscenes).
Arquivo: `assets/dados/cutscenes/cut_NN.json`.

| ID | Ao fim da fase | Mostra | Base | Prior. | Status |
|---|---|---|---|---|---|
| CUT-01 | 1 | Sala de poções e calouro | D | P0 | pendente |
| CUT-02 | 2 | Aula de feitiços e boneco | D | P1 | pendente |
| CUT-03 | 3 | Jardins e criatura | D | P1 | pendente |
| CUT-04 | 4 | Portão e Guardião | D | P1 | pendente |
| CUT-05 | 5 | Floresta Antiga e espírito | D | P1 | pendente |
| CUT-06 | 6 | Cabana da curandeira | D | P2 | pendente |
| CUT-07 | 7 | Ruínas e espectro | D | P2 | pendente |
| CUT-08 | 8 | Aula de defesa | D | P2 | pendente |
| CUT-09 | 9 | O seguidor de Morgath chega | D | P2 | pendente |
| CUT-10 | 10 | Segredo de Kael; caverna | D | P2 | pendente |
| CUT-11 | 11 | Segundo fragmento e protetor | D | P3 | pendente |
| CUT-12 | 12 | Biblioteca proibida | D | P3 | pendente |
| CUT-13 | 13 | Passado de Morgath | D | P3 | pendente |
| CUT-14 | 14 | Acampamento dos seguidores | D | P3 | pendente |
| CUT-15 | 15 | Torre escura | D | P3 | pendente |
| CUT-16 | 16 | O fiel servo | D | P3 | pendente |
| CUT-17 | 17 | Selo enfraquecendo | D | P3 | pendente |
| CUT-18 | 18 | Morgath desperta | D | P3 | pendente |
| CUT-19 | 19 | Morgath hesita; a conversa | D | P3 | pendente |
| CUT-20 | 20 | Redenção e lição final (encerramento) | P | P3 | pendente |
| CUT-00 | antes da 1 | Abertura: sonhos de Elara e o mensageiro | P | P0 | pendente |

## 11. Bancos de perguntas

Matérias e temas vêm de [desafios](../desafios.md) e
[fases.md](../historia/fases.md). Toda pergunta tem até 60 segundos e uma
explicação curta para o erro. **Quantidades são
propostas:** por fase, sortear 5 perguntas de um banco de pelo menos 15.
Arquivo: `assets/dados/perguntas/fase_NN.json`.

| ID | Fase | Matéria e tema | Qtde. | Prior. | Status |
|---|---|---|---|---|---|
| PRG-01 | 1 | Português: completar frases | 24 | P0 | validação (provisório) |
| PRG-02 | 2 | Ciências: ervas mágicas | 15 | P1 | pendente |
| PRG-03 | 3 | Matemática: somas e subtrações | 15 | P1 | pendente |
| PRG-04 | 4 | Ciências: plantas | 15 | P1 | pendente |
| PRG-05 | 5 | Matemática: multiplicação | 15 | P1 | pendente |
| PRG-06 | 6 | Português: sinônimos e antônimos | 15 | P2 | pendente |
| PRG-07 | 7 | Ciências: remédios naturais | 15 | P2 | pendente |
| PRG-08 | 8 | Matemática: divisão | 15 | P2 | pendente |
| PRG-09 | 9 | Português: interpretação de texto | 15 | P2 | pendente |
| PRG-10 | 10 | Mistura (reaproveita 1–9) | +10 | P2 | pendente |
| PRG-11 | 11 | Ciências: animais noturnos | 15 | P3 | pendente |
| PRG-12 | 12 | Matemática: frações | 15 | P3 | pendente |
| PRG-13 | 13 | Português: pontuação | 15 | P3 | pendente |
| PRG-14 | 14 | Mistura (reaproveita anteriores) | +10 | P3 | pendente |
| PRG-15 | 15 | Matemática: geometria | 15 | P3 | pendente |
| PRG-16 | 16 | Ciências: rochas e minerais | 15 | P3 | pendente |
| PRG-17 | 17 | Prova final, todas as matérias | +20 | P3 | pendente |
| PRG-18 | 18 | Desafio especial: amizade, perdão e respeito (proposta) | a definir | P3 | pendente |
| PRG-20 | 20 | Amizade e perdão (última pergunta) | 1 | P3 | pendente |

A Fase 19 não tem pergunta: é o duelo. Temas de ciências podem pedir
ilustrações (ervas, plantas, animais, minerais): `assets/ui/pergunta_<id>.png`.
