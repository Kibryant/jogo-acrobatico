---
id: TASK-13
title: >-
  O portão em duas partes: o pre-push abaixo de 90 s e o portão inteiro no CI do
  PR
status: Ready
assignee: []
created_date: '2026-10-27 16:22'
updated_date: '2026-12-08 18:26'
labels:
  - base
dependencies: []
ordinal: 26000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
### Por quê
O portão levou 369 s na TASK-10.8 com o PC quieto, quatro vezes os 90 s do pre-push (DEC-0027 §1; `testes-e-entrega.md` §11; Q-46). No push da TASK-12.5, levou 769 s aqui, e o mesmo portão levou 112 s no CI do PR (F-230, contexto). A DEC-0027 §4 manda o que não cabe no pre-push para um job do CI, com uma DEC nova.

### Perguntas em aberto
Nenhuma: o Arthur escolheu a divisão (F-230 §2).

### Escolhas a confirmar
Confirmadas pelo Arthur (F-230 §2):
- O pre-push fica com os passos que não são testes, uns 35 s: formato, lint, pureza, assets e LFS, travas, import e compilação. O CI de cada PR roda o portão inteiro, com os testes. O implementer continua rodando o portão inteiro antes de dizer que terminou.
- O merge no `main` espera o CI verde, por uma regra de proteção do GitHub. Por padrão, ela não vale para quem é admin do repositório, então os commits de docs direto no `main` seguem passando.
- Uma DEC nova completa a DEC-0027 §4.

### Fora do escopo
- Acelerar os testes em si e trocar o gdUnit4. A lentidão deste PC, 7,5 vezes o CI com os mesmos testes, é da TASK-13.1.

### O que você vai aprender
- Por que um portão lento vira um portão pulado, e como a DEC-0027 previu a divisão.
- O que é uma regra de proteção de branch, e por que ela não vale para o admin por padrão.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Quando o pre-push roda com o PC quieto, ele termina em menos de 90 s (DEC-0027 §1).
- [ ] #2 Quando um PR abre, o CI roda o portão inteiro, e uma falha em qualquer passo deixa o PR vermelho.
- [ ] #3 Quando a divisão entra, uma DEC nova a registra, completando a DEC-0027 §4, e o testes-e-entrega.md §2 diz o que roda onde.
- [ ] #4 Quando o CI de um PR está vermelho ou ainda rodando, o GitHub recusa o merge no main; um push direto de quem é admin do repositório continua passando (F-230 §2).
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Critérios de aceite verificados
- [ ] #2 Teste automatizado para toda regra do núcleo (core/)
- [ ] #3 Diário da sessão escrito e glossário atualizado
- [ ] #4 Mudanças registradas em docs/mudancas.md
<!-- DOD:END -->
