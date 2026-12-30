# Créditos dos recursos

Registre aqui cada modelo, som, voz, texto ou imagem adicionado, no mesmo commit,
inclusive o que for criado no projeto. Regras em
[docs/assets/producao.md](../docs/assets/producao.md).

- **ID:** o do [inventário](../docs/assets/inventario.md).
- **Origem:** URL exata da página de download, ou "criado no projeto".
- **Atribuição:** texto que a licença exige mostrar no jogo (`—` se nenhuma).
- **Método:** ferramenta ou pessoa (Blender, Piper + voz, gravação, IA + serviço)
  e alterações feitas no original.

| ID | Arquivo | Autor | Origem | Licença | Atribuição | Método e alterações | Validado por |
|---|---|---|---|---|---|---|---|
| PER-01 | `assets/modelos/personagens/elara.glb` | Projeto (script Blender) | criado no projeto | própria do projeto ([licença](../licença.md)) | — | Blender 5.3.1 por `tools/blender/personagens.py`, via `tools/blender/gerar.ps1`. **Provisório**: sem textura, cores no Principled BSDF | V1 (validador): aprovado. Visto no emulador (dev_api36); aceite final pendente |
| PER-02 | `assets/modelos/personagens/kael.glb` | Projeto (script Blender) | criado no projeto | própria do projeto ([licença](../licença.md)) | — | Blender 5.3.1 por `tools/blender/personagens.py`, via `tools/blender/gerar.ps1`. **Provisório**: sem textura, cores no Principled BSDF | V1 (validador): aprovado. Visto no emulador (dev_api36); aceite final pendente |
| PER-03 | `assets/modelos/personagens/lira.glb` | Projeto (script Blender) | criado no projeto | própria do projeto ([licença](../licença.md)) | — | Blender 5.3.1 por `tools/blender/personagens.py`, via `tools/blender/gerar.ps1`. **Provisório**: sem textura, cores no Principled BSDF | V1 (validador): aprovado. Visto no emulador (dev_api36); aceite final pendente |
| PER-04 | `assets/modelos/personagens/thalion.glb` | Projeto (script Blender) | criado no projeto | própria do projeto ([licença](../licença.md)) | — | Blender 5.3.1 por `tools/blender/personagens.py`, via `tools/blender/gerar.ps1`. **Provisório**: sem textura, cores no Principled BSDF | V1 (validador): aprovado. Visto no emulador (dev_api36); aceite final pendente |
| CEN-01 | `assets/modelos/cenarios/f01_academia.glb` | Projeto (script Blender) | criado no projeto | própria do projeto ([licença](../licença.md)) | — | Blender 5.3.1 por `tools/blender/academia.py`, via `tools/blender/gerar.ps1`. **Provisório**: uma malha por material, sem textura | V1 (validador): aprovado. Visto no emulador (dev_api36); aceite final pendente |
| DIR-03 | `assets/dados/roteiro/fase_01.json` | Projeto (texto escrito por agente) | criado no projeto | própria do projeto ([licença](../licença.md)) | — | Falas da chegada, dos colegas e de Thalion, em JSON, a partir da Fase 1 do TODO.md e de `docs/personagens/`. **Provisório**: falta revisão de conteúdo | V1 (validador): português das falas. Falas vistas no emulador (dev_api36); aceite final pendente |
| PRG-01 | `assets/dados/perguntas/fase_01.json` | Projeto (texto escrito por agente) | criado no projeto | própria do projeto ([licença](../licença.md)) | — | 24 perguntas originais de português (3 níveis de 8), com gabarito e explicação curta, em JSON. **Provisório**: falta revisão pedagógica (ver [produção](../docs/assets/producao.md#perguntas-educativas)) | V1 (validador): gabarito e português conferidos um a um. Revisão pedagógica pendente |
