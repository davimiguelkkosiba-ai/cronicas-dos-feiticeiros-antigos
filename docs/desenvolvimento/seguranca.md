# Segurança e privacidade

O público é infantil. A regra é **não coletar nada**: o que não existe não vaza.
Isto é um guia de engenharia, não parecer jurídico; antes de publicar, confira os
textos oficiais vigentes.

## Referências oficiais

| Tema | Fonte |
|---|---|
| LGPD (art. 14 trata de crianças e adolescentes) | [Lei 13.709/2018](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm) |
| ECA Digital: em vigor desde 17/03/2026; trata de jogos, loot boxes, publicidade, perfilamento e padrões protetivos | [Lei 15.211/2025](https://www.planalto.gov.br/ccivil_03/_ato2023-2026/2025/lei/L15211.htm) |
| Google Play, política de Famílias | [Ajuda do Play Console](https://support.google.com/googleplay/android-developer/answer/9893335) |
| Google Play, seção Segurança dos dados | [Ajuda do Play Console](https://support.google.com/googleplay/android-developer/answer/10787469) |
| Apple: categoria Kids (diretrizes 1.3 e 5.1.4) | [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) |
| Verificação de segurança mobile | [OWASP MASVS](https://mas.owasp.org/MASVS/) |
| Segurança no Flutter e no Android | [Flutter](https://docs.flutter.dev/security), [Android](https://developer.android.com/privacy-and-security/security-tips) |

## Regras do projeto

**Privacidade**
- Sem anúncios, analytics, rastreadores, contas, chat, compras ou caixas de
  recompensa pagas. Qualquer um desses exige decisão explícita do responsável
  pelo projeto e revisão destas políticas.
- O nome do personagem não pede nome real; na primeira versão o progresso fica só
  no aparelho.
- A lojas exigem política de privacidade publicada: fazer antes do lançamento.

**Backup e rede** (`android/app/src/main/AndroidManifest.xml`)
- `allowBackup="false"`: o progresso **não** tem cópia na nuvem do Android;
  desinstalar ou trocar de aparelho pode perdê-lo. Decisão a confirmar pelo
  responsável ([TODO](../../TODO.md)). Em alguns aparelhos a transferência direta
  entre celulares ainda pode copiar os dados
  ([Auto Backup](https://developer.android.com/identity/data/autobackup)).
- `usesCleartextTraffic="false"`: sem HTTP sem criptografia.

**Servidor futuro (Java ou PHP)**
O design prevê salvar na nuvem para recuperar o jogo em outro aparelho. Isso muda
o "não coletar nada" e, antes de começar, exige: decisão sobre como identificar o
jogador sem dados pessoais da criança, consentimento do responsável legal
(LGPD, art. 14), HTTPS, validação no servidor do que o app envia, forma de apagar
os dados, permissão `INTERNET` e atualização da política de privacidade e do
formulário de Segurança dos dados.

**Permissões**
- O app de release não pede nenhuma, nem `INTERNET`. Ao adicionar um pacote,
  confira o manifesto final (*Merged Manifest* no Android Studio).

**Segredos**
- Keystore, `key.properties`, senhas, tokens e `.env` nunca vão para o git nem
  para prompts, logs ou capturas. Confira o `.gitignore` antes de criar o arquivo.
- Se um segredo vazar, troque-o: apagar o commit não basta.
- Não existe segredo dentro do app: tudo que é embarcado pode ser extraído.

## Caixas de recompensa

O [design](../itens.md) prevê ganhar poções e itens em caixinhas aleatórias. Regra
do projeto: elas **nunca podem ser vendidas** por dinheiro, nem por moeda ou item
comprado com dinheiro, nem liberadas por anúncio.

- A [Lei 15.211/2025](https://www.planalto.gov.br/ccivil_03/_ato2023-2026/2025/lei/L15211.htm)
  proíbe caixas de recompensa em jogos para crianças ou de acesso provável por
  elas (art. 20) e as define como aquisição **mediante pagamento** (art. 2º, IV).
- A [política de Pagamentos da Play](https://support.google.com/googleplay/android-developer/answer/9858738)
  exige divulgar as chances quando itens aleatórios são **comprados**.
- A [política de Famílias](https://support.google.com/googleplay/android-developer/answer/9893335),
  consultada em dez/2026, não cita loot boxes, mas restringe jogos de azar,
  inclusive simulados. Evite aparência de cassino (roleta, caça-níquel).

Essa leitura é de engenharia: confira os textos vigentes antes de publicar.

**Release**
- Assinatura própria, com [Play App Signing](https://developer.android.com/studio/publish/app-signing)
  e cópia de segurança da chave. **Pendente:** o release ainda usa a chave de
  depuração e não pode ser publicado.
- Ofuscar e guardar os símbolos de cada versão
  ([ofuscação](https://docs.flutter.dev/deployment/obfuscate)):
  `flutter build appbundle --obfuscate --split-debug-info=build/simbolos/<versão>`.
  Ofuscação dificulta a leitura; não protege segredos.
- Sem logs com dados do jogador e sem telas ou atalhos de depuração.

**Código e dependências**
- Dependência nova: conferir autor, manutenção, licença, permissões e coleta de
  dados. Versionar o `pubspec.lock`; acompanhar com `flutter pub outdated`.
- Dados lidos de arquivo (save, fases) são validados; corrompido não derruba o app.

**Ferramentas de desenvolvimento**
- O MCP `blender` executa Python na sua máquina: não rode código que você não
  entende e salve o `.blend` antes. A telemetria fica desligada no `.mcp.json`.
- Ferramentas de IA para voz, imagem ou modelo: não enviar dado pessoal nem voz de
  pessoa real sem autorização, e conferir se a licença permite uso comercial.
- Skills de terceiros são instruções que o agente obedece: leia antes de instalar.

## Antes de publicar
- [ ] Manifesto final sem permissões desnecessárias.
- [ ] Nenhum SDK que colete dados.
- [ ] Assinatura de release e símbolos guardados.
- [ ] Política de privacidade, formulário de Segurança dos dados, classificação
      indicativa e declaração de público-alvo preenchidos e verdadeiros.
- [ ] `/security-review` sem pendências e portões passando.
