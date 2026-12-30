# Boas práticas de jogo para celular

Práticas adotadas pelo projeto. O que é exigência de loja ou lei está em
[segurança](seguranca.md); números de desempenho, em [desempenho](desempenho.md).

## Arquitetura
- Camadas separadas: regras em Dart puro, estado, telas e renderização 3D
  ([arquitetura no Flutter](https://docs.flutter.dev/app-architecture)).
- Regras determinísticas: relógio e sorteio entram por parâmetro, para testar.
- Fases, perguntas e falas são **dados**, não código.
- Estilo: [Effective Dart](https://dart.dev/effective-dart).
- Dependência nova só quando necessária, mantida e com licença compatível.

## Ciclo de vida do celular
- Ao ir para segundo plano: pausar jogo, áudio e animações; salvar o progresso.
- Ligação, notificação ou bateria fraca não podem custar progresso.
- Na primeira versão o progresso é salvo **no celular**; depois haverá um
  servidor (Java ou PHP). O código de save fica atrás de uma interface para isso.
- O save tem número de versão e sobrevive a atualização e a arquivo corrompido.
- O cronômetro de 60 s só corre com o jogo aberto: pausar, fechar ou sair o
  congela. Guarde o **tempo restante**, não a hora em que a pergunta começou.
- O jogo funciona **sem internet**.

## Telas e toque
- Respeitar área segura, recortes e proporções variadas, inclusive tablet.
- Controle por **joystick virtual ou toque na tela**.
- Controles ao alcance dos polegares, com alvos grandes (pelo menos 48 dp) e
  retorno visual e sonoro.
- Botão/gesto de voltar do Android tem comportamento definido em toda tela.

## Para crianças
- Frases curtas, ícones junto do texto e narração em voz.
- Errar ensina: **explicação curta** sempre, sem humilhar nem travar o avanço.
- Até 60 s por pergunta, sem ansiedade desnecessária; **tutorial inicial
  completo** e jogável.
- As caixas de recompensa do [design](../itens.md) são só ganhas jogando,
  **nunca vendidas** ([segurança](seguranca.md#caixas-de-recompensa)).
- Sem mecânicas de pressão ou vício (contagem para voltar, notificação
  insistente).
- Links externos e ajustes sensíveis só atrás de uma barreira para responsáveis.

## Acessibilidade
- Legendas para toda fala; volumes separados de música, efeitos e voz.
- Não depender só de cor; respeitar o tamanho de fonte e redução de movimento.
- Rótulos de semântica em botões
  ([acessibilidade no Flutter](https://docs.flutter.dev/ui/accessibility)).

## Textos e idioma
pt-BR primeiro. Textos fora dos widgets, para permitir outros idiomas depois.

## Publicação
- [Android](https://docs.flutter.dev/deployment/android): AAB assinado,
  [nível de API exigido pela Play](https://developer.android.com/google/play/requirements/target-sdk)
  e suporte a [páginas de 16 KB](https://developer.android.com/guide/practices/page-sizes).
- [iOS](https://docs.flutter.dev/deployment/ios): exige macOS, Xcode e conta de
  desenvolvedor Apple. Até lá, evite código só de Android em `lib/` e, ao
  adicionar um pacote, confira se suporta iOS.
- Testar em faixas fechadas antes de publicar e acompanhar o
  [Android vitals](https://developer.android.com/topic/performance/vitals).
- Guia de [otimização de jogos](https://developer.android.com/games/optimize).
