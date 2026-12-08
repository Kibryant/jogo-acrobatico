---
id: TASK-12.5
title: 'A matriz de posição: o golpe que desce, a parede e o gancho sem mãos'
status: Done
assignee: []
created_date: '2026-10-27 22:02'
updated_date: '2026-12-08 18:31'
labels:
  - jogo
milestone: m-2
dependencies:
  - TASK-12.4
  - TASK-12.16
parent_task_id: TASK-12
ordinal: 32000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
### Por quê
Cada lugar com uma força e uma fraqueza (pilar 2): no ar, só o leve, que desce em 45°, um por pulo, e nenhuma defesa; na parede e na puxada do gancho, nada, porque as mãos estão ocupadas; um golpe derruba da parede e solta o gancho (`combate.md`, "A matriz de posição"; Q-14; escolha do Arthur na rodada 2 do desenho do duelo, F-174 §2; DEC-0050). O golpe da parede é o pulo da parede seguido do leve no ar, e a soltura do gancho também abre o golpe no ar (DEC-0053; F-181). É a acrobacia virando jogada no combate (pilar 3).

### Perguntas em aberto
Nenhuma. A matriz está no `combate.md`, com o golpe por pulo da DEC-0053. O plano no tick passou por duas lentes adversariais, o desenho e o código, e as três perguntas que sobraram foram respondidas pelo Arthur (F-223).

### Escolhas a confirmar
Confirmadas pelo Arthur, cada uma pela recomendação do Claude (F-223 §2):
- A parede espera o golpe: com um golpe em curso ou numa postura, encostar numa parede não começa a corrida; ela começa quando as mãos se soltam, se o corpo ainda estiver encostado e rápido (a regra das mãos, DEC-0050).
- O boneco que encadeia leves, `--dummy=lights`, um leve a cada 33 ticks, para o critério 7.
- A reescrita, a partir do papel, dos testes de tasks passadas que codificam a regra antiga: o leve que não saía no pulo, a contagem de golpes e o resumo do replay.

### Fora do escopo
- O bot que usa a parede e o gancho (outra filha, depois do duelo sentido). O gancho em gente. O golpe próprio do gancho, que fica para os estilos (Q-52). A arma de fogo na parede e no gancho (o marco das armas).

### O que você vai aprender
- "No ar ninguém se defende" como regra entre os dois modos, não como caso especial de cada defesa.
- Um modo comprometido (parede, gancho) terminado por um fato de fora dele: o golpe que chega.
- Um limite por voo guardado como carimbo: o golpe no ar contra o último impulso.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Quando o jogador aperta o leve no ar, o golpe sai com o arco inclinado 45° para baixo, e pousar durante o ativo ou a recuperação não o corta.
- [x] #2 Quando o jogador aperta o carregado, a quebra, a guarda ou o parry no ar, nada sai, e o aperto espera na vaga do buffer pelos 150 ms.
- [x] #3 Quando um golpe toca quem está no ar, ele pega sem defesa possível, o tranco começa e o corpo segue a trajetória; a quebra não agarra quem está no ar.
- [x] #4 Quando o jogador está na corrida na parede ou na puxada do gancho, nenhum ataque nem defesa sai, e o aperto espera na vaga.
- [x] #5 Quando um golpe toca quem está na corrida na parede, a corrida acaba e o corpo cai no ar com o tranco; quando toca quem está na puxada, o gancho solta com o tranco e a recarga conta da soltura.
- [x] #6 Quando a cena da matriz roda na SyncTest com o rollback de 7 ticks, com um golpe no ar, um na parede e um na puxada, nenhum campo diverge.
- [x] #7 Quando o Arthur joga com o `--dummy=lights`, ele pula da parede e dá o golpe que desce no boneco, e leva um golpe na parede e na puxada para sentir o preço.
- [x] #8 Quando o jogador dá o leve no ar, outro leve no ar só sai depois do próximo pulo: o pulo do chão ou a queda de uma beirada, o pulo duplo, o pulo da parede ou a soltura do gancho dão um golpe cada, e o aperto antes disso espera na vaga do buffer pelos 150 ms (DEC-0053).
- [x] #9 Quando o jogador pula da parede e aperta o leve, o golpe que desce sai no voo do pulo da parede; quando solta o gancho e aperta, sai no voo da soltura; e nenhum dos dois sai durante a corrida na parede nem durante a puxada (DEC-0053).
- [x] #10 Quando o jogador dá o golpe que desce, a espada e o rastro mostram a lâmina 45° abaixo da mão em cada fase, e a queda da parede e a soltura pelo golpe se veem no tick em que acontecem (F-139).
- [x] #11 Quando o corpo encosta numa parede com um golpe em curso, numa postura, no tranco ou preso no agarrão, a corrida não começa; ela começa quando as mãos se soltam, se o corpo ainda estiver encostado e com a velocidade de entrada (F-223 para o golpe em curso; DEC-0061 para o resto).
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Critérios de aceite verificados
- [x] #2 Teste automatizado para toda regra do núcleo (core/)
- [x] #3 Diário da sessão escrito e glossário atualizado
- [x] #4 Mudanças registradas em docs/mudancas.md
<!-- DOD:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Critérios 7 e 10: o Arthur jogou 1 min 20 s no --dummy=lights (sozinho-20261208-122514), levou o golpe na corrida na parede (tick 1.543) e na puxada (tick 2.463), deu 5 golpes que descem e aprovou: "gostei demais, deu bom" (F-228). Os outros nove, pelo revisor da rodada 3, com o portão verde (2.861 casos).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
A matriz de posição no tick (DEC-0061): o leve apertado no ar sai como o golpe que desce, um por impulso; no ar não há defesa; na parede e na puxada não sai ataque nem defesa, e o golpe levado ali derruba da parede e solta o gancho; a parede espera as mãos livres (F-223). O --dummy=lights põe o boneco que encadeia leves sem gastar stamina (F-227 §1), e o cabeçalho do replay ganhou a chave dummy, aprovada pelo Arthur (F-229 §1). O teste antigo da mensagem do --dummy ganhou o lights pela DEC-0062, a regra nova dos testes que listam itens. O Arthur jogou e aprovou: "gostei demais, deu bom" (F-228). O critério 3 da DoD, o diário, fica para o fim da sessão 25.
<!-- SECTION:FINAL_SUMMARY:END -->
