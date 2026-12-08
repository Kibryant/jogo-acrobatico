---
id: DEC-0061
titulo: A matriz no tick — o golpe que desce num cone de 45° com o pivô no eixo, na altura da mão, um por impulso; no ar ninguém se defende; a parede e o gancho sem mãos; o golpe derruba da parede e solta o gancho; e a parede espera as mãos
data: 2026-12-05
status: aceita
decidido_por: Arthur (F-223 §2; F-227 §1), com as leituras v0 do Claude (DEC-0017)
fontes: [F-001, F-012, F-139, F-174, F-179, F-180, F-181, F-223, F-227]
substitui:
substituida_por:
---

# DEC-0061 — A matriz no tick

## Contexto

A DEC-0050 fechou a matriz de posição: no ar, só o leve, que desce em 45°, e nenhuma defesa; na parede e na puxada, nada, pela regra das mãos; um golpe derruba da parede e solta o gancho (F-174 §2). A DEC-0053 limitou o golpe no ar a um por pulo e fez do pulo da parede e da soltura do gancho as portas dele (F-181). A DEC-0051, a DEC-0055, a DEC-0056 e a DEC-0058 puseram o leve, a guarda, o carregado e a quebra no tick. A TASK-12.5 põe a matriz no tick.

O plano no tick passou por duas lentes adversariais, o desenho e o código, e fechou com leituras v0 do Claude (DEC-0017) e três perguntas, cada uma com a recomendação do Claude (F-223, contexto):

1. **A parede espera as mãos?** Com um golpe em curso, encostar numa parede não começa a corrida; ela começa quando o golpe acaba, se o corpo ainda estiver encostado e rápido.
2. **O boneco que encadeia leves** para o critério 7, `--dummy=lights`: o boneco de hoje dá um golpe a cada 180 ticks, e quase toda passada pela parede ou pelo gancho sairia de graça.
3. **A reescrita dos testes de tasks passadas** que codificam a regra antiga: o leve que não saía no pulo, a contagem de golpes e o resumo do replay. A F-179 §1 só tinha liberado os testes dos 400 ms e dos 3 m/s.

## Opções consideradas

Para a parede e as mãos ocupadas (F-223, contexto):

1. **A parede espera as mãos (escolhida).** É a regra das mãos (DEC-0050). O preço: a entrada espera o resto do golpe, e o corpo cai nesse tempo. No corredor, o leve apertado logo depois do pulo da parede acaba quando o corpo chega à outra parede; apertado 10 ticks depois, o corpo espera ≈ 9 ticks encostado e entra ≈ 1,3 m mais baixo.
2. **O toque na parede corta o golpe.** Contraria a DEC-0016 e o leve comprometido ("A matriz de posição").
3. **O golpe segue na parede.** É a lâmina correndo de lado, recusada na rodada 2 (F-174 §2).

Para o boneco do critério 7:

1. **`--dummy=lights`, um leve a cada 33 ticks, o comprimento do próprio leve, sem gasto de stamina só neste modo (escolhida; F-227 §1).** Nenhum número novo. No lugar dele, quem corre na face passa ≈ 27 ticks no alcance, o vão entre dois ativos (33 − 6), e quem é puxado até 16 (`combate.md`, "A matriz no tick": "O Arthur joga").
2. **O mesmo modo pagando a stamina:** a barra acaba em 12 leves, 6,6 s, e daí sai um leve a cada 66 ticks, e uma passada em duas sai de graça.
3. **O boneco de hoje,** um golpe a cada 180 ticks, 2 leves em 6: quem corre a 8 m/s fica no alcance até 36 ticks e quem é puxado até 16, contra 6 ticks ativos a cada 180.

Para os testes antigos:

1. **Liberar a reescrita, a partir do papel (escolhida),** como na DEC-0052: o test-writer os reescreve dos critérios e do `combate.md`, sem olhar o código.
2. **Manter os testes travados,** o que impede a regra nova de passar no portão.

As leituras v0 do Claude que o plano recusou:
- fixar a forma do golpe que desce junto com a direção, no último tick da preparação: plano ao pousar, mas a pose mudaria no meio da preparação;
- uma convergência própria do golpe que desce, a 1,41 m: número novo;
- o plano tombado em vez do cone: fora da mira, o plano perde alcance, e a conta pede um solver; o cone usa as fórmulas exatas do carregado;
- inclinar a lâmina na mão, e não no eixo: daria 0,17 a 2,01 m com os pés no chão, contra 0 a 1,55 m, e uma fórmula a mais;
- esperar o chão para golpear da cabeça de outro: a cabeça é ar (`movimento.md`, "O corpo");
- frear o corpo no golpe que desce, cortar o golpe quando a puxada começa, cair reto da parede, e tirar a armadura do carregado no ar, que contraria "A armadura do carregado".

## Decisão

Decidida pelo Arthur em 05/12/2026: "Eu sigo aí com as suas 3 recomendações" (F-223 §2).

