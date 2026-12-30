# Desempenho

Meça em **modo profile, em aparelho físico** (de preferência um modesto).
Tempos em debug ou em emulador não valem
([desempenho no Flutter](https://docs.flutter.dev/perf/ui-performance)).

```powershell
flutter run --profile --enable-flutter-gpu
```

No DevTools, aba *Performance*, veja se o gargalo é a thread de UI (Dart) ou a de
raster (GPU). Corrija o que mediu, não o que supõe. Para a cena 3D, use a skill
`flutter_scene-performance`.

## Metas do projeto

São metas nossas, não exigência de loja. Revise com medições reais.

| Item | Meta |
|---|---|
| Quadro | 30 qps estáveis (33,3 ms) no aparelho de referência; 60 qps (16,6 ms) onde der |
| Abertura fria | até 5 s para a primeira tela jogável |
| Memória | sem crescer a cada troca de fase |
| Tamanho | registrar o do AAB a cada versão; investigar salto não explicado |
| Bateria | sem aquecer de forma incômoda em 20 minutos de jogo |

O aparelho de referência ainda precisa ser definido e anotado aqui. Os orçamentos
de malha, textura e áudio estão em [produção de assets](../assets/producao.md).

## Quadro
- Nada pesado em `build()` nem no laço do quadro; evite alocar objetos por quadro.
- `const` nos widgets e reconstrução só do que muda
  ([boas práticas](https://docs.flutter.dev/perf/best-practices)).
- Trabalho longo (ler e converter dados) fora da thread de UI (`Isolate.run`).
- Na cena 3D, limite chamadas de desenho (instâncias, malhas unidas), sombras e
  pós-processamento.

## Memória
- Carregar por fase e liberar ao sair; `dispose` em controladores, áudio e streams.
- Texturas no menor tamanho que fica bom na tela: elas pesam mais que o arquivo.

## Tamanho do app
- `flutter build appbundle --analyze-size --target-platform android-arm64`
  ([guia](https://docs.flutter.dev/perf/app-size)).
- Comprimir áudio e texturas, remover asset sem uso.
- Conferir o [limite de tamanho da Play](https://support.google.com/googleplay/android-developer/answer/9859372)
  antes de adicionar muito áudio ou vídeo. Os vídeos de transição são melhores
  renderizados no motor do que embarcados como arquivo.

## Bateria
- Parar renderização, temporizadores e áudio em segundo plano.
- Em telas paradas (menus, pergunta), não redesenhar a cena 3D sem necessidade.
- Ver [consumo de energia no Android](https://developer.android.com/topic/performance/power).

## Ao entregar algo que pesa
Anote no TODO.md o aparelho, o tempo de quadro antes e depois e o tamanho do app.
Sem aparelho disponível, escreva que **não foi medido**.
