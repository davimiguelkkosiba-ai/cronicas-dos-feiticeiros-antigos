---
name: validar-entrega
description: Valida uma entrega (código, personagem, som, voz, texto, desenho) com um agente independente antes de aceitá-la. Use sempre que um executor terminar ou antes de dizer que algo está pronto.
---

# Validar entrega

1. Marque a entrega como `em validação` no `TODO.md`.
2. Abra o agente `validador`, **nunca** o mesmo que executou nem um fork seu.
   Informe a linha do TODO, o critério de aceite e os caminhos alterados. Não
   passe suas conclusões, para não viciar o laudo.
3. REPROVADO: marque `reprovado`, devolva o laudo a um executor e valide de novo.
   Depois de duas reprovações, volte ao `planejador`.
4. APROVADO: confira os itens "não verificado" (veja a cena no aparelho ou peça a
   uma pessoa). Só então marque `aceito`.
5. Confirme que docs, testes e `assets/CREDITOS.md` foram atualizados.
6. Antes de commit ou Pull Request, rode
   `powershell -ExecutionPolicy Bypass -File tools\qualidade.ps1 -Sonar`.

Ao informar o usuário, diga o que foi verificado e o que não foi.
