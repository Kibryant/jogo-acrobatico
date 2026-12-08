---
id: F-229
titulo: O Arthur aprova a linha dummy no cabeçalho do replay, a regra de pé para os testes antigos que listam itens e o merge da TASK-12.5 com o CI verde (sessão 25, 08/12/2026)
recebido_em: 2026-12-08
como: Resposta do Arthur, por texto, no terminal da sessão 25, às três decisões feitas depois de ele jogar a TASK-12.5 (F-228). Texto como chegou, sem correção.
status: vigente
substituida_por:
---

> Contexto, escrito pelo agente: o revisor da rodada 3 da TASK-12.5 deu como cumpridos os critérios que dependiam só do código e pediu mudanças por duas coisas que só o Arthur decide. Uma era a chave nova `dummy` no cabeçalho do replay, que muda o formato. A outra era o teste de uma task passada que fixa, letra por letra, a mensagem de erro do `--dummy` ("--dummy is on, off, guard_break or block, not %s", em `test/main/launch_options_test.gd`), que ficava sem o `lights` e estava fora dos 9 testes antigos liberados (DEC-0061 §3). O implementer devolveu NEEDS_CONTEXT em vez de decidir. As três decisões foram estas, cada uma com a recomendação do agente:
> 1. **A linha `dummy` no cabeçalho do replay.** O agente tirou a linha `dummy=lights` de uma cópia da sessão do Arthur (F-228). O tocador montou o boneco de sempre, no lugar de sempre, e o estado se separou da sessão no tick 0: no replay falso, 4 corridas na parede em vez de 9 e 2 ganchos em vez de 1. Com a linha, os 4.799 ticks bateram. O exemplo do mundo dele foi o `random.seed()` do Python, do mesmo tipo do `seed=0` que o cabeçalho já guarda. Recomendação: sim.
> 2. **Uma regra de pé para os testes antigos que listam itens.** Quando uma task acrescenta um valor, um campo ou uma linha, o teste antigo que lista esses itens ganha o item novo sem pedir o ok do Arthur. Tirar ou mudar o que ele já confere continua com o Arthur, e o revisor confere que só entrou o item novo. Os exemplos foram três. Na TASK-12.5, a mensagem do `--dummy` ganha o `lights`. Na TASK-12.7, o teste dos campos do lutador ganha o `ko_tick` e o `fell_tick`, e o teste do cabeçalho ganha as linhas `match`. O exemplo do mundo dele foi acrescentar `'lights'` a um `type Dummy = 'on' | 'off' | 'block'` do TypeScript, o que não quebra quem já usava, enquanto tirar um membro quebra. Recomendação: sim, com uma DEC curta.
> 3. **O merge da TASK-12.5.** Com a 1 e a 2 respondidas, o agente fecha a task, roda o portão de novo e faz a revisão final, sobe o PR e faz o merge quando o CI passar, como na TASK-12.16 (F-224). Recomendação: sim.

## §1 — A resposta

"sim, sim, simmmm"