1. **A parede espera o golpe.** Com um golpe em curso, o corpo que encosta numa parede não começa a corrida. Ela começa no primeiro tick em que o golpe acaba, se o corpo ainda encostar na parede com a velocidade de entrada (TASK-12.5, critério 11). A postura, o tranco e o agarrão são a leitura v0 do item 10.
2. **O `--dummy=lights`:** o boneco aperta um leve a cada 33 ticks, o comprimento do próprio leve, para o critério 7 (`partida.md`, "O boneco que encadeia leves"). Só neste modo, o boneco não gasta stamina, escolha do Arthur (F-227 §1): é uma regra da ferramenta de treino, que não vale para o bot nem para quem joga. Pagando como todo lutador (`movimento.md`, "Stamina"), a barra acabaria em 12 leves, 6,6 s, e daí sairia um leve a cada 66 ticks.
3. **A reescrita dos testes antigos,** a partir do papel, dos 9 testes de tasks passadas que codificam a regra antiga (F-223, contexto; F-227 §1): o leve que não saía no pulo, em `combat_light_attack_test.gd` (2); a contagem de golpes do dado, em `combat_data_test.gd` e `combat_charged_data_test.gd` (1 cada); o resumo do replay, em `replay_summary_clicks_test.gd` (3) e `replay_summary_lines_test.gd` (1), o terceiro, o clique do leve no ar com a barra curta, que passa de "fora do chão" a "sem stamina", liberado à parte (F-227 §1); e o rastro do estado, em `state_trace_test.gd` (1), que ganha os dois carimbos. Um teste antigo fora desta lista pede um novo ok do Arthur.

Com elas, entram as leituras v0 do Claude do plano (DEC-0017), que o Arthur julga jogando, escritas no `combate.md`, "A matriz no tick":

4. **O golpe que desce** é o leve apertado no modo do ar, com os tempos, o custo e o dano do leve. Cada lâmina desce 45° em volta do pivô no eixo de quem bate, na altura da mão, e o arco varre um cone. A forma é a do disparo: pousar não o corta, e ele segue inclinado. A direção segue a câmera pela convergência do leve, só pelo yaw (DEC-0057 §2).
5. **No ar ninguém se defende,** nos modos do ar, da parede e da puxada, pelo estado do fim do tick do contato (DEC-0055 §3): o parry e o bloqueio não valem, também o blockstun e a postura do parry levados para fora de uma beirada. A armadura do carregado fica, porque é do golpe. O dash que sai de uma beirada segue invulnerável (DEC-0041).
6. **Nada sai na parede, na puxada nem com o cabo do gancho no ar,** também no chão: o aperto espera na vaga.
7. **O golpe derruba da parede e solta o gancho** no primeiro tick em que o movimento roda depois do contato, como o dash cortado (DEC-0058 §6), com a velocidade conservada. A corrida acabada por um golpe recusa a mesma parede até o chão ou outra parede, como as outras da DEC-0048 §2. Um golpe ou um agarrão com o cabo ainda voando solta o cabo no primeiro tick em que o movimento roda a partir do tick em que ele prenderia, max(C + 1 + h, disparo + 6), com a recarga desse tick.
8. **O golpe por pulo é um carimbo contra outro:** o golpe do voo está livre quando o último impulso é mais novo que o último golpe que desce. Os impulsos são os da DEC-0053 §1; o coyote é o da beirada, e sair puxado, a cabeça e o fim da corrida não são impulsos. Impulsos não se somam: vários sem golpe dão um golpe só, no espírito de "um pulo, um golpe" (F-180 §2). O golpe conta gasto desde o disparo, mesmo cortado.
9. **O sinal** (F-139): a espada e o rastro mostram a lâmina 45° abaixo da mão em cada fase; a queda da parede e a soltura pelo golpe se veem pelos sinais de sempre, no tick em que acontecem (`visual-e-audio.md`, "O golpe que desce na tela").
10. **As mãos ocupadas além do golpe:** numa postura (a do parry ou a finta), no tranco (o hitstun, o blockstun ou aparado) ou preso no agarrão, o corpo que encosta numa parede também não começa a corrida; ela começa no primeiro tick em que as mãos se soltam, como no item 1. Sem isso, quem cai da parede no tranco começaria outra corrida no colisor seguinte, ainda no tranco e com o pulo duplo renovado (`combate.md`, "A parede espera as mãos").

## Consequências

- O `combate.md` ganha "A matriz no tick"; o `movimento.md` muda "Como entra", "Mesma parede", "Fins da corrida", "Tempo até prender" e "Como solta"; o `partida.md` ganha o `--dummy=lights`; o `visual-e-audio.md` ganha "O golpe que desce na tela"; o glossário ganha "Impulso" e atualiza "Golpe que desce", "Golpe por pulo", "No ar", "Regra das mãos", "Soltura", "Mesma parede", "Clique perdido" e "Boneco"; o `rede.md` §9 e o `testes-e-entrega.md` §4 ganham o `--dummy=lights`.
- Esta DEC completa a DEC-0048 §2 (o golpe levado como fim que recusa a mesma parede), a DEC-0050 §4 e a DEC-0053 (os carimbos); nenhuma muda de texto.
- O estado ganha `impulse_tick` e `air_light_tick`, gravados pelo netfox (DEC-0025); o dado ganha a inclinação do golpe que desce. O cabeçalho do replay muda, e os replays de antes só tocam com `--force`.
- O resumo do replay mostra o golpe que desce numa sub-linha do leve e ganha os motivos "com o cabo no ar" e "sem golpe no voo" (`testes-e-entrega.md` §4).
- O test-writer reescreve, do papel, os 8 testes antigos que codificam a regra antiga (item 3).
- O risco aceito: o golpe que desce dado perto do chão pousa inclinado e pega dos corpos encostados (0,70 m) a 1,55 m (a conta toca desde 0, com 5,7 mm de sobra), contra os 0,70 a 2,43 m do leve plano com a câmera centrada (`combate.md`, "Convergência"; DEC-0059).

## Revisitar se

- O Arthur, jogando, sentir a parede esperar demais pelas mãos: a entrada perdida no corredor, ou o corpo caindo encostado.
- O golpe que desce pousado inclinado parecer um golpe perdido: a alternativa é fixar a forma no último tick da preparação.
- O `--dummy=lights` mostrar a parede ou o gancho caros demais para valerem a pena.
- O 4v4 trouxer vários golpes no mesmo voo de um lado só, e o golpe por pulo pedir outra conta.
