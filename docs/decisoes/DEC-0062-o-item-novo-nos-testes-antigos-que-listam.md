---
id: DEC-0062
titulo: O item novo nos testes antigos que listam — o teste de uma task passada que lista valores, campos ou linhas ganha o item que a task acrescenta sem novo ok; tirar ou mudar o que ele já confere continua com o Arthur
data: 2026-12-08
status: aceita
decidido_por: Arthur (F-229 §1)
fontes: [F-179, F-223, F-227, F-229]
substitui:
substituida_por:
---

# DEC-0062 — O item novo nos testes antigos que listam: o teste de uma task passada que lista valores, campos ou linhas ganha o item que a task acrescenta sem novo ok; tirar ou mudar o que ele já confere continua com o Arthur

## Contexto

Um teste de uma task passada guarda uma regra que já foi decidida. Mudá-lo pede a liberação do Arthur, como na TASK-12.1 (F-179 §1) e na TASK-12.5, em que a DEC-0061 §3 liberou 9 testes pelo nome e disse: "Um teste antigo fora desta lista pede um novo ok do Arthur" (F-223 §2; F-227 §1).

Parte desses testes não guarda uma regra de jogo: guarda uma lista. Os valores aceitos de uma opção, com a mensagem de erro que os cita; os campos do estado; as linhas do cabeçalho do replay. Quando a task acrescenta um item à lista, o teste antigo reprova o item novo, e a task para à espera de um ok que não muda nada do que o teste já conferia:

- **Na TASK-12.5,** o revisor da rodada 3 pediu mudanças porque um teste antigo fixa, letra por letra, a mensagem do `--dummy` sem o `lights`. O implementer devolveu NEEDS_CONTEXT, e a mensagem ficou sem o modo novo até o Arthur responder (F-229, contexto).
- **Na TASK-12.7,** o plano já previa a mesma pergunta para dois testes: o dos campos do lutador, que ganha o `ko_tick` e o `fell_tick`, e o do cabeçalho do replay, que ganha as linhas `match` (F-229, contexto).

## Opções consideradas

1. **A regra de pé:** o teste antigo que lista itens ganha o item que a task acrescenta sem novo ok. Tirar ou mudar o que ele já confere continua com o Arthur, e o revisor confere que só entrou o item novo. A escolhida.
2. **Pedir o ok a cada caso,** como a DEC-0061 §3 manda hoje. Protege mais, mas para a task numa pergunta cuja resposta é sempre a mesma, e a TASK-12.7 pararia de novo (F-229, contexto).
3. **Liberar qualquer mudança nos testes antigos quando a regra da task muda.** É o mais leve, mas abre a porta para afrouxar uma conferência sem ninguém ver, contra o "never weaken a check" (`AGENTS.md`, "Tests and the gate").

## Decisão

Decidida pelo Arthur em 08/12/2026: "sim, sim, simmmm" (F-229 §1), seguindo a recomendação do Claude.

1. **O que é um teste que lista:** um teste de uma task passada que confere, item por item, um conjunto fechado: os valores aceitos de uma opção e a mensagem de erro que os cita, os campos do estado, as linhas ou chaves do cabeçalho do replay, as colunas de um rastro.
2. **O que entra sem novo ok:** o item que a task acrescenta pelos critérios dela ou por uma DEC aceita, escrito como os outros itens da lista e no lugar em que a lista o põe. Uma frase que cita a lista muda só o necessário para caber o item: "on, off, guard_break or block" passa a "on, off, guard_break, block or lights".
3. **O que continua pedindo o ok do Arthur:** tirar um item, mudar um item que o teste já conferia, trocar uma comparação exata por uma mais frouxa, ou mexer em qualquer outra coisa do teste. Um teste que, além de listar, conferia um comportamento segue a regra de antes no que não for a lista.
4. **Quem confere:** quem acrescenta o item diz isso no relatório, com o arquivo e a linha. O revisor abre o diff do teste antigo e confere que só entrou o item novo, e que é o item que a task acrescenta.

## Consequências

- **A DEC-0061 §3** continua valendo para os 9 testes liberados e para o resto. A frase do novo ok ganha esta exceção, anotada no índice das decisões, sem mudar o texto da DEC aceita.
- **Na TASK-12.5,** a mensagem do `--dummy` ganha o `lights` em `main/launch_options.gd`, e o teste antigo dela, em `test/main/launch_options_test.gd`, ganha o mesmo item.
- **Na TASK-12.7,** a pergunta 2 do plano cai: o teste dos campos do lutador e o do cabeçalho ganham os itens novos por esta regra.
- **O revisor e o implementer** (`.claude/agents/`) ganham a regra: o implementer pode acrescentar o item, e o revisor confere o diff do teste antigo.
- **O risco aceito** é um item novo errado entrar num teste antigo sem o Arthur ver. O item vem dos critérios da task, e o revisor e o portão o conferem.

## Revisitar se

- Um item que entrou por esta regra mudar algo que o Arthur queria ter decidido.
- O revisor achar, mais de uma vez, um teste em que lista e comportamento não se separam.
