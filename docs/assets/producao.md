# Produção de assets

Como criar, integrar e aceitar cada item do [inventário](inventario.md).

## Regras para qualquer asset

1. **Original ou com licença que permita o uso.** Nunca copiar personagens,
   músicas, vozes, nomes ou visual de franquias existentes, nem pedir isso a uma
   ferramenta de IA.
2. **Registrar em [`assets/CREDITOS.md`](../../assets/CREDITOS.md)** no mesmo
   commit, inclusive o que for feito no projeto. Licença conferida **por
   arquivo**; sem licença clara, não entra.
3. **Público de 7 a 12 anos:** nada de violência extrema ou cenas muito
   assustadoras; o vilão é redimido, nunca destruído. Visual 3D colorido e
   amigável ([game design](../../game-design.md)).
4. **Validação independente:** quem valida é um agente ou pessoa diferente de
   quem produziu. Áudio e aparência precisam de **alguém que ouça e veja**; um
   agente que só lê arquivos não aprova isso.

## Recursos necessários

| Recurso | Para quê | Situação |
|---|---|---|
| Blender | Modelagem, rig, animação, exportação `.glb` | opcional: `tools\setup.ps1 -ComBlender` instala |
| MCP `blender` (`mcp-for-blender`, ver `.mcp.json`) | Agente operar o Blender | configurado no projeto; o add-on vem com `-ComBlender` |
| `flutter_scene` 0.25.1 | Carregar `.glb` e `.fmat` de `assets/` pelo build hook | no `pubspec.yaml` |
| `flutter_scene_soloud` | Áudio | **a adicionar** ao `pubspec.yaml` |
| Piper TTS (`pip install piper-tts`) | Vozes sintéticas, só no computador de produção | instalação manual |
| Editor de áudio (proposta: Audacity ou ffmpeg) | Cortar, normalizar, converter | a escolher; instalação manual |
| Editor de imagem 2D (proposta: Krita, GIMP ou Inkscape) | Texturas, ícones, conceito | a escolher; instalação manual |
| Gravação humana (microfone, sala silenciosa) | Vozes finais | decisão do responsável |
| Higgsfield MCP | Geração por IA | opcional, gasta créditos pagos, não está no `.mcp.json`; só com decisão de pagar |
| Revisor pedagógico | Conferir as perguntas | a definir |

### Fontes gratuitas (conferir a licença de cada arquivo)

