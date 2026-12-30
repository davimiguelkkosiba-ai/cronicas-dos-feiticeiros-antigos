# TODO

Fluxo de cada atividade em [docs/desenvolvimento/processo.md](docs/desenvolvimento/processo.md).

## Atividade atual: Fase 1 completa — A Chegada à Academia

**Objetivo:** a criança escolhe um personagem, aprende os controles, anda pela
Academia em 3D, conhece os colegas e o Mestre Thalion, completa frases, distribui
pontos e vê a cena final, com o progresso salvo no celular.

**Fora desta atividade:** vozes, música, efeitos sonoros, caixas de recompensa,
combate, poções, feitiços, tocar no chão para andar, repetir a fase, Fase 2.

### Decisões do responsável (30/12/2026)
1. O jogador escolhe entre **Elara, Lira e Kael** (atributos de
   `docs/personagens/`); os outros dois são colegas (NPCs).
2. Só perde **2 de Velocidade** quando os **60 s acabam**: redistribui os pontos à
   mão, vê a explicação e recebe outra pergunta. Errar mostra a explicação curta.
   O tempo para ao pausar, sair ou fechar.
3. Progressão lenta: **+1 ponto a cada 2 acertos**, **+2 por fase**. Subir +1 custa
   1 ponto até o valor 10, 2 até 20 e 3 acima. Vida e Mana sobem de 5 em 5. No
   máximo 3 resets por hora. Todos os números em um só arquivo.
4. Escopo: o objetivo acima, com modelos 3D provisórios e originais feitos no
   Blender.

### Suposições (regra mais simples; o responsável pode mudar em `regras.dart`)
- O custo olha o valor **de destino** (10→11 custa 2). Em Vida e Mana, cada passo
  de 5 usa a mesma tabela, contando **passos comprados** (1º ao 10º: 1 ponto; 11º
  ao 20º: 2; depois: 3), pois já começam acima de 20.
- Tempo esgotado: Velocidade −2 e +2 pontos livres. Velocidade nunca fica abaixo
  de 1; só voltam os pontos realmente perdidos.
- Reset: devolve todos os pontos gastos e zera as compras; **não** desfaz a
  Velocidade perdida (o ponto já foi devolvido). Janela móvel de 1 hora.
- O desafio termina com **4 acertos** ou **8 perguntas**, o que vier antes: ninguém
  fica preso. Os +2 da fase entram ao terminar o desafio, para gastar na tela de
  atributos antes da cena final.
- Dificuldade de 1 a 3: começa em 1, sobe ao acertar, desce ao errar ou esgotar o
  tempo. Não perguntamos a idade (nenhum dado da criança).
- Tela deitada. Em tablet o Android pode ignorar isso: em pé também não pode
  estourar.

### Fatos levantados
- `hook/build.dart` já converte todo `.glb` de `assets/`; carrega-se com
  `loadScene('assets/...glb')`. O caminho deve ser **literal constante** (o build
  rastreia as chamadas). Não listar os `.glb` no `pubspec.yaml`.
- Testado: Blender 5.3.1 com `-b --factory-startup --python` exporta `.glb` sem
  MCP, e duas execuções geram arquivos idênticos. Frente em **-Y** no Blender vira
  **+Z** no glTF, a frente que o `flutter_scene` espera.
- O exportador marca `doubleSided: true` se o material não usar *backface culling*.
- `package:flutter_scene/kit.dart` já tem `VirtualJoystick`; para cima é **Y
  negativo**. `SceneView` tem `autoTick`, `cameraBuilder` e
  `onTick(Duration, double)`.
- `Node.lookAt(alvo, modelFront: true)` vira a frente +Z do modelo para o alvo;
  `Node.getChildByName` procura nos descendentes.
