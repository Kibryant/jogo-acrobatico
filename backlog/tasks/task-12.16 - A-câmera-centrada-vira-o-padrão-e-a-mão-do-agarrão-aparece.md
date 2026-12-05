---
id: TASK-12.16
title: A câmera centrada vira o padrão
status: In Progress
assignee: []
created_date: '2026-11-18 17:46'
updated_date: '2026-12-05 17:00'
labels: []
dependencies: []
parent_task_id: TASK-12
ordinal: 42000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
### Por quê
O Arthur jogou as duas câmeras da TASK-12.15 e ficou com a centrada como padrão, como no GunZ (F-220; DEC-0059). Com ela, a mira ficou a menos de 0,07 m do alvo nos três golpes, contra 0,18 a 0,34 m com o ombro. Esta task troca o padrão nos dados e no lançamento. A mão do agarrão, que some atrás do corpo com a câmera centrada (F-220), espera o manequim (TASK-12.9): o Arthur prefere ver se a pose resolve antes de decidir um detalhe que talvez nem seja preciso (F-222).

### Perguntas em aberto
Nenhuma.

### Escolhas a confirmar
Confirmada pelo Arthur (F-222): `camera_v0.tres` e `movement_v0.tres` passam a ter ombro 0 e subida 0,6; os números do ombro vão para `camera_shoulder.tres` e `movement_shoulder.tres`, com `--camera=shoulder` só no Sozinho.

### Fora do escopo
- A mão do agarrão visível com a câmera centrada: espera o manequim (TASK-12.9; F-222).
- O manequim e as animações (TASK-12.9; TASK-12.10).
- Ajustar a subida, a distância ou o campo de visão.
- A troca de ombro (Q-41).

### O que você vai aprender
- Como trocar um padrão sem quebrar os replays: o cabeçalho carrega os números do movimento, e o replay toca com os dele.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Quando o jogo abre sem `--camera`, no Sozinho, no servidor ou no cliente, a câmera é a centrada (ombro 0, subida 0,6 m, pivô a 2,2 m) e o ponto O fica no eixo do corpo; `--camera=shoulder` dá a câmera no ombro, só no Sozinho, e `--camera=center` continua dando a centrada.
- [ ] #2 Quando um replay gravado antes desta task é tocado, ele usa o ombro e a subida do próprio cabeçalho, e o `--watch` mostra a câmera com que ele foi gravado.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Critérios de aceite verificados
- [ ] #2 Teste automatizado para toda regra do núcleo (core/)
- [ ] #3 Diário da sessão escrito e glossário atualizado
- [ ] #4 Mudanças registradas em docs/mudancas.md
<!-- DOD:END -->