[Kenney](https://kenney.nl), [Quaternius](https://quaternius.com),
[Poly Haven](https://polyhaven.com) e [ambientCG](https://ambientcg.com)
publicam material CC0. Anote a página exata de onde o arquivo veio. Adapte o que
vier de fora ao guia de estilo, para o jogo não parecer uma colagem.

## Metas para celular

> **São pontos de partida a medir no aparelho, não limites oficiais** do
> Flutter, do `flutter_scene` ou das lojas. O que vale é o tempo de quadro no
> celular alvo (ver a skill `flutter_scene-performance`). Ajuste esta tabela
> depois de medir.

Alvo proposto: 30 quadros por segundo estáveis em um Android modesto (60 onde
der). Definir qual é o aparelho de referência.

| Item | Meta inicial |
|---|---|
| Personagem principal | até 10 mil triângulos, 1–2 materiais, textura 1024² |
| Inimigo comum | até 6 mil triângulos, 1 material, textura 512²–1024² |
| Chefe | até 15 mil triângulos, textura 1024² |
| Item ou arma | até 1,5 mil triângulos, textura 256²–512² |
| Cenário visível | até 80 mil triângulos; 150 mil na cena inteira |
| Esqueleto | até 50 ossos, até 4 influências por vértice |
| Música | OGG Vorbis estéreo, 44,1 kHz, ~112 kbps, em streaming |
| Voz | OGG Vorbis mono, 22,05 kHz, ~64 kbps, em streaming |
| Efeito curto | WAV 16 bits mono (ou OGG se longo), pré-carregado |
| Imagem de interface | até 1024² (fundos até 2048²) |
| Download do jogo completo | até 150 MB |

Uma textura 1024² RGBA ocupa cerca de 5 MB de memória com mipmaps, seja qual for
o tamanho do PNG. Antes de contar com compressão de textura ou de malha (KTX2,
Draco), confirme que o `flutter_scene` a carrega.

## Modelos 3D (personagens, inimigos, itens, cenários)

1. Conceito a partir do guia de estilo (`DIR-01`), aprovado antes de modelar.
2. Modelar no Blender. **Salve o `.blend` antes de usar o MCP** (ele executa
   Python dentro do Blender). Fonte em `arte/`.
3. Aplicar transformações, 1 unidade = 1 metro, origem nos pés ou na base.
4. Rig e animações com os nomes do inventário; um esqueleto humanoide comum,
   para reaproveitar animações.
5. Exportar glTF binário (`.glb`) para `assets/modelos/...`, sem câmeras nem
   luzes, com o exportador padrão. Não inverter triângulos à mão.
6. O `hook/build.dart` converte na compilação. Carregar com `loadScene` pelo
   caminho do fonte.
7. Cenários: kit modular e instanciamento para peças repetidas; `LodComponent`
   se a medição pedir.

**Aceite:** abre no emulador ou aparelho sem erro, escala e orientação certas,
animações tocam, dentro das metas (ou exceção justificada).

### Modelos provisórios por script

Os modelos da Fase 1 em `assets/modelos/` são **provisórios** e saem de scripts
Python em `tools/blender/`, que rodam dentro do Blender em modo `--background`.
Não precisam do MCP. Para recriá-los:

```powershell
powershell -ExecutionPolicy Bypass -File tools\blender\gerar.ps1
powershell -ExecutionPolicy Bypass -File tools\blender\gerar.ps1 -Previas C:\caminho\fora\do\repo
```

- O `-Previas` renderiza imagens de conferência numa pasta **fora** do repositório.
- O script acha o Blender em `$env:BLENDER`, no `PATH` ou na versão mais nova em
  `Program Files\Blender Foundation`. Testado com Blender 5.3.1; instalação com
  `tools\setup.ps1 -ComBlender`.
- Gera `personagens/{elara,lira,kael,thalion}.glb` e `cenarios/f01_academia.glb`.
  A saída é determinística: duas execuções geram arquivos idênticos.
- Sai com erro se o Blender não for achado ou se algum script Python falhar.
- Para mudar um modelo, altere o script (`personagens.py`, `academia.py`, com as
  funções de `comum.py`), rode o `gerar.ps1` e depois `test/assets/modelos_test.dart`,
  que lê os `.glb` sem Blender. Mudanças de arquivo entram no
  [CREDITOS](../../assets/CREDITOS.md).
- Os provisórios não têm esqueleto nem animação: pernas e braços são nós separados,
  girados pelo código ao andar.

## Materiais e efeitos visuais

Materiais `.fmat` em `assets/materiais/`, compilados pelo mesmo hook. Efeitos
com o sistema de partículas do `flutter_scene`; o que for simples pode ser feito
por código, sem arquivo (skill `flutter_scene-procedural`). Evitar flashes
rápidos e repetidos (conforto e fotossensibilidade).

## Interface e imagens

Widgets Flutter e vetores sempre que possível. Botões grandes, texto legível,
contraste alto, e informação nunca só por cor. PNG para transparência; WebP para
fundos. Cada pasta de arquivos comuns (`assets/ui/`, `assets/audio/...`,
`assets/dados/...`) precisa ser listada em `flutter: assets:` no `pubspec.yaml`
(subpastas não entram sozinhas).

## Vozes

O design pede **narração suave**. Nomes de feitiços `Protego Maior` e `Revelio`
estão pendentes de confirmação ([TODO](../../TODO.md)): não grave falas com eles
antes.

### Piper TTS

- Motor com licença **GPL-3.0**: usar **só como ferramenta de produção, fora do
  app**. Não incluir o motor nem os modelos no jogo ou no repositório; só o
  áudio gerado. Confirmar essa leitura de licença antes de publicar.
- Vozes `pt_BR`:

| Voz | Licença do conjunto de dados | Obrigação |
|---|---|---|
| `faber`, `cadu`, `jeff` | CC0 | registrar a origem |
| `edresson` | CC BY 4.0 | **atribuição** nos créditos do jogo e em `CREDITOS.md` |

- Guardar o *model card* de cada voz usada e conferir a licença do modelo, não
  só a dos dados.
- Voz sintética pode soar sem emoção para crianças. Ouça antes de adotar.

### Poucas vozes, muitos personagens

O Piper tem só 3–4 vozes `pt_BR` e, **até onde sabemos, são masculinas** (os
*model cards* não informam; confirmar ouvindo). Não cobrem Elara, Lira, a
curandeira e os demais. Proposta:

| Papel | Versão provisória (Piper) | Versão final proposta |
|---|---|---|
| Narrador e sistema | `faber` | gravação humana |
| Mestre Thalion | `cadu`, ritmo mais lento | gravação humana |
| Kael | `jeff` | gravação humana |
| Morgath | `edresson` ou `cadu` com efeito leve | gravação humana |
| Elara, Lira, curandeira | só texto | gravação humana (vozes femininas) |
| Calouro, soldado, seguidor, servo | reaproveitar as vozes acima, com variação leve de ritmo e tom | 1–2 pessoas dublando vários |
| Criaturas, bonecos, espectros, livros | sem fala: sons (`SFX-08`) | igual |

Alterar o tom de uma voz masculina para parecer feminina tende a soar
artificial; não recomendamos.

**Gravação humana:** autorização por escrito para usar a voz no jogo; para
menores, do responsável legal (preferir adultos). Guardar a autorização fora do
repositório público.

**Fluxo:** roteiro em `assets/dados/roteiro/` (texto é a fonte) → gerar ou
gravar → aparar silêncio e normalizar o volume (mesmo nível em todas) → OGG →
ouvir tudo: pronúncia de nomes próprios, clareza, tom.

## Música e efeitos sonoros

Músicas **calmas e mágicas**; efeitos de magia, poções e criaturas. Origem, em
ordem: criado no projeto, CC0 com licença conferida, encomendado com
direitos por escrito. Loops sem estalo; volumes em barramentos separados
(música, efeitos, voz, interface) com controle nos ajustes, e música mais baixa
durante falas. Implementação: skill `flutter_scene-audio` (efeitos com
`loadClip`, música e voz com `loadStreamedClip`).

## Cutscenes

Decidido pelo design: cenas em tempo real **dentro do próprio jogo**, com os
modelos 3D dos personagens (roteiro `.json` com câmera, animações, falas e
legendas), reaproveitando cenários. Não há vídeo pré-renderizado. Propostas:
curtas (15–30 s), com legenda, botão de pular e opção de rever.

## Perguntas educativas

Texto original, sem copiar provas ou livros. Formato proposto:

```json
{
  "id": "PRG-01-001",
  "materia": "portugues",
  "dificuldade": 1,
  "enunciado": "Complete: A coruja ___ à noite.",
  "alternativas": ["voa", "voam", "voamos", "voais"],
  "correta": 0,
  "explicacao": "\"A coruja\" é uma só, então o verbo fica no singular."
}
```

- Público de **7 a 12 anos**: é uma faixa larga. Proposta: níveis pelo campo
  `dificuldade`, com a [BNCC](https://basenacionalcomum.mec.gov.br/) como guia;
  frases curtas e leitura em voz alta para quem está começando a ler.
- Temas em [desafios](../desafios.md). Cada pergunta tem até **60 segundos**, que
  só correm com o jogo aberto e sem pausa.
- `explicacao` é obrigatória e curta: aparece sempre que a criança erra.
- Um teste automatizado deve conferir: IDs únicos, índice `correta` válido,
  alternativas sem repetição, explicação preenchida, quantidade mínima por fase.
- Revisão de conteúdo por agente diferente **e**, antes de publicar, por uma
  pessoa da área de educação.
- "Ervas mágicas" e "remédios naturais": deixar claro que são do mundo do jogo e
  nunca ensinar a preparar ou ingerir plantas reais.

## Checklist de aceite

- [ ] ID e nome de arquivo conforme o inventário
- [ ] Linha em `assets/CREDITOS.md` com origem e licença
- [ ] Dentro das metas, ou exceção anotada
- [ ] Visto ou ouvido no jogo (emulador ou aparelho)
- [ ] Sem semelhança com obra existente
- [ ] Validado por quem não produziu; status atualizado no inventário