- Os testes de PC não têm GPU: 3D fica fino e é injetado nas telas.
- Save: único pacote novo, `shared_preferences` ^2.5.5 (flutter.dev, BSD-3, sem
  permissão no manifesto, Android e iOS, já em cache). Não é só o `path_provider`
  que traz `jni`: o `shared_preferences_android` 2.5.5 também depende de `jni` 1.3.0
  e acrescenta `libdartjni.so`, sem permissões novas (aceito).
  A documentação avisa que a gravação pode ser assíncrona e que não serve para
  dado crítico: por isso guardamos **duas cópias** atrás de uma interface.
- Disco com cerca de 6 GB livres. Só há emulador (`dev_api36`), sem aparelho.

### Regras para os executores
- Onda seguinte só depois do laudo da anterior. Dentro da onda, paralelo.
- **Em paralelo não rode `tools\qualidade.ps1`** (disputa `coverage/` e um teste
  temporário). Rode `dart format`, `flutter analyze` e `flutter test` só dos seus
  arquivos. O validador roda os portões completos no fim da onda.
- Nomes, assinaturas e caminhos abaixo são contrato: não renomeie. Faltou algo,
  pare e informe. Pode acrescentar membros privados.
- `lib/dominio/` não importa Flutter, `dart:ui` nem `dart:io`; relógio e sorteio
  entram por parâmetro. Classes imutáveis (exceto `MundoAcademia`): cada ação
  devolve um objeto novo; ação inválida lança `StateError`; JSON inválido,
  `FormatException`.
- Identificadores em português sem acento; textos na tela com acento. Imports
  relativos em `lib/`.
- Antes de compilar para Android, confira se há 3 GB livres. Nada de baixar SDK,
  imagem de emulador ou modelo.

### Contrato: domínio (`lib/dominio/`)

