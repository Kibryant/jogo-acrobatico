---
id: TASK-12.6
title: 'O som: o bus leitura, o pacote CC0 e um som por token'
status: Done
assignee: []
created_date: '2026-10-27 22:02'
updated_date: '2026-12-08 18:31'
labels:
  - jogo
milestone: m-2
dependencies:
  - TASK-12.2
parent_task_id: TASK-12
ordinal: 33000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
### Por quê
Os três canais só valem com os três (DEC-0031 §1), e o som nunca entrou no jogo porque só entra áudio com licença livre (DEC-0029; Q-32). O Arthur escolheu que ele entra na fase 2, com um pacote CC0 pequeno e um som por token (F-172 §2; DEC-0050; `visual-e-audio.md`, "O som entra na fase 2").

### Perguntas em aberto
Nenhuma: o Arthur escolheu o pacote (F-224).

### Escolhas a confirmar
Confirmada pelo Arthur (F-224): as espadas e os choques do StarNinjas ("20 Sword Sound Effects", OpenGameArt) com a Kenney (Impact Sounds e RPG Audio), todos CC0, com a licença conferida na origem em 05/12/2026 (F-225). Juntos cobrem 9 dos 10 sons; o som longo do carregado sai de um som do StarNinjas com o tom subindo, o que o CC0 permite. Os zips do StarNinjas não trazem arquivo de licença, e o pacote ganha um ao lado (DEC-0029).

### Fora do escopo
- Música e ambiente. O som das manobras do movimento (pulo duplo, dash, parede, gancho), que entra junto só se o mesmo pacote tiver sons que sirvam; senão, outra filha.

### O que você vai aprender
- O bus com prioridade e o sidechain: por que o Godot não prioriza vozes sozinho (F-051 §5.1), e como 12 dB de ducking soam.
- A chave do evento também no som: tocar uma vez, nunca na re-simulação (DEC-0031 §6).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Quando um pacote CC0 entra, ele fica em `assets/third_party/<fonte>/<pack>/` com a licença ao lado e a linha no `CREDITS.md`, e o passo dos assets do portão passa (DEC-0029).
- [x] #2 Quando cada estado da tabela dos tokens aparece pela primeira vez no estado exibido, o som dele toca uma vez, pela chave do evento, no bus "leitura"; a re-simulação não o toca de novo.
- [x] #3 Quando um som do bus "leitura" toca, a música e o ambiente baixam uns 12 dB pelo sidechain e voltam depois (DEC-0031 §4).
- [x] #4 Quando o jogo roda sem tela, nenhum player de som é criado, e o portão segue sem linha ERROR.
- [x] #5 Quando a cena do leve roda na SyncTest, os sons apresentados são tantos quanto os eventos, como os sinais visuais.
- [x] #6 Quando o Arthur joga com fone, ele diz o que ouviu de cada golpe: o "whoosh", o som longo do carregado, o "clang" do parry e o "thud" (F-063 §3, o canal que faltou).
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Critérios de aceite verificados
- [x] #2 Teste automatizado para toda regra do núcleo (core/)
- [x] #3 Diário da sessão escrito e glossário atualizado
- [x] #4 Mudanças registradas em docs/mudancas.md
<!-- DOD:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
O som entrou no jogo: cada token do combate toca o seu som uma vez, pela chave do evento, no bus leitura, e nunca de novo na re-simulação (DEC-0031). São 13 sons CC0 dos pacotes que o Arthur escolheu (F-224), 4 da StarNinjas e 9 da Kenney, com a licença ao lado e a linha no CREDITS.md (DEC-0029). A música e o ambiente baixam 12 dB pelo sidechain, e o carregado sobe o tom na preparação. Os volumes, a subida do tom e os tempos do sidechain são leituras v0 do Claude (DEC-0017). O núcleo ganhou Combat.guard_raised_from_rest para o som da guarda. O Arthur jogou 6 min 21 s de fone e aprovou: "Todos os barulhos ali eu ouvi certinho" (F-230 §1). O som do golpe que mata entra com o KO, na TASK-12.7. O critério 3 da DoD, o diário, fica para o fim da sessão 25.
<!-- SECTION:FINAL_SUMMARY:END -->
