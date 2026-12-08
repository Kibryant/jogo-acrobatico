---
revisado_em: 2026-12-08
fontes: [F-002, F-005, F-006, F-007, F-018, F-020, F-021, F-022, F-024, F-025, F-026, F-030, F-032, F-033, F-039, F-049, F-051, F-100, F-121, F-122, F-127, F-129, F-140, F-141, F-146, F-147, F-148, F-152, F-175, F-176]
---

# Visão geral

Estado atual: as DECs aceitas até 24/10/2026, a DEC-0044 incluída. O Desenho 2 (TASK-4) está detalhado na DEC-0022, e o Desenho 3 (TASK-5) nas DEC-0023 a DEC-0026, com o detalhe da rede no [`rede.md`](rede.md). O esqueleto andante (TASK-9) existe desde a v0.1.0, e a fase 1 começa pela TASK-10.1, com a interface da fase combinada na DEC-0039. A versão visual e interativa deste documento é o artefato [O tick por dentro](https://claude.ai/artifact/EJCYbVj6oCZcim765nDH8B), privado (DEC-0019); a da rede é a vitrine [A rede por dentro](https://claude.ai/artifact/Sb4Q5e4M16UymdoaR9UAzp).

## As camadas

```mermaid
flowchart TB
  dados["Dados (.tres)<br/>tempos, stamina, armas"]
  subgraph cliente["PC do jogador (cliente)"]
    input["Input<br/>teclas viram ações; buffer de pulo e dash"]
    nucleoC["Núcleo puro (core/)<br/>prevê e corrige"]
    nos["Nós do Godot<br/>CharacterBody3D + Jolt: colisão"]
    apres["Apresentação<br/>animação, VFX, som, HUD: só lê o estado"]
  end
  subgraph servidor["Servidor dedicado (São Paulo)"]
    nucleoS["Núcleo puro (core/)<br/>o mesmo código; decide"]
    partida["Partida e sala"]
  end
  supabase["Supabase<br/>contas e ranking, fora do tick"]
  dados --> nucleoC
  dados --> nucleoS
  input --> nucleoC
  nucleoC <--> nos
  nucleoC --> apres
  input -- "input com o tick (netfox)" --> nucleoS
  nucleoS -- "estado confirmado (netfox)" --> nucleoC
  nucleoS --> partida
  partida -- "fim de partida" --> supabase
```

O mesmo núcleo roda dos dois lados: no cliente ele prevê, e no servidor ele decide (DEC-0003, DEC-0004). Entre o núcleo e a tela ficam os nós do Godot, que fazem a colisão.

## Os contextos (DDD estratégico)

| Contexto | Onde roda | Tratamento |
|---|---|---|
| Simulação: combate e movimento | No servidor e, como previsão, no cliente, a cada tick | Domínio central: glossário e núcleo puro, sem aggregate nem repository |
| Partida e round | Servidor | Máquina de estados pequena e pura |
| Sala e lobby | Servidor, por RPC | Máquina de estados e CRUD |
| Progressão e estatísticas | Supabase | Aqui aggregate e o evento "partida terminou" fazem sentido |
| Contas | Supabase Auth | Pronto, sem modelar |

(F-007 §1)

A fronteira que importa é Simulação (tick e rollback) contra Meta (request, response e banco). As duas se ligam pelo evento de fim de partida.

## As seis regras (DEC-0004)

1. Um único núcleo puro em `core/`, em ticks inteiros.
2. Os nós são adaptadores finos, e som e efeito tocam uma vez por evento, pela chave (DEC-0031).
3. Os dados ficam em Resources imutáveis, referenciados por ID, com a conversão de ms para ticks testada.
4. Testar a regra, não a engine.
5. DDD só estratégico.
6. Crescer por marcos e medir a CPU com 16 bots antes de prometer o 8v8.

Duas frases da DEC-0004 mudaram: a máquina de estados não usa mais a `RewindableStateMachine` do netfox (DEC-0022; veja abaixo), e som e efeito tocam pela chave do evento, não pelo tick novo (DEC-0031).

## O tick

Um tick é uma rodada de atualização do jogo. Em cada uma, o jogo lê o que cada lutador apertou, aplica as regras e anota a nova situação, sempre no mesmo ritmo. Quando dizem que o Valorant tem servidor de 128 ticks, é isso: 128 rodadas por segundo. No TypeScript, seria um `setInterval(atualizarJogo, 33)`.

- O jogo roda a 60 ticks por segundo, um a cada 16,7 ms (DEC-0024). O padrão do netfox é 30 (`netfox/time/tickrate` em `addons/netfox/netfox.gd`, commit `cf5189d`); o `project.godot` guarda o 60, e o teste de configurações vigia.
- O tick decide; o frame só desenha. Um PC a 144 FPS e outro a 40 pulam igual, porque a regra roda no tick.
- O netfox guarda 64 ticks de histórico para o rollback, que dão 1,07 s a 60 por segundo, e roda até 8 ticks num frame quando precisa alcançar o relógio (`addons/netfox/netfox.gd`, commit `cf5189d`). A ordem do loop está no `rede.md`.

## O estado em quatro caixas (DEC-0022)

Tudo o que a regra lê ou escreve num tick precisa estar numa caixa que o netfox grava. O que ficar fora é estado escondido: o rollback volta no tempo e o esquece (F-007 §6).

```mermaid
flowchart LR
  subgraph fighter["Nó Fighter (CharacterBody3D)"]
    corpo["Corpo<br/>position, velocity"]
    regras["Regras: FighterState<br/>mode, mode_since, on_floor,<br/>left_floor_tick, buffered_command, buffered_tick,<br/>stamina_at_spend, stamina_spent_tick, double_jump_tick,<br/>jumps_used, facing_yaw,<br/>dash_tick, dash_direction,<br/>wall_normal, wall_id, wall_jump_tick,<br/>grapple_fired_tick, grapple_point, grapple_end_tick,<br/>slide_off_dir, head_landing_tick,<br/>action, action_since, action_move, action_yaw,<br/>contact_tick, contact_target, contact_move,<br/>health, hurt_tick,<br/>stun_until_tick, block_tick, frozen_until_tick"]
  end
  input["Nó Input (do dono: jogador ou bot)<br/>move, yaw, pitch, jump, dash, grapple, light_attack, guard"]
  config["MovementConfig<br/>imutável, em ticks"]
  rbs["RollbackSynchronizer<br/>(netfox)"]
  rbs -- ":position, :velocity" --> corpo
  rbs -- ":state:mode, ..." --> regras
  rbs -- "Input:move, Input:yaw, Input:pitch,<br/>Input:jump, Input:dash, Input:grapple,<br/>Input:light_attack, Input:guard" --> input
  config -. "só leitura" .-> regras
```

| Caixa | Onde mora | O que guarda no esqueleto andante | Por que ali |
|---|---|---|---|
| Corpo | Nó `Fighter` | `position` (Vector3), `velocity` (Vector3, m/s) | O netfox restaura todos os corpos juntos antes de cada tick re-simulado, e um lutador colide com o outro na posição daquele tick |
| Regras | `FighterState`, um objeto só de valores | `mode`, `mode_since` (tick), `on_floor`, `left_floor_tick`, `buffered_command` e `buffered_tick` (a vaga do buffer, DEC-0039), `stamina_at_spend` e `stamina_spent_tick` (a stamina como valor mais carimbo), `double_jump_tick`, `jumps_used`, `facing_yaw` (rad), `dash_tick` e `dash_direction` (o tick em que o último dash começou e a direção fixada nele, um vetor horizontal unitário; TASK-10.4), `wall_normal`, `wall_id` e `wall_jump_tick` (a normal achatada e o caminho do colisor, relativo à `Arena`, da parede da corrida atual ou da última, que ficam até o chão, e o tick do último pulo da parede; DEC-0042; TASK-10.5), `grapple_fired_tick`, `grapple_point` e `grapple_end_tick` (o tick do disparo enquanto um cabo está no ar, voando ou puxando, o ponto fixado nele e a última soltura, de onde a recarga conta; TASK-10.6), `slide_off_dir` e `head_landing_tick` (a direção horizontal unitária para longe do lutador de baixo enquanto o corpo está na cabeça dele, `Vector3.ZERO` fora dela, e o tick em que esse contato começou, a chave do sinal; TASK-10.7), e desde a TASK-12.1 o combate: `action` e `action_since` (a fase do golpe, `NONE`, `WINDUP`, `ACTIVE` ou `RECOVERY`, e o tick em que ela começou), `action_move` (o golpe por ID, `&"light_attack"`), `action_yaw` (a direção do golpe), `contact_tick`, `contact_target` e `contact_move` (o carimbo do contato, no estado de quem bateu), `health` (a vida, 100) e `hurt_tick` (o tick do contato do último golpe levado) (DEC-0051), e desde a TASK-12.2 a guarda e o tranco: a `action` ganha `BLOCK`, `HITSTUN` e `BLOCKSTUN`, e o estado ganha `stun_until_tick` (o tick em que quem levou ou bloqueou volta a agir), `block_tick` (o tick do contato do último golpe bloqueado) e `frozen_until_tick` (o último tick congelado da paradinha) (DEC-0055) | O núcleo puro recebe e devolve esse tipo; o netfox grava campo a campo, por valor |
| Input | Nó `Input` (script `FighterInput`) | `move` (Vector2, relativo à câmera, até 1), `yaw` (rad), `pitch` (rad, positivo para cima, a última amostra da câmera; TASK-10.6), `jump` (um toque), `dash` (um toque, o Shift esquerdo; TASK-10.4), `grapple` (um toque, o Q; TASK-10.6), `light_attack` (um toque, o botão esquerdo do mouse; TASK-12.1; F-175), `guard` (segurado, verdadeiro em todo tick com o botão direito do mouse apertado; TASK-12.2; F-182 §2; DEC-0054) | O bot preenche os mesmos campos; a regra não sabe quem aperta (DEC-0004) |
| Configuração | `MovementConfig` e, desde a TASK-12.1, `CombatConfig`, fora do estado | Os números do `movimento.md` e do `combate.md` em ticks, e a física derivada para o tick | Nunca muda na partida, então não precisa voltar no tempo |

- **Fase 1, esboçado nas filhas da TASK-10 (a ordem das filhas é a F-100; os campos, as descrições da TASK-10.1 à TASK-10.7):** a vaga do buffer, a stamina como valor mais carimbo e o `double_jump_tick` (TASK-10.1); `dash_tick` e `dash_direction` com o modo DASH (TASK-10.4, já no estado); `wall_normal`, `wall_id` (o caminho do colisor relativo à arena, nunca um id do motor) e `wall_jump_tick` com o modo WALL_RUN (TASK-10.5, já no estado); `grapple_fired_tick`, `grapple_point` e `grapple_end_tick` com o modo GRAPPLE (TASK-10.6, já no estado); `slide_off_dir` e `head_landing_tick` (TASK-10.7, já no estado). No input, `dash` (TASK-10.4) e, desde a TASK-10.6, `pitch` e `grapple`. Os carimbos de fim substituem os `*_ready_tick` do esboço antigo: a recarga conta do fim da manobra.
- **Fase 2, o leve (TASK-12.1; DEC-0051):** a ação, a direção do golpe, o carimbo do contato, a vida e o carimbo do golpe levado, com o golpe por ID, nunca o Resource (F-007 §5). No input, `light_attack`. O carregado, o parry e a quebra somam campos nas filhas seguintes.
- **Fase 2, a guarda e o tranco (TASK-12.2; DEC-0055):** a guarda e os dois trancos como ações, o fim do tranco, o carimbo do bloqueio e o fim da paradinha. No input, `guard`, segurado.
- **Fase 2, a matriz (TASK-12.5; DEC-0061):** dois carimbos, `impulse_tick` (o tick do último impulso: sair do chão em pé, o pulo duplo, o pulo da parede ou uma soltura do gancho) e `air_light_tick` (o disparo do último golpe que desce). O golpe do voo está livre quando o impulso é mais novo; nenhum dos dois volta a `NEVER`, e os dois entram no que o netfox grava (DEC-0025; DEC-0027 §3). O golpe que desce é o golpe `air_light` no `action_move` e no `contact_move`, sem campo novo no input: é o leve apertado no ar (`combate.md`, "A matriz no tick").

## O tick por dentro: o sanduíche (DEC-0022; contornos da DEC-0025)

```mermaid
flowchart LR
  r["1. netfox restaura<br/>o estado do tick e o input"] --> f["1b. a foto do tick<br/>(Match; DEC-0051)"]
  f --> t["2. contorno do transform<br/>(todo tick refeito)"]
  t --> d["3. contorno D<br/>(primeiro tick do rollback)"]
  d --> c["3b. núcleo luta<br/>Combat.step()"]
  c --> b["4. núcleo decide<br/>before_move()"]
  b -- "plano congelado<br/>(paradinha; DEC-0055)" --> g
  b --> m["5. motor move<br/>move_and_slide()"]
  m --> raio["5b. raio da mira<br/>(só com o pedido; DEC-0044)"]
  raio --> a["6. núcleo confere<br/>after_move()"]
  a --> g["7. netfox grava<br/>no histórico"]
```

Os dois contornos são código do nó, porque tocam o motor, e foram provados pela SyncTest do Desenho 3 (F-025; DEC-0025):

- **O contorno do transform** empurra a posição restaurada de cada lutador para a física (estático, transform, cinemático). Sem ele, o Jolt colide com o outro lutador onde ele estava no presente.
- **O contorno D** alinha o "estava no chão" que o `move_and_slide()` guarda sozinho, com um micro-movimento de sonda no primeiro tick de cada rollback. Sem ele, o pouso e a rampa saem diferentes ao refazer.

```
Combat.step(state, me, position, photo, input, combat, config, tick) -> FighterState  # puro: luta (TASK-12.1)
before_move(state, position, velocity, input, config, tick) -> MovePlan    # puro: decide; aim_request pede o raio
if plan.frozen: state = plan.state; return                        # nó: tick congelado, sem motor (TASK-12.2)
move_and_slide()                                                  # motor: move e colide
aim_ray(feet, yaw, pitch)                                         # nó: só com o pedido, o raio de O e o segundo raio do ombro
after_move(state, facts, config, tick) -> FighterState            # puro: confere; dispara o gancho
```

- **A foto do tick** (TASK-12.1; DEC-0051; DEC-0026 §3): no `after_prepare_tick` do netfox, depois de ele restaurar o estado, o `Match` copia de cada lutador o nome do nó, os pés e uma cópia do `FighterState` para a `TickPhoto` (`core/fighter/`), só de valores. Cada lutador lê os outros só nela, nunca o estado vivo, e por isso a ordem dos nós na árvore não muda o resultado. Como dar a cada função do `Promise.all` uma cópia do estado do começo, e não o objeto que a anterior acabou de mexer. Sem `Match`, a foto fica vazia.
- **O combate** (`Combat.step`, `core/fighter/combat.gd`; DEC-0051), antes do `before_move`, nesta ordem: aplica os contatos da foto contra o lutador carimbados no tick anterior (o dano, a vida nunca abaixo de 0, o `hurt_tick`); faz a vida voltar ao máximo 2 s depois do `hurt_tick`, quando a configuração liga o treino; avança a fase da ação; escreve o aperto do leve na vaga e chama a escrita dos comandos do movimento (`Movement.take_presses`), e dispara o leve quando a vaga o guarda, em pé no chão, sem golpe em curso, com a stamina; na preparação, a direção do golpe segue a câmera pela convergência, o yaw dela menos asen(ombro / convergência), 23,58° para a direita com o v0 (`Aim.swing_yaw`; DEC-0057); no ativo, testa a fatia do tick contra os outros da foto (`Blade`, `core/fighter/blade.gd`) e carimba um contato por golpe. O contato aparece para quem levou na foto do tick seguinte: 16,7 ms depois, com o dano e o tranco contando do tick do contato (`combate.md`, "O leve no tick").
- **A guarda, o tranco e a paradinha no combate** (TASK-12.2; DEC-0055): no passo 1, quem defende resolve o contato pelo próprio estado do começo do tick, o do fim do tick do contato. Bloqueia com a guarda alta (`BLOCK` havia 6 ticks, ou `BLOCKSTUN`), o atacante a até 90° de onde o corpo olhava, medido no chão de eixo a eixo, e a stamina para o custo, pago no contato; senão, leva, e o golpe dele em curso acaba. Cada um vira tranco (`BLOCKSTUN` ou `HITSTUN`) até o contato mais o tranco mais a paradinha, e congela a paradinha do resultado a partir dali. Logo depois, o lado de quem bateu: a foto de dois ticks depois do contato dele mostra o `hurt_tick` ou o `block_tick` do alvo naquele contato, e ele congela dali a mesma duração, com o `action_since` andando a duração para a frente; sem resultado, ninguém congela. O tranco acaba no `stun_until_tick`, de volta a `NONE`, ou à guarda já alta se o botão segue apertado depois de um bloqueio. Fora disso, a guarda sobe com o botão segurado, em pé no chão, sem golpe e sem tranco, e cai ao soltar; o leve sai dela e a derruba.
- **O carregado, a armadura, o parry e a finta no combate** (TASK-12.3; DEC-0056; `combate.md`, "O carregado, o parry e a finta no tick"): o passo 1 de quem defende ganha duas saídas, numa ordem só: aparado, bloqueado, armadura ou levado. Apara quando o golpe se apara, quem defende estava na postura `PARRY` com o tick do contato nos 12 primeiros ticks dela e o atacante na metade da frente, a mesma conta da guarda; carimba o `parry_tick` e mais nada: sem dano, sem tranco, sem paradinha. A armadura vale quando o golpe não quebra armadura e chega na preparação de um golpe com armadura: perde a vida e carimba o `hurt_tick`, sem tranco e sem congelar. O lado de quem bateu lê primeiro o `parry_tick` do alvo na foto de dois ticks depois do contato: o golpe acaba, a ação vira `PARRIED` até o contato + 54 + 9, o `parried_tick` recebe o contato, e ele congela 9 ticks desde ali, sozinho; a armadura aparece para ele como um acerto, pelo `hurt_tick`, e ele congela os 4 ticks do leve. No passo 4, o carregado paga os 25 no primeiro tick ativo (`pays_on_release`), a postura acaba 12 ticks depois do contato aparado ou 39 depois do aperto, a finta acaba 12 ticks depois de começar, e o `PARRIED` acaba no `stun_until_tick` como os outros trancos. Um passo novo, a finta, vem logo depois e antes da guarda: o `guard_press` na preparação de um golpe que se finta, do tick seguinte ao disparo até o 27, com 15 na barra, vira `FEINT`. Na vaga, o leve, o carregado e o parry são escritos nessa ordem, e o movimento por cima: o parry vence o carregado, que vence o leve. O corte do carregado é testado no plano vertical da direção do golpe (`Blade.cut_touches`), com a mesma conta exata do leve.
- **O tick congelado** (DEC-0055 §5): com o tick até o `frozen_until_tick`, o `Combat.step` só escreve os apertos na vaga e resolve contatos novos, e o `before_move` devolve o plano congelado (`MovePlan.frozen`), com o estado só com a vaga mudada. O nó, então, não chama o `move_and_slide()` nem o `after_move`: o corpo fica onde está, e a velocidade fica no corpo para o tick seguinte, que segue dela. É o caminho curto do sanduíche.
- **O movimento lê a ação** (DEC-0051 §5; DEC-0052; DEC-0055; DEC-0056): com um golpe, uma postura do parry, uma finta ou um tranco em curso, o `PARRIED` incluído, nenhum comando sai da vaga e não há pedido de mira; da preparação ao fim do golpe, o corpo olha para a direção do golpe (DEC-0057 §3). O leve não freia o corpo (DEC-0052); com a guarda, nas três fases do carregado, na postura do parry e na finta (`Combat.walks_slowly`), o alvo da velocidade em pé é o andar devagar, 3 m/s, e o pulo, o dash e o gancho saem da guarda e a derrubam. No tranco, o stick vale zero: o chão freia, e a gravidade segue. A escrita da vaga continua no `before_move`, só com os três comandos dele: escrever o leve de novo devolveria à vaga o aperto que o combate acabou de disparar.
- `before_move` carimba o input, aplica buffer, coyote, pulo, aceleração e gravidade, e devolve o estado novo e a velocidade pedida.
- **A troca por comando** (DEC-0041): o `before_move` também troca o modo quando a vaga guarda um comando vivo e legal. O primeiro é o dash, `GROUND → DASH`, com o `mode_since` carimbado no tick do aperto. Um modo comprometido só termina pela própria regra, no mesmo `before_move`: o `DASH` acaba quando os 12 ticks passam, sai na velocidade desenhada, 7 m/s na mesma direção, em `GROUND` ou `AIR` conforme o `on_floor` do estado, e no mesmo tick um aperto guardado pode sair (a saída desenhada; `movimento.md`, "Dash").
- O nó multiplica a velocidade pelo `physics_factor`, move e divide de volta (`docs/netfox/tutorials/rollback-caveats.md`, commit `cf5189d`).
- `after_move` recebe os fatos do movimento (`MoveFacts`): se terminou no chão, a velocidade depois da colisão, desde a TASK-10.5 a parede, em `wall_normal` e `wall_id` (DEC-0042), e desde a TASK-10.6 a posição dos pés em todo tick (`position`) e a resposta da mira, só quando o plano pediu (`aim_hit` e `aim_point`; DEC-0044). Com eles, troca o modo por contato, entre `GROUND` e `AIR`, só fora de um modo comprometido, e atualiza em todo tick o `on_floor`, o carimbo de saída do chão e os pulos usados (DEC-0041 §3). Por isso o dash que sai da beirada continua `DASH` até o fim, e a puxada do gancho continua `GRAPPLE` ao longo do chão ou saindo dele.
- **Os fatos da parede** (DEC-0042 §1): o nó os lê depois de mover, no `Fighter._wall_contact`. Fora da corrida, pelas colisões do próprio movimento: o colisor que não é lutador com a normal mais horizontal, o primeiro na ordem do motor num empate. Durante a corrida, pela sonda só de teste, `move_and_collide(-wall_normal * 0,05, true)`, porque correndo paralelo o movimento quase nunca colide (`rede.md` §4, "A sonda A da parede"). O `wall_id` é o caminho do colisor relativo à `Arena`, que o `Match` entrega ao lutador (`Fighter.arena`).
- **A corrida na parede** (TASK-10.5; `movimento.md`, "Corrida na parede"): a entrada é por contato, no `after_move`, no ar, com uma parede válida que não é a última e ao menos 4 m/s ao longo dela; ela renova o pulo duplo. Do tick seguinte em diante, o `before_move` zera a vertical, leva a velocidade ao longo a 8 m/s, ou mantém a de entrada até 12, e ignora o input; depois da altura mantida, a descida cresce tick a tick. O fim por tempo e o pulo da parede são do `before_move`; a borda, o chão, a trava abaixo de 4 m/s e outro colisor a mais de 10° são do `after_move`, que pode começar uma corrida nova no mesmo tick. Um colisor novo no mesmo plano, a até 10°, sem perder o contato, é a emenda: a mesma corrida segue no bloco novo (F-129). O mesmo colisor segue a corrida qualquer que seja a normal lida, como na quina arredondada antes do canto, e o estado guarda a normal da face.
- **O pedido de mira** (DEC-0044): enquanto a vaga guarda um aperto de gancho que pode sair, o `before_move` liga o `MovePlan.aim_request`. Depois de mover, o nó lança o raio do ponto O pela mira do tick, só contra o cenário, e, se ele acha, um segundo raio do ombro do corpo, 1,6 m acima dos pés, ao ponto, que recusa a quina (`Fighter.aim_ray`; DEC-0045; DEC-0059 §3). O ponto O são os pés mais `aim_height_m` e `aim_rise_m` para cima e `aim_side_m` para a direita do yaw: no padrão, a câmera centrada, 2,2 m para cima e no eixo do corpo (DEC-0059 §2; F-222); na câmera do ombro do Sozinho, 1,6 m e 0,8 m para a direita (F-222). A origem é `Movement.aim_origin(feet, yaw, config)`, que chama `Aim.origin(feet, yaw, height, side)` e a direção é `Aim.direction(yaw, pitch)` (`core/fighter/aim.gd`), funções puras do núcleo: as mesmas do raio do nó e do raio da mira da tela. O `after_move` dispara se o ponto está de 3 a 25 m de O, calculado dos pés depois do movimento e do `facing_yaw` do tick. As duas regras que decidem, `Movement.can_grapple` (pode sair agora) e `Movement.in_reach` (o alcance), são públicas: o núcleo as lê no pedido e no disparo, e a mira do HUD lê as mesmas, para nunca prometer o que a regra recusa.
- **O gancho** (TASK-10.6; `movimento.md`, "Gancho"): o disparo fixa o ponto e carimba o `grapple_fired_tick`; numa corrida na parede, a corrida acaba ali. O cabo voa 100 ms, e o corpo segue as regras do seu modo; o dash espera na vaga. Depois, o `before_move` começa a puxada, que encerra o modo em que o corpo estiver: os pés vão ao ponto a 18 m/s, a direção refeita a cada tick, sem gravidade e sem input. Três solturas, nesta ordem, no começo de cada tick: um pulo apertado desde o primeiro tick da puxada, os pés a 1,5 m do ponto e, do segundo tick em diante, menos de 9 m/s rumo ao ponto. O tick da soltura corre livre sobre a velocidade que chegou, e a recarga conta dele. Sair do chão puxado não abre o coyote, e entrar numa corrida na parede apaga o coyote do chão (Q-35).
- **A cabeça do outro** (TASK-10.7; `movimento.md`, "O corpo": "A cabeça do outro"): o motor chama de chão o domo da cápsula do outro até 45°, e o `on_floor` segue sendo esse veredito, o que o contorno D alinha (DEC-0025 §2; DEC-0037). As regras perguntam outra coisa, `Movement.stands(state)`: no chão e fora de uma cabeça (`on_floor` e `slide_off_dir == ZERO`). O `stands` substitui o `on_floor` em sete lugares do `before_move`: o modo da soltura do gancho, a gravidade, o modo da saída do dash, o pulo do chão, o pulo duplo, o dash e a aceleração. No `after_move`, com `MoveFacts.floor_is_fighter`, o `slide_off_dir` vira a normal do contato achatada (`fighter_away`), ou as costas do `facing_yaw` num pouso exato no centro; o `head_landing_tick` é carimbado uma vez, no tick em que o contato começa; nada se renova, nem os pulos, nem o pulo duplo, nem a última parede; e, por contato, o corpo fica em `AIR` desde aquele tick, sem carimbar o coyote. Pousar é sair de "não em pé" para o chão de verdade, e sair do chão só carimba o coyote quando o corpo estava em pé. No `before_move`, com `slide_off_dir` diferente de zero, a componente horizontal ao longo dele sobe a pelo menos 3 m/s (`head_slide_speed`). O dash e a puxada seguem as próprias regras e saem em `AIR` numa cabeça.
- **Os fatos da cabeça** (`Fighter._head_contact`): com o motor no chão, das colisões do movimento em ângulo de chão (o `floor_max_angle` mais os 0,01 rad do motor), uma do cenário vence e é chão de verdade; só lutadores dão `floor_is_fighter` e a normal do primeiro. Sem nenhuma colisão em ângulo de chão, o chão veio do snap, e uma sonda só de teste, `move_and_collide(DOWN * 0,05, true)`, nomeia o que segura os pés. A sonda C mediu esses ticks na cabeça e a sonda os nomeou em todos (`rede.md` §4, "A sonda C"). Ela custa um `move_and_collide` de teste por tick em que o chão veio só do snap, o que, correndo no chão plano, é quase todo tick.
- **A plataforma:** o `Fighter.setup` põe `platform_floor_layers = PhysicsLayers.WORLD` e `platform_on_leave = PLATFORM_ON_LEAVE_DO_NOTHING`: só o cenário carrega quem está em cima, e sair de um corpo não soma velocidade (TASK-10.7, escolha 2; F-152). A sonda C mediu velocidade de plataforma zero na cabeça antes e depois, parada ou andando, então a troca escreve a regra e não muda nada medido.
- **O momento no ar** (F-127): no ar, acima de 7 m/s, o alvo do input mantém a velocidade que o corpo tem, então o input só gira e freia pela aceleração do ar e nunca corta o excesso; no chão, o excesso cai pela aceleração do chão.
- **O snap do chão** cobre a maior velocidade no chão, a do dash: 20 m/s ÷ 60 × tan 45°, mais três margens do motor, dá 0,338 m a 60 ticks, contra 0,121 m da corrida (`Fighter.floor_snap_for`; F-122). Sem ele, o dash descendo a rampa de 45° descola do chão em 9 dos 12 ticks (`test/fighter/fighter_slope_test.gd`). O preço é que um degrau de até 0,338 m vira chão; a menor queda da arena é de 1 m.
- As duas fatias de pão são funções puras em `core/`, testadas com tabela, sem cena. O recheio é a única linha que toca a física do Godot.

## A máquina de estados (DEC-0022)

O lutador está sempre num modo. O modo é um dado no estado (`mode` e `mode_since`), e a troca é uma função pura.

```mermaid
stateDiagram-v2
  direction LR
  state "Movimento (esqueleto andante e TASK-10.4 a TASK-10.6)" as mov {
    GROUND --> AIR: pulou ou saiu da beirada
    AIR --> GROUND: pousou
    GROUND --> DASH: apertou o dash (comando)
    DASH --> GROUND: fim dos 12 ticks, no chão
    DASH --> AIR: fim dos 12 ticks, no ar
    AIR --> WALL_RUN: encostou numa parede (contato)
    WALL_RUN --> AIR: tempo, pulo da parede, borda, trava ou disparo do gancho
    WALL_RUN --> GROUND: tocou o chão
    WALL_RUN --> WALL_RUN: outra face a mais de 10°
    GROUND --> GRAPPLE: o cabo voou 100 ms
    AIR --> GRAPPLE: o cabo voou 100 ms
    WALL_RUN --> GRAPPLE: o cabo voou 100 ms
    GRAPPLE --> AIR: soltura no ar
    GRAPPLE --> GROUND: soltura no chão
  }
```

- **Fase 1:** o DASH entrou na TASK-10.4, o primeiro modo comprometido: um comando o começa no `before_move`, e só a própria regra o termina (DEC-0041). O WALL_RUN entrou na TASK-10.5, também comprometido, mas começado por contato, no `after_move`; o tempo e o pulo da parede o terminam no `before_move`, e o contato perdido, no `after_move` (DEC-0041). O GRAPPLE entrou na TASK-10.6, comprometido também: o disparo acontece no `after_move`, a puxada começa no `before_move` quando o cabo voou, de qualquer modo, e só as três solturas a terminam, no `before_move`. O contato não troca o modo durante a puxada (DEC-0041 §3).
- **Hierarquia como função:** `is_grounded(mode)` e `is_airborne(mode)`.
- **Combate em paralelo (fase 2):** um segundo modo, `action`, com NONE, WINDUP, ACTIVE e RECOVERY desde a TASK-12.1, BLOCK, HITSTUN e BLOCKSTUN desde a TASK-12.2 (DEC-0055), e PARRY, FEINT e PARRIED desde a TASK-12.3 (DEC-0056). O carregado usa as mesmas WINDUP, ACTIVE e RECOVERY do leve, com o golpe no `action_move`. PARRY é a postura, desde o aperto; ela acaba 12 ticks depois do contato que aparou, ou 39 depois do aperto. FEINT é a recuperação da finta, desde o aperto da guarda que cortou a preparação, por 12 ticks. PARRIED é o tranco de quem foi aparado, até o `stun_until_tick`, como o HITSTUN e o BLOCKSTUN. A fase troca pelo tempo do golpe, no `Combat.step`, e o tick em que ela começou fica no `action_since`, como o `mode_since`. Andar enquanto golpeia não multiplica estados: o movimento só lê a ação (DEC-0051 §5). "No ar ninguém se defende" vira uma regra entre os dois modos, e é ali que a matriz de posição da Q-14 vai morar (DEC-0050).
- **Animação e efeito:** trocam no `NetworkTime.after_tick_loop`, comparando o modo desenhado com o do estado. Assim nunca tocam duas vezes num rollback. É o mesmo sinal que a `RewindableStateMachine` usa por dentro (`addons/netfox/network-time.gd`; `addons/netfox.extras/state-machine/rewindable-state-machine.gd`, commit `cf5189d`). Não existe barramento de eventos (F-007 §8).
- **Os sinais das manobras** são os primeiros assim (TASK-10.4): o `ManeuverCues` (`fighter/maneuver_cues.gd`), criado pelo `Match`, lê o estado exibido depois de cada laço de ticks e toca a baforada do pulo duplo e o rastro do dash uma vez por chave (lutador, tipo, carimbo): o `double_jump_tick`, e o `dash_tick` enquanto o modo é `DASH`. Desde a TASK-10.5, a marca do pulo da parede, um disco em pé na parede, pelo `wall_jump_tick`, durante o voo que ele começou (`AIR` desde o carimbo). Desde a TASK-10.6, o cabo do gancho, uma linha opaca de 3 cm do ombro exibido à ponta, pelo `grapple_fired_tick` enquanto o cabo está no ar, e o rastro curto da puxada, pelo `mode_since` enquanto o modo é `GRAPPLE` (`visual-e-audio.md`, "O gancho na tela"). A chave que já tocou não toca de novo quando o rollback refaz o tick, e o sinal nunca se desfaz (DEC-0031 §6). Ele também conta os eventos que os ticks novos produzem, e a SyncTest exige que os sinais apresentados sejam iguais aos eventos (`rede.md` §4).
- **Os sons dos tokens** seguem o mesmo molde (TASK-12.6): o `TokenSounds` (`fighter/token_sounds.gd`), criado pelo `Match` ao lado do `ManeuverCues`, lê o estado exibido depois de cada laço de ticks e toca o som de cada estado da tabela dos tokens uma vez por chave (lutador, tipo, carimbo): a preparação, o ativo, a guarda subindo, a postura do parry e a finta pelo tick em que começaram, e os impactos pelo carimbo, como os sinais (`visual-e-audio.md`, "O som na tela"). Os sons vêm de um Resource, `data/sounds_v0.tres`, e cada um toca num player próprio, um `AudioStreamPlayer3D` no corpo do lutador, no bus "leitura": o Godot corta a voz mais velha de um player e não tem prioridade, então um player por som nunca é cortado (DEC-0031 §4). O som da preparação segue a preparação pelo tick exibido, como a pose da espada: o tom do carregado sobe, e ele some quando ela acaba. Só o PC com tela carrega os sons e cria players; o servidor e as rodadas sem tela contam a decisão de tocar, e a SyncTest exige os sons apresentados iguais aos eventos. Os buses ficam no `default_bus_layout.tres`, que o Godot carrega ao abrir: "musica" e "ambiente", cada um com um compressor em sidechain no "leitura", que os baixa 12 dB enquanto um token toca.
- **Por que não a `RewindableStateMachine`:** ela é plana, grava só o nome do estado e põe a regra num nó por estado (`addons/netfox.extras/state-machine/rewindable-state-machine.gd`, commit `cf5189d`). A regra presa em nó também não acompanharia o núcleo se ele mudasse de linguagem (DEC-0020).

## O tempo e a física no estado (DEC-0022)

- **Carimbo, não contagem:** o estado guarda o tick em que algo aconteceu (`buffered_tick = 1040`), como o "flash 12:30" no chat do LoL. A regra calcula `tick - buffered_tick <= buffer_ticks` (a janela é inclusiva, DEC-0039). O netfox só manda o que mudou, porque o diff de estado vem ligado (`netfox/rollback/enable_diff_states` em `addons/netfox/netfox.gd`, commit `cf5189d`), e o carimbo muda uma vez.
- **Ms para tick:** o tick mais próximo, e o empate sobe. Um teste falha se o erro passar de meio tick.

| Tempo do design | A 30 ticks | A 60 ticks |
|---|---|---|
| Coyote, 100 ms | 3 ticks (100 ms) | 6 ticks (100 ms) |
| Buffer, 150 ms | 5 ticks (167 ms, +11 %) | 9 ticks (150 ms) |
| Janela de parry, 80 ms (leitura do v0) | 2 ticks (67 ms, −17 %) | 5 ticks (83 ms, +4 %) |
| Esquiva invulnerável, 250 ms | 8 ticks (267 ms, +7 %) | 15 ticks (250 ms) |

- **Física derivada para o tick:** a configuração calcula velocidade e gravidade já sabendo o tamanho do tick. Com a fórmula contínua, o pulo de 1,2 m chegaria a 1,09 m a 30 ticks e a 1,14 m a 60. Um teste garante 1,2 m, com tolerância de 1 cm, nas duas taxas.
- **A configuração nasce na carga:** o `Match` carrega o `.tres`, em ms e metros, e cria o `MovementConfig` uma vez, com o tickrate como parâmetro (F-018 §1). O núcleo nunca carrega arquivo.

## As cenas (DEC-0022; aprovadas no plano, F-022)

```
Fighter                    o lutador (CharacterBody3D, script fino)
├── Collision              a cápsula de 1,8 m × 0,35 m
├── Input                  o input do dono (FighterInput)
├── RollbackSynchronizer   do netfox: grava as caixas a cada tick
├── TickInterpolator       do netfox: suaviza o desenho entre ticks
└── Visual                 o boneco; só lê o estado
```

```mermaid
flowchart TB
  main["Main<br/>a entrada: servidor dedicado, cliente ou sozinho (DEC-0026)"] --> match["Match<br/>carrega a configuração e cria tudo"]
  match --> arena["Arena<br/>blocos de 1, 2 e 3 m; pontos de nascimento;<br/>a régua do dash; as torres e o pilar do gancho;<br/>a borda de 50 m"]
  match --> fighters["Fighter × N<br/>2 no 1v1, 16 no 8v8"]
  match --> cam["CameraRig<br/>só para o lutador de quem joga"]
  match --> hud["Hud<br/>só com tela: a stamina, o modo, as recargas<br/>do dash e do gancho e a mira"]
  match --> options["OptionsScreen<br/>só com tela: o Esc abre as teclas,<br/>a sensibilidade e a escala (TASK-10.9)"]
  match --> cues["ManeuverCues<br/>os sinais das manobras; desenham só com tela"]
  match --> sounds["TokenSounds<br/>os sons dos tokens no bus leitura; tocam só com tela"]
```

O **HUD** só existe com tela. O `Match.watch` o cria para o lutador de quem joga quando o `DisplayServer` não é o `headless`, a mesma conferência da `Main`; o servidor dedicado e as rodadas sem tela, como o portão, nunca o criam. A cada quadro ele lê o estado exibido e o tick do netfox e calcula a barra pelo `Stamina.at`, sem timer próprio, então um rollback que reescreve o estado reescreve a barra junto (F-051 §3.4; TASK-10.2). Desde a TASK-10.4, ele mostra também o arco da recarga do dash, com os décimos de segundo que faltam, calculados do `dash_tick` e do tick (`visual-e-audio.md`). Na TASK-10.5, o modo ganhou o texto da corrida na parede, "Na parede" (`HUD_MODE_WALL_RUN`). Na TASK-10.6, ganhou o da puxada, "No gancho" (`HUD_MODE_GRAPPLE`), a linha da recarga do gancho acima da do dash, com o mesmo anel e os décimos calculados do `grapple_end_tick`, e a mira no centro da tela. A mira lança um raio só da tela, do ponto O exibido, pela câmera que o `Match` entrega ao HUD no `watch` e no `view`, e ganha o ponto quando o Q prenderia agora; o anel fica onde o raio se projeta na tela, o centro com a câmera livre (DEC-0045; TASK-10.11). Ela lê `Movement.can_grapple` e `Movement.in_reach` e nunca escreve o estado (`visual-e-audio.md`, "O gancho na tela").

Os caminhos do netfox, como `Input:jump` e `:state:mode`, seguem a árvore de cena, como as rotas de uma API. Mudar a árvore depois quebra todas as rotas juntas; por isso a árvore se decide agora.

## Os autoloads (DEC-0022)

Nenhum nosso; só os 14 que o netfox traz, como o `NetworkTime` (`AUTOLOADS` em `addons/netfox/netfox.gd` e em `addons/netfox.extras/netfox-extras.gd`, commit `cf5189d`). Eles ficam listados à mão no `project.godot`, com caminho `res://`, porque o plugin os registraria com `uid://` e quebraria o primeiro import (#659). O teste de configurações guarda o mapa exato, e falha também se aparecer um autoload nosso (DEC-0023). Uma variável global fica fora das caixas e não volta no tempo no rollback. A configuração é passada à mão, como prop drilling no React. Um autoload futuro, como as preferências do jogador, só entra com DEC própria e se nunca for lido dentro do tick.

## As pastas (DEC-0005; nomes da DEC-0022, aprovados no plano, F-022)

```
core/fighter/   estado, input do tick, fatos, regras e a configuração do lutador
core/time/      ms para tick
common/         código compartilhado
data/           os .tres e as classes deles (movement_data.gd e movement_v0.tres)
assets/         arte e áudio, no LFS, com CREDITS.md
addons/         gdUnit4 e o netfox (core, extras e internals; DEC-0023)
fighter/        a cena do lutador, o FighterInput, o CameraRig, os sinais das manobras, os sons dos
                tokens e o bot de teste
arena/          a arena e os blocos
match/          a partida
main/           a Main, os argumentos, o arquivo de parada e a medição de fps
net/            o aperto de mão, a sala e o gravador da corrida de 30 s
ui/             o HUD, o Theme único e os textos da tela, por chave de tradução
test/           espelha o código: test/core/fighter/...; a referência em test/reference/
tools/          o portão, as checagens e os scripts de rede, de build e de release
```

Na raiz, o `Dockerfile` é a receita da imagem do servidor (DEC-0032 §1; `rede.md` §10), e o `default_bus_layout.tres` guarda os buses de som, no caminho padrão que o Godot carrega ao abrir, sem linha no `project.godot` (DEC-0031 §4; TASK-12.6).

O **jogador** é a pessoa; o **lutador** é o boneco, que também pode ser de um bot. É a diferença entre o invocador e o campeão no LoL.

## A tipagem (DEC-0005, DEC-0022)

- Declaração sem tipo e acesso inseguro são erro no projeto todo. É o `strict` do TypeScript. Os addons ficam de fora pelo `directory_rules`.
- **O furo do portão fechou:** antes, ele só pegava esses erros num script que algum teste carregasse. Desde a TASK-6, o passo "compilar tudo" carrega todos os nossos scripts numa execução só do Godot, em uns 4 s (F-049 §5), e os canários provam a cada rodada que ele ainda barra (F-039; DEC-0027).

## O que o Desenho 3 provou (TASK-5)

O Desenho 2 leu o netfox no código-fonte, na `main`, commit `cf5189d` (26/09/2026), sem instalar. O Desenho 3 o rodou no 4.7.2 e o pôs em `addons/` (DEC-0023).

| O que se apoia no netfox | Arquivo que confirma (commit `cf5189d`) | Situação |
|---|---|---|
| Cada propriedade é gravada por valor: lê com `get_indexed`, restaura com `set_indexed` | `addons/netfox/servers/data/snapshot.gd` | Confirmado no código |
| O caminho `:state:mode` lê o campo de dentro do objeto `state` | `addons/netfox/servers/data/property-pool.gd`; `addons/netfox/properties/property-entry.gd` | Confirmado no código |
| O estado é restaurado antes de cada tick re-simulado e gravado depois | `addons/netfox/rollback/rollback-synchronizer.gd` | Confirmado no código |
| `_rollback_tick(delta, tick, is_fresh)`, na ordem da árvore de cena | `addons/netfox/servers/rollback-simulation-server.gd` | Confirmado no código |
| O input é capturado uma vez por loop de ticks; o toque vale um tick | `docs/netfox/tutorials/input-gathering-tips-and-tricks.md` | Confirmado na documentação |
| A `RewindableStateMachine` é plana e grava só o nome | `addons/netfox.extras/state-machine/rewindable-state-machine.gd` | Confirmado no código |

**As três hipóteses do Desenho 2, testadas com o netfox rodando no 4.7.2.** O método, os números e o que sobrou estão no `rede.md` §4.

| Hipótese | Resultado |
|---|---|
| 1. O caminho aninhado `:state:mode` grava, restaura e vai pela rede | **Provada:** 0 divergências na SyncTest com os campos envenenados, e 349 de 349 pulos pela rede (F-025 §2; F-026 §3) |
| 2. O contorno do transform deixa um lutador colidir com o outro na posição certa ao refazer | **Provada, com o contorno:** de 786 para 6 divergências a 30 ticks, e de 1.897 para 32 a 60. As que sobram são de um lutador em pé na cabeça do outro (F-025 §3; Q-16) |
| 3. Guardar `on_floor` no estado substitui o movimento extra de velocidade zero | **Derrubada:** o `move_and_slide()` guarda o próprio "estava no chão". O contorno D zera as divergências e substitui essa hipótese (F-025 §4; DEC-0025) |