```dart
// regras.dart — ÚNICO lugar com números de jogo
abstract final class Regras {
  static const tempoPorPergunta = Duration(seconds: 60);
  static const perdaDeVelocidade = 2, velocidadeMinima = 1;
  static const acertosPorPonto = 2, pontosPorFase = 2;
  static const passoVidaMana = 5;
  static const resetsPorJanela = 3, janelaDeReset = Duration(hours: 1);
  static const acertosParaConcluir = 4, maximoDePerguntas = 8;
  static const dificuldadeMaxima = 3;
  static int custo(int nivel); // <=10: 1; <=20: 2; acima: 3
}

// personagem.dart
enum Atributo { forca, velocidade, destreza, inteligencia, vida, mana }
//   String rotulo; String descricao; int passo (5 em vida e mana, 1 no resto)
enum Personagem { elara, lira, kael }
//   String nome ('Elara'); String nomeCompleto; String descricao;
//   Map<Atributo, int> iniciais; List<Personagem> get colegas (ordem do enum)

// ficha.dart
class FichaAtributos {
  FichaAtributos.nova(Personagem personagem);
  FichaAtributos.fromJson(Map<String, Object?> json);
  final Personagem personagem;
  final int pontosDisponiveis, pontosGastos, velocidadePerdida;
  final Map<Atributo, int> passos;   // passos comprados
  final List<DateTime> resets;       // UTC
  int valor(Atributo a);             // inicial + passos*passo - perdida
  int custoDeSubir(Atributo a);
  bool podeSubir(Atributo a);
  FichaAtributos subir(Atributo a);
  FichaAtributos ganharPontos(int quantidade);
  FichaAtributos perderPorTempo();
  int resetsRestantes(DateTime agora); // ignora datas no futuro
  FichaAtributos resetar(DateTime agora);
  Map<String, Object?> toJson();
}

// pergunta.dart
class Pergunta { // id, materia, dificuldade, enunciado, alternativas, correta, explicacao
  Pergunta.fromJson(Map<String, Object?> json);
}
List<Pergunta> lerPerguntas(String json);

// roteiro.dart
enum Falante { narrador, jogador, elara, lira, kael, thalion }
class Fala {
  final Falante quem; final String texto;
  String nomePara(Personagem jogador);  // narrador: ''; thalion: 'Mestre Thalion'
  String textoPara(Personagem jogador); // troca {jogador} pelo nome
}
class Roteiro {
  Roteiro.fromJson(Map<String, Object?> json);
  final List<Fala> chegada, thalionEspera, thalionDesafio, cenaFinal;
  final Map<Personagem, List<Fala>> colegas;
  final Map<String, String> dicas; // andar, conversar, thalion, desafio, atributos
}

// desafio.dart
enum SituacaoPergunta { respondendo, certa, errada, tempoEsgotado }
class Desafio {
  Desafio.novo(List<Pergunta> banco, Random sorteio);
  Desafio.fromJson(Map<String, Object?> json, List<Pergunta> banco);
  final Pergunta pergunta; final SituacaoPergunta situacao;
  final Duration restante; final int? escolhida;
  final int acertos, erros, temposEsgotados, dificuldade;
  final List<String> usadas;            // ids, inclui a atual; não repete
  bool get terminou;                    // sem pergunta aberta e 4 acertos ou 8 usadas
  bool get tudoCerto;                   // erros == 0 && temposEsgotados == 0
  Desafio passarTempo(Duration delta);  // só em respondendo; em 0 vira tempoEsgotado
  Desafio responder(int indice);
  final int? velocidadeTirada;           // perda real ao esgotar; opcional no JSON
  Desafio comVelocidadeTirada(int quantidade);
  Desafio proxima(List<Pergunta> banco, Random sorteio); // fora de respondendo
  Map<String, Object?> toJson();        // pergunta por id, restante em ms
}

// progresso.dart
enum EtapaFase1 { chegada, colegas, thalion, desafio, atributos, cenaFinal, concluida }
class Progresso {
  static const versao = 1;
  Progresso.novo(Personagem personagem);
  Progresso.fromJson(Map<String, Object?> json, List<Pergunta> banco);
  final FichaAtributos ficha; final EtapaFase1 etapa;
  final Set<Personagem> conhecidos; final Desafio? desafio;
  final int acertosTotais; final Set<int> fasesConcluidas;
  Progresso terminarChegada();               // chegada -> colegas
  Progresso conhecer(Personagem colega);     // os 2 conhecidos -> thalion
  Progresso iniciarDesafio(List<Pergunta> banco, Random sorteio); // thalion -> desafio
  Progresso passarTempo(Duration delta);     // aplica a perda UMA vez, ao esgotar
  Progresso responder(int indice);           // +1 ponto a cada 2 acertosTotais
  Progresso continuarDesafio(List<Pergunta> banco, Random sorteio);
      // próxima pergunta ou, se terminou, +2 pontos e desafio -> atributos
  Progresso trocarFicha(FichaAtributos ficha); // em atributos ou concluida
  Progresso confirmarAtributos();            // atributos -> cenaFinal
  Progresso terminarCenaFinal();             // cenaFinal -> concluida, fase 1 feita
  Map<String, Object?> toJson();             // inclui 'versao'
}
```

`desafio` continua preenchido depois de terminar, para a recomendação de
Inteligência. No `fromJson`, versão desconhecida ou valor fora do limite é
`FormatException`. Pergunta removida do banco, ou respondida e com gabarito
trocado depois, descarta o desafio sem perder o jogo: no meio dele volta à etapa
`thalion`; depois dele a etapa fica.

### Contrato: mundo da Academia (`lib/dominio/mundo_academia.dart`)

Metros. `x` positivo à direita, `z` positivo na direção da câmera, chão em `y = 0`,
sem degraus. Ângulo `direcao = atan2(dx, dz)`: 0 olha para +Z.

