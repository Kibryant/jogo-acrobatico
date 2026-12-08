---
id: TASK-13.1
title: 'Por que o portão roda 7,5 vezes mais devagar neste PC que no CI'
status: To Refine
assignee: []
created_date: '2026-12-08 18:26'
labels:
  - base
dependencies: []
parent_task_id: TASK-13
ordinal: 43000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
### Por quê
No push da TASK-12.5, os mesmos 2.861 casos levaram 11 min 30 s neste PC e 1 min 32 s no CI do GitHub, com o mesmo comando (F-230, contexto). No relatório daqui, nenhum caso leva menos de 15 ms, 90 % levam 66 ms ou mais, até os de pura conta, e a soma dos casos dá 374 s dos 690 s da rodada: o resto fica fora dos casos. Desde 05/12, toda suíte ficou ~1,7 vez mais lenta, sem teste novo pesado. A espera por quadro do Godot sem tela não explica: zerá-la deixou a suíte da mira nos mesmos 10,5 s.

### Perguntas em aberto
- Onde vai o tempo: entre os casos, na carga das suítes, no disco (o antivírus do Windows lendo cada arquivo?) ou no relógio do Windows?

### Escolhas a confirmar
- Qualquer mudança no Windows, como uma exclusão no antivírus ou o plano de energia, é do Arthur.

### Fora do escopo
- Trocar o gdUnit4.

### O que você vai aprender
- Como medir antes de mexer, e por que o mesmo teste roda tão diferente em dois PCs.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Quando a investigação termina, um relatório diz onde vão os segundos do portão neste PC, com a medida de cada suspeito.
- [ ] #2 Quando a causa é achada e o conserto não depende de uma escolha do Arthur, o portão deste PC fica mais rápido, e a medida de antes e de depois fica registrada.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Critérios de aceite verificados
- [ ] #2 Teste automatizado para toda regra do núcleo (core/)
- [ ] #3 Diário da sessão escrito e glossário atualizado
- [ ] #4 Mudanças registradas em docs/mudancas.md
<!-- DOD:END -->
