---
name: nova-atividade
description: Inicia uma atividade de desenvolvimento ou correção neste jogo (registrar no TODO.md, planejar e delegar a execução). Use sempre que pedirem uma funcionalidade, correção, personagem, cenário, som, voz, texto ou desenho.
---

# Nova atividade

Processo completo: `docs/desenvolvimento/processo.md`.

1. Leia o `TODO.md`. Se houver atividade em andamento nos mesmos arquivos, avise
   antes de continuar.
2. Peça ao agente `planejador` a estratégia e o registro no `TODO.md`. Passe o
   pedido, o que já foi conferido e os caminhos relevantes. Nada é editado antes
   desse registro.
3. Havendo pergunta em aberto que só o responsável pode decidir, pergunte.
4. Delegue cada entrega a `executor` ou `executor-simples`, conforme o plano, com
   a linha do TODO, os arquivos e o critério de aceite. Paralelize só o que não
   compartilha arquivos. Marque o estado `em andamento`.
5. Ao terminar cada entrega, use a skill `validar-entrega`.

Não execute você o que foi delegado. Tarefa de uma linha continua precisando do
registro no TODO.md e da validação, mas o plano pode ser curto.