| O quê | Valor |
|---|---|
| Salão | x de -8 a 8, z de -12 a 12; sem teto e **sem parede em z = 12** (a câmera fica lá) |
| Área onde se anda | x de -5 a 5 (a câmera não entra nas colunas), z de -10,5 a 11 |
| Início do jogador | (0, 9), olhando para -Z; raio 0,4; 3 m/s |
| Colegas (`personagem.colegas`) | 1º em (-4, 2), 2º em (4, -1), olhando para +Z; raio 0,5 |
| Thalion | (0, -8), olhando para +Z; raio 0,5 |
| Colunas (raio 0,5) | x = -6 e 6; z = 8, 3, -2, -7; fora da área onde se anda |
| Distância para conversar | 2 m, vale o mais próximo |
| Câmera ao jogar | olho = jogador + (0; 4,5; 6,5); alvo = jogador + (0; 1,2; -1) |
| Cena final | lado a lado, todos para +Z (a câmera): jogador (-0,8; -7,2), colegas (-2,2; -6,8) e (2,2; -6,8), Thalion (0,8; -7,4); em 12 s o olho vai de (-2,5; 3,4; 2,5) a (0; 2,5; 1,5), alvo (0; -0,9; -7), o que deixa as figuras acima da caixa de fala; depois para |

```dart
enum Figura { elara, lira, kael, thalion }
class EstadoFigura { double x, z, direcao; bool andando; }
class MundoAcademia {
  MundoAcademia(Personagem jogador);
  final Personagem jogador;
  Figura get figuraDoJogador;
  Map<Figura, EstadoFigura> get figuras; // as 4
  double get distanciaAndada;
  Figura? get proxima;                   // com quem dá para conversar
  bool movimentoReduzido;                // cena final: câmera já na posição final
  void definirEntrada(double dx, double dz); // -1..1; limita o tamanho a 1
  void avancar(double dt);               // dt limitado a 0,1 s; desliza nos obstáculos
  void iniciarCenaFinal();
  ({double x, double y, double z}) get olho;
  ({double x, double y, double z}) get alvo;
}
```

### Contrato: conteúdo (`assets/dados/`)

