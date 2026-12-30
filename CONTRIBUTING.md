# Como contribuir

## 1. Preparar o computador (Windows 10/11)

Reserve **pelo menos 15 GB livres**.

```powershell
git clone <endereço deste repositório>
cd cronicas-dos-feiticeiros-antigos
powershell -ExecutionPolicy Bypass -File tools\setup.ps1
```

O script instala o que faltar (Git, uv, um JDK para o detector de código
duplicado, Flutter stable, Android Studio), baixa as dependências e configura o
plugin do Claude Code. Para modelagem 3D, acrescente `-ComBlender`. As licenças
do Android são exibidas para você ler e aceitar.

Se o Android Studio for instalado agora, abra-o, conclua o assistente e rode o
script de novo. Se o script avisar que faltam as Command-line Tools, instale-as em
*SDK Manager → SDK Tools → Android SDK Command-line Tools (latest)* e rode-o mais
uma vez. Se avisar que há outro Flutter no PATH da máquina, remova essa entrada
(exige administrador): ela tem prioridade sobre a que o script adiciona.

O script **não** instala:

| Programa | Para quê |
|---|---|
| [Claude Code](https://claude.com/claude-code) | trabalhar com agentes (opcional; instale antes do script) |
| [Docker Desktop](https://www.docker.com/products/docker-desktop/) | SonarQube local (`-Sonar`); o script avisa se faltar |

Em **Linux ou macOS**, instale Flutter 3.50.4+, Android Studio, um JDK e uv, e rode
`flutter pub get`. O Sonar local só foi preparado para Windows.
Compilar para iPhone exige macOS com Xcode.

## 2. Compilar e executar

No aparelho, ative *Opções do desenvolvedor → Depuração USB*. Ou use um emulador
criado no Android Studio (*Device Manager*).

```powershell
flutter devices
flutter run --enable-flutter-gpu
```

A tela inicial mostra um cubo roxo girando: o 3D está funcionando. Para medir
desempenho, use um aparelho físico com `--profile`
([desempenho](docs/desenvolvimento/desempenho.md)).

## 3. Trabalhar com o Claude Code

1. Abra um terminal **na pasta do projeto** e rode `claude`.
2. Confirme a confiança na pasta e aprove o plugin `dart-flutter` e o servidor
   `blender`.
3. Confira com `/mcp`, `/plugin` e `/agents`.

Já vêm no projeto:

| Recurso | Onde | Para quê |
|---|---|---|
| Regras para agentes | `AGENTS.md` (incluído por `CLAUDE.md`) | carregadas em toda sessão |
| Agentes `planejador`, `executor`, `executor-simples`, `validador` | `.claude/agents/` | planejar, executar e validar |
| Skills `nova-atividade`, `validar-entrega` | `.claude/skills/` | conduzir o processo |
| Skills `flutter_scene-*` | `.claude/skills/` | 3D |
| Plugin `dart-flutter`: skills oficiais e MCP do Dart | `.claude/settings.json` | código e testes |
| MCP `blender` | `.mcp.json` | modelagem |

Para o Blender: abra-o, ligue o add-on *MCP for Blender* em
*Edit → Preferences → Add-ons* e, na vista 3D, tecla `N` → *Start MCP Server*.
Salve o `.blend` antes: o MCP executa Python dentro do Blender.

Outros agentes também devem ler o `AGENTS.md`.

## 4. Fazer uma mudança

1. Crie um ramo a partir de `main`.
2. Siga o [processo](docs/desenvolvimento/processo.md): registrar no
   [TODO.md](TODO.md), planejar, executar e **pedir validação a quem não fez**.
   No Claude Code, peça a mudança e use `/nova-atividade`.
3. Atualize testes unitários e docs na mesma mudança.
4. Passe pelos [portões](docs/desenvolvimento/qualidade.md):

   ```powershell
   powershell -ExecutionPolicy Bypass -File tools\qualidade.ps1 -Sonar
   ```

5. Abra um Pull Request descrevendo o que mudou, o que não foi verificado e, se
   for visual, com uma captura.

Nunca envie keystore, senha, token ou `.env`
([segurança](docs/desenvolvimento/seguranca.md)).

Para criar assets, veja o [inventário](docs/assets/inventario.md) e a
[produção](docs/assets/producao.md); registre origem e licença em
[assets/CREDITOS.md](assets/CREDITOS.md).

## Regras da comunidade

1. Respeite a história e os personagens originais.
2. Não copie personagens, nomes ou marcas de outras obras.
3. Sempre comente o que você alterou.
4. Teste antes de enviar.

Para propor uma ideia, abra uma **Issue**; para enviar alterações, um **Pull Request**.
