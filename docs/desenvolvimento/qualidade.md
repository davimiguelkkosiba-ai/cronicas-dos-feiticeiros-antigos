# Portões de qualidade

```powershell
powershell -ExecutionPolicy Bypass -File tools\qualidade.ps1          # sempre
powershell -ExecutionPolicy Bypass -File tools\qualidade.ps1 -Sonar   # antes de commit/PR
```

O script não reescreve o código e termina com erro se algum portão falhar.

| Portão | Exige | Como corrigir |
|---|---|---|
| Formatação | `lib`, `test`, `hook` formatados | `dart format lib test hook` |
| Análise estática | nada apontado (`analysis_options.yaml`, modo estrito) | skill `dart-run-static-analysis` |
| Testes e cobertura | testes passando e cobertura mínima de `lib/` (`$CoberturaMinimaPadrao` em `tools/comum.ps1`) | skills `dart-add-unit-test`, `dart-collect-coverage` |
| Código duplicado | [PMD CPD](https://pmd.github.io/pmd/pmd_userdocs_cpd.html), blocos de 100 tokens ou mais | extrair o trecho comum |
| SonarQube (`-Sonar`) | Quality Gate `Cronicas`: nenhum apontamento, hotspots revisados, cobertura, duplicação até 3%, testes passando | ver o painel |

O PMD não tem regras para Dart: dele só se usa o CPD.

**Não enfraqueça o portão para passar** (baixar a cobertura, `// ignore`, apagar
teste). Exceção precisa de justificativa escrita no código ou no TODO.md.

## Requisitos
- Flutter no PATH.
- **Java** no PATH, para o PMD (ele é baixado em `.ferramentas/` na primeira vez).
- **Docker** aberto, só para `-Sonar`.

## SonarQube
Servidor próprio deste projeto (`docker-compose.sonar.yml`), em
<http://127.0.0.1:9010>, com o plugin
[sonar-flutter](https://github.com/insideapp-fr/sonar-flutter). Não reaproveite
nem altere o Sonar de outros projetos da máquina.

A senha e o token são gerados na primeira execução e ficam em
`.sonar-local.json`, fora do git.

```powershell
powershell -ExecutionPolicy Bypass -File tools\sonar.ps1 -Parar   # analisa e desliga o servidor
docker compose -f docker-compose.sonar.yml down -v               # apaga o histórico; apague também .sonar-local.json
```

## No GitHub
`.github/workflows/qualidade.yml` roda os portões em cada Pull Request, **sem o
Sonar**, que é local.

## O que os portões não cobrem
- **Visual e 3D:** os testes de PC não têm GPU. Ver no emulador ou aparelho
  (skill `flutter_scene-verification-loop`).
- **Desempenho:** medir conforme [desempenho](desempenho.md).
- **Segurança:** `/security-review` e a lista de [segurança](seguranca.md).
- **Fluxos completos:** skill `flutter-add-integration-test` (ainda não há testes
  de integração).

## Testes unitários
Regras de jogo em Dart puro têm teste, incluindo os casos de borda (atributo no
mínimo, tempo no limite, save corrompido). Correção de defeito começa por um
teste que falha. Ver [testes no Flutter](https://docs.flutter.dev/testing/overview).