`perguntas/fase_01.json`: lista no formato de
[produção](docs/assets/producao.md#perguntas-educativas), ids `PRG-01-001` a
`PRG-01-024`, 8 por dificuldade (1: 7–8 anos; 2: 9–10; 3: 11–12), lacuna `___`, 4
alternativas. `roteiro/fase_01.json`:

```json
{
  "versao": 1,
  "chegada": [{"quem": "narrador", "texto": "..."}],
  "colegas": {"elara": [], "lira": [], "kael": []},
  "thalionEspera": [], "thalionDesafio": [], "cenaFinal": [],
  "dicas": {"andar": "", "conversar": "", "thalion": "", "desafio": "", "atributos": ""}
}
```

(As listas vazias acima são preenchidas com falas no mesmo formato.)

Falas de até 140 caracteres, 2 a 5 por conversa. Em `colegas.X` falam `X` e
`jogador`; na cena final, só `narrador`, `thalion` e `jogador`. Os textos servem
para qualquer escolha: use `{jogador}` e evite marcar gênero. Não revele a origem
de Elara, o segredo de Kael nem o de Thalion. A cena final anuncia a aula de
poções (Fase 2).

### Contrato: modelos (`tools/blender/` → `assets/modelos/`)

| Arquivo | Altura | Aparência provisória |
|---|---|---|
| `personagens/elara.glb` | 1,50 m | roupa roxa, cabelo castanho comprido |
| `personagens/lira.glb` | 1,45 m | roupa verde, cabelo ruivo em dois coques |
| `personagens/kael.glb` | 1,60 m | roupa azul-escura, cabelo preto curto |
| `personagens/thalion.glb` | 1,80 m | túnica azul com dourado, barba e cabelo brancos |
| `cenarios/f01_academia.glb` | paredes de 5 m | piso claro, tapete roxo (x de -1,5 a 1,5), colunas, estantes nas laterais (abs(x) > 7,2), vitrais e estandartes na parede de z = -12 |

- Personagem: nó `raiz` na origem, entre os pés, com filhos `corpo`, `cabeca`
  (que tem o filho `rosto`), `braco_e`, `braco_d`, `perna_e`, `perna_d`; origem de cada um na articulação
  (pescoço, ombro, quadril) para o código girar. Sem esqueleto nem animação.
- Frente em -Y no Blender. Escala aplicada (1,1,1). Cores no Principled BSDF, sem
  textura; *backface culling* ligado; sem câmera nem luz.
- Limites: personagem 5 mil triângulos, 2 materiais por parte e 300 KB; cenário 20
  mil triângulos, 10 materiais, **uma malha por material** e 1,5 MB.
- Sem faces sobrepostas no mesmo plano: tapete 2 cm acima do piso, peças
  encostadas sem se cruzar. No mapa, `x` = X e `z` = -Y do Blender.

### Contrato: dados, telas e 3D

```dart
// lib/dados/repositorio_progresso.dart
abstract interface class RepositorioProgresso {
  Future<Progresso?> ler();            // null: sem jogo ou as duas cópias inválidas
  Future<void> gravar(Progresso p);    // em fila, na ordem das chamadas
  Future<void> apagar();
}
// lib/dados/repositorio_local.dart: SharedPreferencesAsync, JSON em 'progresso' e,
// antes de sobrescrever, a cópia anterior válida em 'progresso_anterior'
class RepositorioLocal implements RepositorioProgresso {
  RepositorioLocal(List<Pergunta> banco, {SharedPreferencesAsync? preferencias});
}
// lib/dados/conteudo.dart
class Conteudo {
  const Conteudo({required this.perguntas, required this.roteiro});
  static Future<Conteudo> carregar(AssetBundle pacote);
}
// lib/telas/jogo_controle.dart
class JogoControle extends ChangeNotifier {
  JogoControle({required RepositorioProgresso repositorio, required this.conteudo,
      Random? sorteio, DateTime Function()? agora});
  final Conteudo conteudo;
  final Random sorteio; final DateTime Function() agora;
  Progresso? get progresso;
  Future<void> carregar();
  Future<void> novoJogo(Personagem p);
  void atualizar(Progresso Function(Progresso) mudanca, {bool salvar = true});
  Future<void> salvar(); // falha ao gravar não derruba o jogo
}

// lib/telas/ — só recebem dados e avisam por callback
// tema.dart: ThemeData temaDoJogo(); BotaoJogo({texto, icone, aoTocar}) com 48 dp ou mais;
//            PainelJogo({child})
TituloTela({required bool temJogo, required VoidCallback aoContinuar,
    required VoidCallback aoNovoJogo}) // com jogo salvo, confirma antes de apagar
EscolhaTela({required ValueChanged<Personagem> aoEscolher, required VoidCallback aoVoltar})
DialogoPainel({required List<Fala> falas, required Personagem jogador,
    required VoidCallback aoTerminar, VoidCallback? aoPular})
DesafioTela({required Desafio desafio, required String dica, required bool pausado,
    required ValueChanged<Duration> aoPassarTempo, required ValueChanged<int> aoResponder,
    required VoidCallback aoContinuar, required VoidCallback aoPausar,
    required VoidCallback aoRetomar})
AtributosTela({required FichaAtributos ficha, required String dica,
    required bool recomendarInteligencia, required DateTime Function() agora,
    required ValueChanged<FichaAtributos> aoResetar,
    required ValueChanged<FichaAtributos> aoConfirmar})

// lib/telas/fase1_tela.dart
typedef ConstrutorCena = Widget Function(MundoAcademia mundo,
    {required bool ativa, required ValueChanged<double> aoTique});
Fase1Tela({required JogoControle controle, required ConstrutorCena cena,
    required VoidCallback aoSair})

// lib/cena3d/academia_vista.dart — só desenha; não decide nada
AcademiaVista({required MundoAcademia mundo, required bool ativa,
    required ValueChanged<double> aoTique}) // aoTique(dt) no onTick; autoTick = ativa
```

### Entregas

**Onda 1 — base**

| # | Entrega | Quem | Arquivos | Aceite | Estado |
|---|---|---|---|---|---|
| 1A | Regras, personagens, ficha, pergunta e roteiro | executor (sonnet) | `lib/dominio/{regras,personagem,ficha,pergunta,roteiro}.dart`, `test/dominio/` (um teste por arquivo), `test/apoio/exemplos.dart` (24 perguntas e roteiro de exemplo) | testes: atributos iguais aos docs; custo em 10/11, 20/21 e no 10º/11º passo de Mana; Velocidade no mínimo; 4º reset recusado e liberado após 1 h; reset não desfaz a perda; JSON de ida e volta e inválido | concluída |
| 1B | Perguntas, roteiro, `pubspec.yaml` (pastas `assets/dados/perguntas/` e `assets/dados/roteiro/`, `shared_preferences: ^2.5.5`) | executor (sonnet) | `assets/dados/`, `pubspec.yaml`, `pubspec.lock`, `test/conteudo/fase_01_test.dart` | teste lê os JSON e confere: 24 ids únicos, 8 por nível, `correta` válida e variada, 4 alternativas diferentes, só uma aceitável, explicação de até 160 caracteres, chaves e tamanho das falas | concluída |
| 1C | Modelos provisórios por script | executor (sonnet) | `tools/blender/{comum,personagens,academia}.py`, `tools/blender/gerar.ps1`, `assets/modelos/`, `test/assets/modelos_test.dart` | `gerar.ps1` acha o Blender, recria os 5 arquivos idênticos e falha se o Python falhar; o teste lê os `.glb` sem Blender e confere nós, altura, triângulos, materiais, tamanho e `doubleSided` ausente; prévias renderizadas fora do repositório e vistas | concluída |
| V1 | Validação da onda 1 | validador (sonnet) | somente leitura | portões passam; português e gabarito das 24 perguntas conferidos um a um; sem segredo revelado; modelos sem semelhança com obra existente | aprovado |

**Onda 2 — regras da fase e telas simples** (depende de 1A)

| # | Entrega | Quem | Arquivos | Aceite | Estado |
|---|---|---|---|---|---|
| 2A | Desafio e progresso | executor (sonnet) | `lib/dominio/{desafio,progresso}.dart`, `test/dominio/{desafio,progresso}_test.dart` | testes: 60 s exatos; perda aplicada uma só vez, inclusive após salvar e ler; termina com 4 acertos e com 8 perguntas; não repete; pontos 1 a cada 2 acertos e +2 uma vez; ação fora de etapa falha; save corrompido e versão desconhecida | concluída |
| 2B | Mundo da Academia | executor (sonnet) | `lib/dominio/mundo_academia.dart`, `test/dominio/mundo_academia_test.dart` | testes: não sai da área, não chega às colunas, não atravessa personagem, desliza, diagonal não é mais rápida, `proxima` a 2 m, câmera no início e no fim da cena | concluída |
| 2C | Tema, título, escolha e diálogo | executor (sonnet) | `lib/telas/{tema,titulo_tela,escolha_tela,dialogo_painel}.dart`, `test/telas/` (mesmos nomes), `test/apoio/tela.dart` (monta a tela em um tamanho e escala de fonte) | sem estouro em 640x360, 360x640 e 1280x800, com fonte 1,0 e 2,0; botões com rótulo de semântica; novo jogo pede confirmação; diálogo avança por toque e termina uma vez | concluída |
| V2 | Validação da onda 2 | validador (sonnet) | somente leitura | portões passam; `lib/dominio/` sem Flutter; testes falhariam sem a regra | aprovado |

**Onda 3 — dados, desafio, atributos e 3D** (depende das ondas 1 e 2)

| # | Entrega | Quem | Arquivos | Aceite | Estado |
|---|---|---|---|---|---|
| 3A | Conteúdo, save e controle | executor (sonnet) | `lib/dados/`, `lib/telas/jogo_controle.dart`, `test/dados/`, `test/telas/jogo_controle_test.dart`, `test/apoio/repositorio_memoria.dart` | testes: lê os JSON reais; cópia principal corrompida usa a anterior; as duas corrompidas dão `null`; gravações em ordem; erro ao gravar não derruba | concluída |
| 3B | Tela do desafio | executor (sonnet) | `lib/telas/desafio_tela.dart`, `test/telas/desafio_tela_test.dart` | `Ticker` conta só em `respondendo` e sem pausa (salto máximo de 1 s por quadro); dica antes da 1ª pergunta sem gastar tempo; pausado mostra a pergunta, trava as respostas e oferece "Continuar"; acerto e erro com ícone e texto, não só cor; ao esgotar, explica a perda de Velocidade; mesmos tamanhos de tela de 2C | concluída |
| 3C | Tela de atributos | executor (sonnet) | `lib/telas/atributos_tela.dart`, `test/telas/atributos_tela_test.dart` | mostra valor, custo e pontos; "Desfazer" volta só o que não foi confirmado; reset pede confirmação, mostra quantos restam, chama `aoResetar` na hora e limpa o "Desfazer"; recomenda Inteligência quando pedido; desabilitar o reset quando pontosGastos == 0; mesmos tamanhos | concluída |
| 3D | Academia em 3D | executor (sonnet) | `lib/cena3d/{academia_cena,academia_vista}.dart` | `loadScene` com caminhos literais; posição e `lookAt` vindos do `MundoAcademia`; pernas e braços balançam ao andar; luz direcional sem sombra em tempo real; nenhum objeto criado por quadro sem necessidade; carregando e erro com texto e "Tentar de novo"; libera a cena no `dispose` | concluída |
| V3 | Validação da onda 3 | validador (sonnet) | somente leitura | portões passam; manifesto sem permissão nova; 3D sem regra de jogo | aprovado com ressalvas (corrigidas em 4A) |

**Onda 4 — integração**

| # | Entrega | Quem | Arquivos | Aceite | Estado |
|---|---|---|---|---|---|
| 4A | Fase 1 jogável do título ao fim | executor (sonnet) | `lib/telas/fase1_tela.dart`, `lib/app.dart`, `lib/main.dart`, `test/telas/fase1_tela_test.dart`, `test/widget_test.dart`; apaga `lib/game/` | ver abaixo | concluída (achados de V4 corrigidos; aguarda nova validação) |
| 4B | Docs, créditos e inventário (depois de 4A) | executor-simples (haiku) | `AGENTS.md` (pastas do código), `assets/CREDITOS.md`, `docs/assets/{inventario,producao}.md`, `docs/desenvolvimento/{qualidade,boas-praticas-mobile}.md`, `tools/comum.ps1` | PER-01 a 04, CEN-01, DIR-03 e perguntas registrados como provisórios, "criado no projeto"; como gerar os modelos; cobertura mínima **sobe** para a medida menos 5 pontos, nunca desce; links válidos | concluída |
| V4 | Validação final | validador (sonnet) | somente leitura | portões com `-Sonar`; roteiro abaixo no emulador, com capturas; o que não der para ver fica como "não verificado" | reprovada (SonarQube); corrigida na atividade abaixo |

Aceite de 4A:
- Fluxo por `EtapaFase1`: chegada → andar (dica até 1,5 m) → conversar com os dois
  colegas → Thalion (antes disso, `thalionEspera`) → desafio → atributos → cena
  final com "Pular" → tela "Fim da Fase 1", com acesso aos atributos.
- Joystick embaixo à esquerda, "Conversar" à direita quando `proxima` existe, pausa
  no alto. O joystick some e zera em diálogo, desafio e pausa.
- Sair do primeiro plano pausa e salva; ao voltar, continua pausado até tocar em
  "Continuar". Salva também a cada mudança de etapa e pergunta e a cada 5 s de
  pergunta, não a cada quadro.
- Modo imersivo (barras do sistema escondidas), reaplicado ao voltar ao app.
- Fechar no meio de uma pergunta e reabrir: mesma pergunta e mesmo tempo restante.
- Voltar do Android: na fase abre a pausa; na escolha volta ao título; no título sai.
- Redução de movimento do sistema liga `movimentoReduzido`.
- `ativa` é falso no desafio, nos atributos e na pausa.
- Teste de tela com cena falsa percorre a fase inteira nas três escolhas de
  personagem e confere a restauração do tempo.

Ressalvas de V3 corrigidas em 4A: toque duplo no "Continuar" da pausa do desafio
não passa adiante; `novoJogo` apaga as duas cópias antes de gravar, para o jogo
descartado não voltar.

Cuidados para 4A (laudo de V2):
- Recomendação de Inteligência: use `desafio?.tudoCerto`.
- Com os dois colegas já conhecidos, não chame `conhecer` de novo.
- Dê ao `DialogoPainel` uma `Key` por conversa. Ele ignora toques por 300 ms a
  cada fala nova: nos testes, faça `pump` desse tempo antes de tocar.
- `novoJogo` precisa tolerar chamada repetida (3A e 4A).

Roteiro de V4 no emulador: jogar com cada personagem; errar, deixar o tempo acabar,
pausar, ir para a tela inicial do Android e matar o app no meio de uma pergunta;
conferir frente dos modelos, colisão, tremulação de faces, leitura e toque. O
desempenho em aparelho físico fica como **não medido**.

## Atividade: processo, portões de qualidade e plano de assets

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

## Atividade: corrigir os achados da V4 (reprovada no SonarQube)

| # | Entrega | Quem | Aceite | Estado |
|---|---|---|---|---|
| A | Hotspots de aleatório inseguro, sem enfraquecer o portão | executor | `qualidade.ps1 -Sonar` passa | concluída (aguarda V) |
| B | Enquadramento da cena final; desafio pausado sem cortes; atributos visíveis na escolha; texto de perda de Velocidade correto; modo imersivo; salvar o tempo periodicamente | executor | testes de tela e capturas no emulador | concluída (aguarda V) |
| C | Docs: PRG-01 com 24 perguntas, estados do TODO, créditos | executor | conferido | concluída (aguarda V) |
| V | Validação no emulador | validador | sem pendências graves ou médias | concluída (validada) |

## Próximas atividades

Seguem as etapas do [roadmap](roadmap.md). A etapa 1 (planejamento) está
concluída.

### Etapa 2: desenvolvimento básico
Atributos, primeiro desafio, salvamento, Academia, controles e tutorial estão na
atividade atual; marque aqui quando ela for aceita.

- [ ] Depois da Fase 1: vozes, música e efeitos; caixas de recompensa; tocar no chão
      para andar; pontos ganhos em combate; modelos 3D definitivos.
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
- [ ] Vozes: só a narração ou todos os personagens? Sintéticas ou gravadas?
- [ ] Se o jogador escolher Lira ou Kael, Elara continua sendo, como colega, a
      única que decifra as Crônicas? (Proposta: sim. Não trava a Fase 1; decidir
      antes de escrever as próximas.)
- [ ] Confirmar as suposições de regra da Fase 1 (custo de Vida e Mana, 4 acertos
      ou 8 perguntas, tela deitada). Não travam a implementação.
- [ ] Varinha exigida para abrir porta pode depender de sorte na caixa de
      recompensa? (Proposta: não, garantir por outro caminho.)
- [ ] Fases secretas (quantas, onde, o que dão) e conteúdo do pós-jogo.
- [ ] A estrela de seis pontas nos estandartes pode ser lida como símbolo
      religioso. Manter ou trocar?
- [ ] Voltar o relógio do aparelho permite resetar os pontos sem o limite de 3
      por hora (`ficha.dart`). Como tratar?
