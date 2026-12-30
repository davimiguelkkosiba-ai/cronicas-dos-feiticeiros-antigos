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
| Testes e cobertura | testes passando e pelo menos **91%** das linhas de `lib/` (`$CoberturaMinimaPadrao` em `tools/comum.ps1`; medido: 96,5%, com 239 testes) | skills `dart-add-unit-test`, `dart-collect-coverage` |
| Código duplicado | [PMD CPD](https://pmd.github.io/pmd/pmd_userdocs_cpd.html), em `lib/` e `test/`, blocos de 100 tokens ou mais | extrair o trecho comum |
| SonarQube (`-Sonar`) | Quality Gate próprio `Cronicas`, sobre o código inteiro: nenhum apontamento, hotspots 100% revisados, cobertura mínima de 91%, duplicação até 3%, testes sem falhas nem erros | ver o painel |

O PMD não tem regras para Dart: dele só se usa o CPD. O SonarQube **não detecta
duplicação em Dart**: a condição de 3% não protege o código Dart, quem faz isso é
só o CPD.

A cobertura inclui todo arquivo de `lib/`: o script cria um teste temporário que
importa todos eles e o apaga ao terminar.

**Não enfraqueça o portão para passar** (baixar a cobertura, `// ignore`, apagar
teste). Exceção precisa de justificativa escrita no código ou no TODO.md.

## Requisitos
- Flutter no PATH.
- **Java** no PATH, para o PMD (ele é baixado em `.ferramentas/` na primeira vez).
- **Docker** aberto e Windows, só para `-Sonar` (`tools/sonar.ps1` recusa outros
  sistemas).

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
`.github/workflows/qualidade.yml` foi preparado para rodar os portões em cada
Pull Request (Ubuntu, Flutter 3.50.4, Java 21), **sem o Sonar**, que é local.
**Ainda nunca foi executado:** confira o resultado no primeiro Pull Request.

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
