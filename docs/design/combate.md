---
revisado_em: 2026-12-07
fontes: [F-001, F-012, F-027, F-028, F-032, F-053, F-061, F-062, F-063, F-073, F-083, F-139, F-166, F-172, F-173, F-174, F-175, F-176, F-178, F-180, F-181, F-182, F-188, F-190, F-191, F-198, F-207, F-208, F-209, F-210, F-223]
---

# Combate

Estado atual: o v0 do duelo, fechado no desenho do duelo, a primeira rodada da fase 2 (TASK-12; DEC-0036). Os números são v0 do Claude, para o Arthur julgar jogando (DEC-0017); a vitrine "O desenho do duelo" os mostra em linhas do tempo (DEC-0019). O que o estudo trouxe como "números de partida, não medidos" (F-001) passou por duas sondas (F-027; F-061 a F-063) e por uma pesquisa verificada da tribo (F-173); o que mudou está marcado, com o motivo. A matriz de posição, a esquiva como dash e o boneco da fase foram escolhidos pelo Arthur na rodada 2 (F-174 §2; DEC-0050).

## A referência: Naraka (F-001)

- **O triângulo:** carregado vence básico, parry vence carregado e básico vence parry.
- **As críticas:**
  - o gancho ilimitado vira spam;
  - as armas de longe são fracas no duelo e "baratas" em grupo;
  - o arco foi enfraquecido três vezes por entrar em combo.

## O triângulo e como ele se sustenta

Cada perna do triângulo é uma regra concreta, não uma intenção (F-173 §1, P5 e P6; C17 e C18):

| Perna | A regra que a sustenta | De onde vem |
|---|---|---|
| Carregado vence leve | **Armadura:** durante toda a preparação do carregado, um leve que acerta tira o dano e não interrompe. Sem ela, um leve começado junto pega aos 15 ticks e o carregado só aos 42, e o triângulo se inverte | O Naraka dá armadura durante toda a carga (F-173 §1 C17). No For Honor e no Chivalry, sem armadura, o leve interrompe o pesado (F-173 §1 C11 e C15) |
| Parry vence carregado | **A janela de 200 ms** nos últimos 200 ms da preparação fixa do carregado, e um carregado inteiro garantido para quem apara | A janela do For Honor (de 300 a 100 ms antes do contato) e a do Sekiro (12 frames) são de 200 ms (F-173 §1 C01 e C19) |
| Leve vence parry | **O leve não se apara:** a postura do parry não para o leve, que pega e dá o tranco. Um parry no vazio custa 450 ms de recuperação | No Naraka, os básicos não se aparam (F-173 §1 C18) |

## Princípios v0 (F-001)

- Tempo de animação fixo: o jogador não deforma a animação (lição do Mordhau; DEC-0014).
- Antecipação proporcional ao dano: o leve de 12 prepara em 250 ms (DEC-0052), o carregado de 30 em 700.
- Indicador visual no mundo e som: os três canais por estado (DEC-0031).
- Feint custa stamina (DEC-0016).
- Arma de longe paga antes do tiro.
- No ar ninguém se defende, e quem atira de longe usa projétil.
- Troca de arma com tempo fixo e sem cancelamento (lição do shotgun do GunZ).
- Uma barra de stamina para tudo.
- **Novo no duelo:** cada risco maior paga mais. O bloqueio dá a vez; o parry e a quebra sem resposta dão um carregado inteiro ("A escada de recompensa", abaixo; F-173 §1).

## Equipamento v0 (F-001)

O equipamento tem três slots:

- **Corpo a corpo:** espada longa, lâminas duplas ou lança. **Na fase 2, só a espada longa.**
- **Distância:** arco, pistola ou mosquete. Entram no marco do arco e das armas, entre a fase 3 e a 4 (DEC-0036).
- **Utilitário:** gancho de 6 s, fumaça ou âncora. Na fase 2, só o gancho, que já existe (`movimento.md`).

Regras de balanceamento:

- A tabela de atributos fica visível no jogo.
- Ajuste se uma combinação passar de 55% de vitória no 1v1 ou de 40% de escolha no 4v4.
- No máximo 2 armas de fogo por time no ranqueado.

## Os golpes e as defesas

Os tempos seguem o formato preparação / ativo / recuperação. No código, tudo vira tick (DEC-0004, regra 3): a 60 ticks, 1 tick são 16,7 ms, e o arredondamento é para o tick mais próximo, com o empate subindo (DEC-0022). "Contato" é o primeiro tick ativo em que a lâmina toca o corpo.

| Ação | Tempos (ms) | Em ticks | Stamina | Dano | O que mudou e por quê |
|---|---|---|---|---|---|
| Golpe leve | 250 / 100 / 200 | 15 / 6 / 12 | 8, no início | 12 | **O leve rápido, decidido pelo Arthur jogando (F-180 §2; DEC-0052):** o leve que se defende segurando a guarda antes, e não reagindo. Com 400 / 100 / 250, o Arthur jogou e disse "parece que é um golpe pesado. Porque ele demora, você não pode se mexer muito"; o replay mostrou 42 cliques na preparação, uns 250 ms depois do anterior (F-178). Os 400 tinham nascido do "não tinha nem como reagir" da sonda, que foi com ping de 100 ms (F-062 §1), e do leve mais rápido do For Honor, 500 ms em 77 de 79 golpes (F-173 §1 C04); mas a regra dos tokens já dizia que ninguém reage ao leve (`visual-e-audio.md`, "O HUD do duelo"). O jogo de reação fica no carregado e na quebra. O dano era "sem número" (F-083 §5): 12 é ≈ 1/8 da vida, a proporção do leve do For Honor (F-173 §2). **Não se apara** |
| Golpe carregado | 700 / 120 / 450, preparação fixa | 42 / 7 / 27 | 25, pagos na soltura; precisa de 25 para começar | 30 | A carga sorteada entre 500 e 900 deu 0 parries em 21 ao Arthur, porque ninguém sabia quando a lâmina descia (F-063 §3; Q-21). Com a preparação fixa, o parry vira tempo, como os 3 parries dele no leve de preparação fixa (F-063 §2). O For Honor tem os pesados fixos em 800 ou 900 ms (F-173 §1 C04). **Armadura contra leves** durante a preparação |
| Quebra de guarda | 350 / 100 / 400 | 21 / 6 / 24 | 15, no início | 0 | A preparação fica rápida de propósito: a defesa não é escolher durante ela, e sim **o tech**, 333 ms depois do contato ("A quebra de guarda e o tech"; Q-25). Sem tech, 1.200 ms de tranco e um carregado garantido (F-208) |
| Bloqueio | sobe em 100; vale enquanto segurar | 6 | 5 por leve bloqueado, 15 por carregado bloqueado | — | Era "10 por golpe" (F-001). Se bloquear custasse mais que o leve (8), quem só bloqueia perderia a guerra de stamina para o spam de leve; o carregado pesa na guarda, e é ele e a quebra que a abrem. Com a guarda alta, anda-se a 3 m/s ("A guarda andando") |
| Parry | janela de 200 desde o aperto; recupera 200 se aparou, 450 se não | 12; 12 ou 27 | 15, no aperto | — | O v0 "80 / 200 (400 se errar)" admitia duas leituras (`combate.md` anterior); fecha como janela de 200 e recuperação de 200 ou 450. Os 80 ms ficavam abaixo de toda referência medida (F-173 §1 P6; Q-21). **Só apara o carregado** |
| Esquiva | é o dash: 200, invulnerável de 50 a 167 | 12; ticks 3 a 10 | 15, no início | — | Escolha do Arthur na rodada 2 (F-174 §2; DEC-0050): uma tecla só. O dash ganha a invulnerabilidade e segue só no chão, com a recarga de 400 ms (`movimento.md`, "Dash"); assim "no ar ninguém se defende" nasce de graça. Os dois últimos ticks são vulneráveis: um carregado atrasado pega o fim do dash. O v0 do estudo tinha "60, com 250 invulnerável" numa esquiva à parte (F-001) |
| Finta | corta a preparação do carregado até 450 ms; recupera 200 | até 27; 12 | 15, no aperto | — | Só do carregado, e só antes de a janela do parry abrir (500 ms). O carregado fintado não paga os 25: o preço da finta são os 15 (DEC-0016). O For Honor finta até 400 ms antes do contato e recupera em 200 (F-173 §1 §1) |
| Troca de arma | 700 | 42 | — | — | Sem cancelamento. Entra com o arco e as armas |

**A stamina no combate.** O leve, a quebra, o parry, a finta e o dash pagam no início; o carregado paga os 25 na soltura, mas só começa com 25 na barra. Sem stamina para pagar, a ação não sai e o aperto espera na vaga do buffer (`movimento.md`, "Stamina"). O bloqueio paga no contato: com menos de 5 (ou 15 contra o carregado) na barra, a guarda cai e o golpe pega, com o tranco. A barra, a espera de 800 ms e a recuperação de 30 por segundo são as do `movimento.md`. No v0 não existe estado "cansado" além disso: o For Honor deixa quem está sem stamina lento e fácil de aparar, e o Chivalry desarma (F-173 §1 C12 e C14); se o duelo pedir, é número novo.

**As teclas** (F-175 §2; F-182 §2; F-191 §2; F-207): o leve no aperto do botão esquerdo do mouse, a guarda no direito segurado, o carregado no E e o parry no F, os dois num aperto só, e a quebra e o tech no aperto do botão do meio, como no For Honor; a finta é o aperto do botão direito durante a preparação do carregado ("A finta"). Todas por posição física e remapeáveis (DEC-0031 §8). O carregado não é o clique segurado: com o leve no aperto do clique, o leve teria de esperar a soltura, ou todo leve poderia virar azul no meio (F-175 §1; F-191 §1).

## O tranco e a vantagem (Q-10)

O **tranco** é o tempo em que quem levou (hitstun) ou bloqueou (blockstun) um golpe não age. A **vantagem** é quem volta a agir primeiro, e com quantos ticks de folga: `tranco de quem leva − o que falta a quem bateu`, onde o que falta é o resto do ativo mais a recuperação, contando do contato no primeiro tick ativo (F-173 §1, P1). Como o cooldown no LoL: quem tem a skill de volta antes "ganha a próxima".

| Troca | Tranco | Quem bateu ainda ocupado | Vantagem | O que garante |
|---|---|---|---|---|
| Leve acerta | 400 ms, 24 ticks | 300 ms, 18 ticks | quem bateu +6 | Nada: o leve seguinte pegaria no tick 33 e a guarda do outro já sobe no 30. Iniciativa, não combo (DEC-0052) |
| Leve bloqueado | 250 ms, 15 ticks | 300 ms, 18 ticks | quem bloqueou +3 | Nada: o leve é seguro. Quem bloqueou ganha a vez, por pouco: quem apertar primeiro depois do bloqueio pega primeiro (DEC-0052) |
| Carregado acerta | 700 ms, 42 ticks | 570 ms, 34 ticks | quem bateu +8 | Nada garantido; os 30 já saíram |
| Carregado bloqueado | 417 ms, 25 ticks | 570 ms, 34 ticks | quem bloqueou +9 | Nada: o bloqueio dá a vez, e o parry dá o castigo (F-173 §1, P4) |
| Carregado aparado | quem foi aparado: 900 ms, 54 ticks, mais 9 ticks de hitstop sozinho | quem aparou recupera em 200 ms, 12 ticks | quem aparou +51 | **Um carregado garantido:** começa no tick 12, pega no 54; o outro só volta a agir no 63, e a guarda dele só subiria no 69 |
| Quebra sem tech | quem levou: 1.200 ms, 72 ticks, do contato, mais os 4 da paradinha | quem agarrou solta no fim da janela do tech, tick 20, mais os 4 da paradinha | quem agarrou +52 | **Um carregado garantido:** pega no tick 62, e o outro só volta a agir no 72: nem a guarda, nem o parry, nem o dash chegam a tempo. Com a paradinha, que empurra os dois relógios juntos, são os ticks 24, 66 e 76 ("A quebra, o tech e a esquiva no tick"). Com 1.000 ms, o parry ou o dash do tick 60 escapavam (F-208) |
| Quebra com tech | os dois presos 333 ms, 20 ticks | — | quem respondeu +2 | Nada: tudo recomeça, com 33 ms a favor de quem respondeu (For Honor, F-173 §1 C09) |
| Parry no vazio | quem apertou: 450 ms, 27 ticks | — | o outro +27 | A finta que puxou o parry já tem o leve na vaga: ele pega antes de o parry voltar |
| Leve contra leve, começados juntos | os dois: 24 ticks | — | neutra | Troca: os dois levam 12 |
| Carregado contra carregado | os dois: 42 ticks | — | neutra | Troca: os dois levam 30. Como o "clash" do Naraka (F-173 §1) |

**Por que "seguro" aqui é diferente do jogo de luta.** No Street Fighter e no Tekken, bloquear é instantâneo; aqui, a guarda leva 6 ticks para subir. Um golpe bloqueado só vira castigo quando a desvantagem de quem bateu passa de 9 ticks: os 15 da preparação do leve menos os 6 da guarda (F-173 §1, P2; DEC-0052); com o leve de 400 ms eram 18. Nenhum golpe v0 passa disso no bloqueio: o carregado bloqueado dá 9, exatamente no limite; só o parry e a quebra sem tech passam, e por isso só eles garantem dano.

**Hitstun maior que blockstun**, sempre, como no Tekken (F-173 §1 C22): levar um golpe custa mais tempo do que bloqueá-lo.

**O tranco no tick** (TASK-12.2; leitura v0 do Claude, F-182, contexto). O tranco conta do tick do contato: quem levou um leve volta a agir no tick contato + 24, e quem bloqueou, no contato + 15, mais a paradinha. Como quem defende só vê o contato um tick depois, pela foto (DEC-0051 §3), o tick do contato já passou para ele, e um golpe que ele começou nesse tick acaba quando o tranco chega. Um golpe novo no meio do tranco o recomeça do contato novo. Quem levou guarda o tick do contato no golpe levado, e quem bloqueou, no golpe bloqueado: são as chaves dos sinais e o que quem bateu lê para saber o resultado (DEC-0055). Depois do blockstun, com o botão ainda segurado, a guarda já está alta, sem subir de novo.

**O tranco e o corpo.** No tranco não há input de movimento nem de ação; a gravidade continua, e a velocidade horizontal cai pela desaceleração do chão. No ar, o corpo segue a trajetória. Um golpe não empurra no v0: o recuo do corpo é só pose (DEC-0031, "Reação").

## A armadura do carregado

Durante toda a preparação do carregado (os 42 ticks), um leve que acerta tira os 12 de vida e **não** interrompe: não há tranco, e a preparação segue. A armadura vale só contra leves. A quebra de guarda agarra quem está em preparação; o parry não se aplica (ele apara o carregado, não o contrário); outro carregado é troca; a esquiva nem entra. A recuperação do carregado não tem armadura. Começar no tick 0 é a regra mais simples de ler (F-173 §1, R6); a alternativa, começar aos 100 ms como alguns finalizadores do For Honor (F-173 §1 C11), fica como ajuste se o leve parecer inútil contra quem carrega.

## O parry (Q-21)

- **O que apara:** só o carregado. O leve pega na postura do parry e dá o tranco; a quebra agarra quem está na postura. No refino da TASK-12.3, o Arthur manteve o leve sem parry, contra a ideia de refletir também o leve: com o leve de 250 ms, aparar seria palpite, e o parry viraria spam (F-190; F-191 §2).
- **A tecla:** o F, num aperto só, como na sonda (F-063; F-191 §2).
- **A janela:** 200 ms (12 ticks) a partir do aperto. Como a preparação do carregado é fixa, a janela útil são os últimos 200 ms dela: quem vê o azul no tick 0 aperta entre 500 e 700 ms. É acerto de tempo guiado pela preparação que se vê, não reação ao início (F-053 §2.4; F-063 §3): a pessoa conta até o fim.
- **O acerto:** o "clang", o flash e as faíscas nos dois (DEC-0031); quem foi aparado congela 9 ticks sozinho e fica 900 ms sem agir; quem aparou recupera em 200 ms e tem um carregado garantido.
- **O erro:** 450 ms de recuperação, de pé, lendo o que vem. Um parry apertado por medo aos 300 ms fecha a janela aos 500, antes do contato, e os 450 ms pegam a pessoa parada: é o 0 em 21 da sonda, agora com uma causa visível (F-063 §3).
- **Contra spam:** a recuperação do erro e "o leve não se apara" bastam no v0. O Sekiro encolhe a janela a cada aperto (F-173 §1 C19); fica como ajuste se o duelo pedir. É o "não existe parry infinito" do Arthur (F-188 §2): cada aperto ocupa 39 ticks e só cobre 12, e a barra de 100 paga seis seguidos.
- **O combo depois do parry:** o Arthur imaginou "dois golpes e um golpe forte" (F-188 §2). No v0, o parry garante um golpe só, o carregado ou o leve, até ele jogar e julgar; o combo fica na Q-55 (F-191 §2).
- **Na rede:** o parry é defesa por tempo, julgada na tela de quem defende (DEC-0026 §3). A fase 2 escreve a regra com `view_lag` zero.

## A quebra de guarda e o tech (Q-25)

A sonda provou que escolher entre parry, guarda e esquiva durante uma preparação de 350 ms não cabe na reação de escolha: 20 de 22 falharam, e a mão vermelha não mudou a resposta (F-063 §3). A quebra fica rápida de propósito, e a defesa muda de lugar, como no For Honor (F-173 §1 C08, P7):

1. **A quebra agarra** quem está parado, bloqueando, na postura do parry, na recuperação de um golpe, no tranco de bloqueio ou na preparação de um carregado; a lista inteira, com a preparação de qualquer golpe e a finta, está em "A quebra, o tech e a esquiva no tick" (DEC-0058). Não agarra quem está no ar, no dash invulnerável, nem quem acerta antes: a quebra não tem armadura, e um leve que pega durante os 350 ms a derruba. Começando juntos, o leve (contato no tick 15) chega antes da quebra (21): quem ataca derruba a quebra, e ela vence quem espera (DEC-0052).
2. **No contato, os dois ficam presos** 333 ms (20 ticks): a animação do agarrão. Nesse tempo, quem foi agarrado pode apertar a própria tecla da quebra: **o tech**. É reação simples a um estímulo só ("fui agarrado"), que cabe nos 213 a 273 ms medidos (F-053 §2.3), com folga de 60 a 120 ms.
3. **Com o tech,** os dois se soltam no fim dos 20 ticks, e quem respondeu fica 2 ticks à frente (os 33 ms do For Honor, F-173 §1 C09). Tudo recomeça.
4. **Sem o tech,** quem foi agarrado fica 1.200 ms (72 ticks) sem agir, contados do contato; quem agarrou solta no tick 20 e tem um carregado garantido: pega no 62, antes de o outro poder agir (com os 4 ticks da paradinha, que empurram os dois relógios juntos, são os ticks 24, 66 e 76), e quem agarrou ainda tem 9 ticks de folga para começá-lo. O garantido vale contra toda resposta que sai na hora, o parry e o dash, e não só contra a guarda (F-208). A quebra não tira vida: o carregado tira.
5. **No vazio** (esquivada, ou o alvo saiu do alcance), a quebra recupera em 400 ms, e quem esquivou ganha a vez e a posição.

A quebra continua "não reagível por escolha" na preparação, e isso é desenho: ela é a ferramenta contra quem só bloqueia. Uma quebra reagível na preparação precisaria de 500 ms ou mais, e aí a esquiva passaria sempre, e a quebra perderia a função (F-173 §1 R8).

## A esquiva e o dash (DEC-0050)

Escolha do Arthur na rodada 2 (F-174 §2; DEC-0050): a esquiva **é** o dash. O dash de 4 m em 200 ms (`movimento.md`, "Dash") ganha invulnerabilidade dos 50 aos 167 ms (ticks 3 a 10), mantém os 15 de stamina, a recarga de 400 ms e a regra "só no chão". O que isso dá: uma tecla a menos para aprender, e "no ar ninguém se defende" como consequência, não como regra à parte. O preço: a esquiva leva o corpo 4 m para fora do alcance, então ela dá a vez e a posição, nunca um castigo garantido; e os ticks 1, 2, 11 e 12 são vulneráveis, para um carregado atrasado pegar o fim do dash. Um golpe que pega nesses ticks interrompe o dash. A alternativa recusada era a esquiva do estudo à parte: 60 ms de preparação, 250 invulnerável, recuperação de 200, 20 de stamina, 2 m, numa tecla nova (F-001).

## A finta

Só o carregado finta, até 450 ms (27 ticks) da preparação, antes de a janela do parry abrir aos 500. A finta corta a preparação, custa 15 e recupera em 200 ms; o carregado fintado não paga os 25. O que ela faz: quem viu o azul e apertou o parry cedo paga os 450 ms, e o leve que a finta já deixou na vaga pega antes de ele voltar. Ela cumpre as quatro condições da DEC-0016: está na lista, tem preço, tem aviso (a pose volta num estalo, com o estalo seco) e tem janela larga.

A tecla é a da guarda, o botão direito: apertá-lo durante a preparação do carregado finta, como a "finta para a guarda" do Mordhau (F-191 §2). Só o aperto conta: quem já segurava a guarda quando o carregado começou não finta sem querer. Depois dos 200 ms da finta, com o botão ainda segurado, a guarda sobe sozinha, como depois de um golpe ("A guarda andando").

## O bloqueio, a guarda andando e a stamina

- **A tecla:** o botão direito do mouse, segurado, por posição física e remapeável (F-182 §2; DEC-0054; DEC-0031 §8).
- **Segurar** a tecla levanta a guarda em 100 ms (6 ticks); soltar derruba na hora. A guarda alta bloqueia o leve e o carregado, não a quebra.
- **A guarda pela frente** (DEC-0054): ela bloqueia o golpe de quem está a até 90° de onde o corpo olha, medido no plano do chão, do eixo de quem defende ao eixo de quem ataca. Além disso, pelas costas, o golpe pega como se não houvesse guarda. Com a guarda alta, o corpo olha para onde a câmera olha: virar a câmera vira a guarda.
- **A guarda andando:** com a guarda alta, o corpo anda a até 3 m/s em qualquer direção (o "modo de guarda" que o `movimento.md`, "Chão", deixava para o combate); não há corrida com a guarda. Pular, dar o dash ou golpear derrubam a guarda: o comando sai e a guarda cai. Com o botão ainda apertado, ela sobe sozinha de novo, em 6 ticks, assim que o corpo está em pé no chão, sem golpe e sem tranco. No ar, na parede e na puxada não há guarda, nem com o cabo do gancho no ar ("A matriz no tick"; DEC-0061). Leitura v0 do Claude (F-182, contexto).
- **Quando o bloqueio vale** (DEC-0051 §3): quem defende aplica o contato no tick seguinte, pela foto, e o bloqueio vale se a guarda estava alta, com os 6 ticks completos e o atacante na frente, no tick do contato. Leitura v0 do Claude.
- **O custo:** 5 de stamina por leve bloqueado e 15 por carregado bloqueado, pagos no contato. O For Honor não cobra stamina de quem bloqueia; o Chivalry cobra um terço do dano (F-173 §1 C14). O v0 fica no meio: bloquear leve é sustentável, bloquear carregado cansa.
- **Sem stamina** para o custo, a guarda cai no golpe: o golpe pega com o tranco cheio.

## A lâmina e o contato (DEC-0026 §4)

A conta do golpe é do núcleo, com formas simples: a lâmina é um segmento com raio, e o corpo é a cápsula de 1,8 m × 0,35 m. O teste usa a fatia varrida de cada tick. Os números v0:

| Número | Valor | Unidade | Nota |
|---|---|---|---|
| A mão | 0,6 m do eixo do corpo, a 1,3 m de altura | m | Onde a lâmina começa |
| Comprimento da lâmina | 1,4 | m | A ponta a 2,0 m do eixo |
| Raio da lâmina | 0,08 | m | A espessura do contato |
| Alcance efetivo | ≈ 2,4 | m, centro a centro | Ponta mais raio mais o raio da cápsula; dentro do arco |
| Leve | arco horizontal de 120° (±60° da frente), a 1,3 m, varrido nos 6 ticks do ativo | ° | Do lado da mão para o outro |
| Carregado | corte de cima para baixo no plano da frente, de 2,2 m a 0,6 m de altura, nos 7 ticks | m | A ponta chega a 2,0 m à frente |
| Quebra de guarda | a mão em linha reta até 1,2 m, a 1,3 m de altura, rumo ao ponto da linha da mira a 1,2 m, nos 6 ticks | m | Agarra um corpo cujo eixo está a até ≈ 1,55 m; com a mira no eixo do alvo, dos corpos encostados (0,70 m) a 1,55 m na câmera centrada, a padrão, e de 0,88 a 1,48 m na câmera do ombro (F-209; DEC-0058; DEC-0059) |
| O leve no ar | o mesmo arco, inclinado 45° para baixo | ° | O golpe de quem está no alto ("A matriz de posição") |
| Direção | do eixo do corpo para o ponto da linha da mira a 2,0 m dele, a convergência, fixada no último tick da preparação | — | Na câmera padrão, a centrada, o ombro é 0 e a linha da mira passa pelo eixo do corpo: o golpe sai na própria direção da câmera, sem giro (DEC-0059, "Consequências"). Na câmera do ombro, a opção `--camera=shoulder` do Sozinho (DEC-0059 §1), a câmera fica 0,8 m à direita do corpo, e a lâmina sai da mão, então só cruza a linha da mira num ponto: o golpe gira ≈ 23,58° para a direita do yaw da câmera. Durante a preparação, a direção e o corpo acompanham a câmera; no ativo e na recuperação, não. Sem travar a mira no oponente: o ponto é fixo e não depende de onde o outro está ("A espada na mira"; DEC-0057). Na quebra, o ponto fica a 1,2 m, onde a mão chega, e a mão gira ≈ 41,81° com a câmera do ombro (F-209; DEC-0058) |
| Convergência | 2,0 na espada; 1,2 na quebra | m do eixo do corpo, na linha da mira | Onde a arma cruza a linha da mira: a ponta da lâmina, ou o fim da mão na quebra. Com a mira no eixo do alvo e a câmera centrada, a padrão, a arma sai pela própria linha da mira: o leve e o carregado pegam dos corpos encostados, a 0,70 m de centro a centro, até 2,43 m (a ponta, 2,0 m, mais os 0,43 do toque), e a quebra até 1,55 m (DEC-0059). Com a câmera do ombro, o carregado pega de 1,11 a 2,40 m, o leve de 0,80 a 2,42 m e a quebra de 0,88 a 1,48 m. Escolhas do Arthur (F-198 §2; DEC-0057; F-209; DEC-0058) |
| Um acerto por janela ativa (Q-26) | cada golpe acerta cada alvo no máximo uma vez | — | O estado guarda quem o golpe já acertou. Na sonda, a lâmina parada no corpo recomeçava o tranco 4 vezes em 24 ticks (F-073 §4); é a regra do Tekken (F-173 §1 C23). Um teste do núcleo prova com a lâmina parada dentro do corpo por todo o ativo |
| Parede no meio | não bloqueia no v0 | — | DEC-0026 §4 |
| Dois golpes no mesmo tick | os dois pegam: troca | — | Sem prioridade entre eles |

### A espada na mira (TASK-12.14; DEC-0057)

Como o golpe vai para onde a mira aponta. Com a câmera do ombro, a lâmina sai da mão, e a linha da mira corre 0,8 m à direita do corpo (DEC-0045), então a espada só cruza a linha da mira num ponto, a convergência. Desde a TASK-12.16, a câmera padrão é a centrada (DEC-0059 §1): o ombro é 0, e o golpe sai na própria direção da câmera, sem compensação para o lado, em qualquer distância (DEC-0059, "Consequências"). A conta abaixo é a mesma nas duas câmeras; os números com 0,8 m valem na câmera do ombro, a opção `--camera=shoulder` do Sozinho. O raio do gancho não tem esse problema, porque sai do próprio ponto O. O Arthur escolheu o ponto fixo (F-198 §2), sobre a medição do replay de 30/10 (F-198, contexto) e a pesquisa da F-200. A regra vale para o leve e o carregado, e o boneco mira como gente (F-197 §1).

- **Os nomes no código:**
  - a convergência é de cada golpe desde a TASK-12.4: `AttackData.aim_convergence_m`, 2,0 no leve e no carregado e 1,2 na quebra do `combat_v0.tres`, e `AttackConfig.aim_convergence` (DEC-0058). Antes, era uma só, `CombatData.aim_convergence_m`;
  - a direção é `Aim.swing_yaw(yaw, side, convergence)`, uma função pura do núcleo;
  - o ombro é o `MovementData.aim_side_m`, cópia do da câmera (DEC-0059 §2): 0 no padrão, 0,8 m na câmera do ombro.
- **A conta:** em cada tick da preparação, a direção do golpe é o yaw da câmera menos asen(ombro / convergência), 23,58° para a direita com o ombro de 0,8 m e a convergência de 2,0 m, e o próprio yaw da câmera com o ombro 0 do padrão (DEC-0059, "Consequências"). O pitch não entra. A convergência é positiva e maior que o ombro; se não for, a razão fica presa em 1 e o giro para em 90°, sem NaN.
- **O corpo** olha para a direção do golpe da preparação ao fim, e não para a câmera. A câmera e a mira não se mexem.
- **Onde pega,** com a mira no eixo do alvo e os dois no mesmo chão:
  - na câmera centrada, a padrão, a lâmina sai pela linha da mira, e o leve e o carregado pegam dos corpos encostados (0,70 m) até 2,43 m de centro a centro. O teste da câmera centrada confere o toque de 0,9 a 2,4 m e o erro a 2,5 m (`combat_centered_camera_test.gd`; DEC-0059). Os números abaixo são os da câmera do ombro, a de quando foram medidos (DEC-0057);
  - o carregado, de 1,11 a 2,40 m de centro a centro. Mais perto que 1,1 m, a lâmina ainda não chegou à linha da mira e passa ao lado dela; mais longe que 2,4 m, falta alcance;
  - o leve, de 0,80 a 2,42 m;
  - na sessão de 30/10, os 21 carregados ao alcance começaram entre 1,46 e 2,18 m, e os dois nunca ficaram a menos de 1,46 m (vitrine "A espada na mira").
- **O boneco e o bot miram como gente:** o yaw que eles mandam põe a linha da mira deles, saindo do ponto O deles, no eixo do outro. A conta é o yaw dos pés deles aos pés do outro mais asen(ombro / distância), com a distância no plano do chão maior que o ombro; mais perto, só o yaw dos pés aos pés. Eles só produzem input (DEC-0022), e o golpe deles converge como o de quem joga. Com o ombro 0 do padrão, a conta dá o yaw dos pés aos pés, e o golpe deles também vem reto (DEC-0059, "Consequências").
- **O que não muda:** a guarda e o parry medem a frente pelo corpo de quem defende, que olha para a câmera fora do golpe; o raio do gancho sai do ponto O.

### O leve no tick (TASK-12.1; DEC-0051)

Como as regras acima viram ticks. O que não estava no papel é leitura v0 do Claude (DEC-0017), salvo a tecla, escolha do Arthur (F-175 §2), e o leve rápido que não freia o corpo, decidido por ele jogando (F-180; DEC-0052).

- **Quando o leve sai:** em pé no chão (o modo `GROUND`, fora da cabeça de outro lutador; `movimento.md`, "O corpo"), sem golpe em curso e com 8 de stamina, pagos no primeiro tick da preparação. Desde a TASK-12.5, também no modo `AIR`, como o golpe que desce, um por impulso ("A matriz no tick"; DEC-0053; DEC-0061); na parede, na puxada e com o cabo do gancho no ar, não sai. Fora disso, o aperto espera na vaga do buffer pelos 150 ms (`movimento.md`, "Perdão" e "Stamina"). Num dash, o leve guardado sai no tick seguinte ao da saída do dash, e não nele: o combate decide antes do movimento, e é o movimento que termina o dash (DEC-0051 §2). A tecla é o botão esquerdo do mouse, remapeável (F-175 §2; DEC-0031 §8).
- **A vaga dividida:** uma vaga só para todo comando (DEC-0039). No mesmo tick, o pulo vence o dash, que vence o gancho, que vence o leve: qualquer tecla de movimento apertada junto com o leve leva a vaga.
- **As fases:** a preparação de 15 ticks, o ativo de 6 e a recuperação de 12 (DEC-0052; eram 24, 6 e 15), um depois do outro, contados do tick em que cada fase começou. Nenhum input corta a sequência (DEC-0016).
- **O corpo durante o golpe** (DEC-0052): o leve não freia o corpo. Em pé, valem as regras do chão: o corpo corre a até 7 m/s, acelera e para como sempre, e a preparação de 250 ms soma até 1,75 m de alcance. O andar devagar de 3 m/s fica para a guarda e para o carregado. Com o leve de 400 ms, o golpe andava a 3 m/s (F-175 §2). Nenhum comando sai da vaga durante o golpe: um pulo, um dash ou um gancho apertados nele esperam e saem no primeiro tick depois da recuperação, se ainda estiverem nos 150 ms. Saindo de uma beirada no meio do golpe, valem as regras do ar, e o golpe continua.
- **A direção:** em cada tick da preparação, a direção do golpe segue a câmera pela convergência, e o corpo olha para ela ("A espada na mira"; DEC-0057): na câmera padrão, a centrada, é o próprio yaw da câmera (DEC-0059, "Consequências"); na câmera do ombro, 23,58° à direita dele. Até a TASK-12.14, ela era o próprio yaw da câmera. Do primeiro tick ativo ao fim da recuperação, ela fica, e o corpo olha para ela, por mais que a câmera gire.
- **O arco do leve:** da direita, o lado da mão, para a esquerda: de −60° a +60° da direção do golpe, com o ângulo positivo girando para a esquerda, como o yaw. A fatia do tick k do ativo, de 1 a 6, vai de −60° + 20°·(k − 1) a −60° + 20°·k: a coroa de círculo entre 0,6 m e 2,0 m do eixo de quem bate, na altura da mão, 1,3 m acima dos pés dele.
- **O toque:** a fatia toca o alvo quando a menor distância entre ela e o eixo da cápsula do alvo, o segmento de 0,35 m a 1,45 m acima dos pés dele, é de até 0,43 m, os 0,35 do corpo mais os 0,08 da lâmina. A conta é exata, sem amostrar ângulos: um alvo entre a lâmina do fim de um tick e a do fim do seguinte é acertado.
- **O contato:** no tick do toque, o estado de quem bateu carimba o tick, o nome do alvo e o golpe (DEC-0026 §3). Um golpe faz um contato só: depois dele, a lâmina não testa mais até o golpe acabar (Q-26). Os alvos são testados em ordem de nome.
- **Quem levou** aplica o contato no tick seguinte ao toque, o primeiro em que a foto do tick o mostra (DEC-0051): perde o dano do golpe, e a vida nunca desce de 0. O dano e, na TASK-12.2, o tranco contam do tick do contato. Dois leves que tocam no mesmo tick tiram 12 dos dois no tick seguinte, em qualquer ordem dos lutadores.
- **A vida no treino:** sem partida, até a TASK-12.7, a vida volta a 100 dois segundos, 120 ticks, depois do último golpe levado (`partida.md`, "Os modos da Main").
- **Na TASK-12.1, o golpe levado não interrompe o seu:** o tranco entra na TASK-12.2.

### O carregado, o parry e a finta no tick (TASK-12.3; DEC-0056)

Como o carregado, a armadura, o parry e a finta viram ticks, pelo mesmo caminho do leve e da guarda (DEC-0051; DEC-0055). O que não estava no papel é leitura v0 do Claude (DEC-0017), aprovada no plano (F-192). As teclas são escolha do Arthur (F-191 §2; "As teclas").

- **Os nomes no código:**
  - o carregado é o golpe `charged_attack` (`FighterCommand.CHARGED_ATTACK`), com o toque `TickInput.charged_attack`;
  - o parry é o comando `parry` (`FighterCommand.PARRY`), com o toque `TickInput.parry`;
  - o aperto da guarda é o toque `TickInput.guard_press`, verdadeiro só no tick em que o botão da guarda desce, ao lado do `guard`, segurado;
  - a ação ganha `PARRY` (a postura do parry), `FEINT` (a recuperação da finta) e `PARRIED` (o tranco de quem foi aparado), no fim do enum;
  - o estado ganha os carimbos `parry_tick` e `parried_tick`.
- **Quando o carregado sai:** como o leve ("O leve no tick"), em pé no chão, sem golpe, sem tranco, sem postura do parry e sem finta. Sai da guarda também, que cai. Precisa de 25 ou mais de stamina na barra, mas não paga no começo: os 25 saem no primeiro tick ativo. Fora disso, o aperto espera na vaga pelos 150 ms.
- **As fases do carregado:** a preparação de 42 ticks, o ativo de 7 e a recuperação de 27, pelo mesmo relógio do leve. Disparado em F, ele está em preparação desde F, ativo desde F + 42, em recuperação desde F + 49, e livre desde F + 76; a 30 ticks, são 21, 4 e 14. Nenhum input corta a sequência, só a finta.
- **A direção e o corpo:** a direção segue a câmera pela convergência em cada tick da preparação e fica fixa do primeiro tick ativo ao fim, como no leve ("A espada na mira"). Em pé, nas três fases, o corpo anda a até 3 m/s, o andar devagar da guarda (DEC-0052).
- **O corte do carregado:** de cima para baixo, no plano vertical que contém a direção do golpe.
  - A fatia do tick k do ativo, de 1 a 7, é o setor do anel entre 0,6 m e 2,0 m do eixo de quem bate, com centro no eixo a 1,3 m acima dos pés dele, a altura da mão.
  - O setor vai da elevação φ(k − 1) à φ(k), em passos iguais de φ₀ = asen((2,2 − 1,3) / 2,0) ≈ +26,74° a φ₇ = asen((0,6 − 1,3) / 2,0) ≈ −20,49°. Elevação positiva aponta para cima, e a ponta desce de 2,2 m a 0,6 m de altura.
  - O dado guarda as duas alturas da ponta, e o código tira os ângulos na carga.
- **O toque do carregado:** como no leve, a fatia toca o alvo quando a menor distância entre ela e o eixo da cápsula do alvo é de até 0,43 m. O eixo é o segmento de 0,35 m a 1,45 m acima dos pés do alvo.
  - A conta é exata, sem amostrar ângulos. O eixo é vertical e paralelo ao plano do corte, então a distância junta duas partes: a de lado, perpendicular ao plano, e a de dentro do plano, entre o setor e o segmento.
  - Com os dois no mesmo chão, um alvo de frente a 1,5 m é tocado no primeiro tick ativo, um a 2,3 m no terceiro, e um a 2,5 m nunca.
- **O acerto e o bloqueio do carregado:** pelo caminho do leve ("O tranco no tick"; DEC-0055).
  - Acertou: 30 de dano, 42 ticks de hitstun e 7 de paradinha.
  - Bloqueado: 15 de stamina, 25 ticks de blockstun e 4 de paradinha, e quem bateu fica 9 ticks atrás.
  - Dois carregados que tocam no mesmo tick trocam: os dois levam 30.
- **A armadura** ("A armadura do carregado"): quem resolve o contato de um leve na preparação do carregado perde os 12 e carimba o `hurt_tick`, no passo 1 do tick seguinte ao toque.
  - Não entra em tranco nem congela: a preparação segue, e o carregado desce no tick de sempre.
  - Quem deu o leve lê o `hurt_tick` na foto e congela os 4 ticks de um acerto.
  - Um leve que toca no último tick da preparação ainda bate na armadura. Um que toca no primeiro tick ativo, ou na recuperação, pega como sempre: o tranco, e o golpe acaba.
  - Contra o carregado, a armadura não vale.
- **Quando o parry sai:** o aperto do parry vai para a vaga, como o leve. Sai em pé no chão, sem golpe, sem tranco, sem postura e sem finta, e da guarda também, que cai. Custa 15 de stamina, pagos no tick em que sai. No ar não há parry.
- **A postura do parry:** a ação `PARRY`, desde o tick P em que sai. A janela são os 12 primeiros ticks, de P a P + 11.
- **O parry certo:** quem defende resolve o contato de um carregado no passo 1 do tick seguinte ao toque, pelo próprio estado do começo do tick, o do fim do tick do contato (DEC-0055 §3).
  - Ele apara quando estava na postura, com o tick do contato na janela, e quem bate está na metade da frente, a até 90° de onde o corpo olha, medido como na guarda (DEC-0054 §2).
  - Aparou: carimba o `parry_tick` com o tick do contato. Não perde vida, não entra em tranco, não congela, e a postura acaba 12 ticks depois do contato.
  - O leve não se apara. Na postura, ele pega como sem defesa, e o tranco acaba a postura. O carregado que toca fora da janela, ou pelas costas, também pega.
- **Quem foi aparado:** dois ticks depois do contato, a foto mostra o `parry_tick` do alvo igual ao tick do contato dele, como mostraria o `block_tick` (DEC-0055 §4).
  - Nesse tick, o golpe dele acaba, a ação vira `PARRIED`, e o `parried_tick` recebe o tick do contato.
  - Ele congela 9 ticks, desse tick até o + 8. O tranco vai até o contato + 54 + 9, quando ele volta a agir.
  - Quem aparou volta a agir no contato + 12. Um carregado que ele começa ali pega no contato + 54, e a guarda de quem foi aparado só estaria alta no contato + 69.
- **O parry no vazio:** sem um carregado aparado na janela, a postura dura mais 27 ticks depois dela e acaba em P + 39.
- **Depois da postura,** com o botão da guarda segurado, a guarda sobe em 6 ticks, como depois de um golpe ("A guarda andando").
- **A finta:** na preparação do carregado, do tick seguinte ao disparo até o tick 27 (disparado em F, de F + 1 a F + 27), um `guard_press` com 15 de stamina na barra corta a preparação. No próprio tick F, a finta é lida antes de o carregado sair da vaga: o aperto da guarda junto com o E não finta.
  - A ação vira `FEINT` desde esse tick, por 12 ticks, e os 15 saem nele. Os 25 do carregado nunca saem.
  - Depois do tick 27, sem os 15, ou fora da preparação do carregado, o aperto da guarda não faz nada além do que a guarda já faz.
  - Só o aperto conta: a guarda segurada desde antes do carregado não finta.
  - Na `FEINT`, os apertos esperam na vaga. Com o botão ainda segurado, a guarda sobe depois dos 12 ticks.
- **A vaga:** no mesmo tick, o parry vence o carregado, que vence o leve, e qualquer tecla de movimento vence os três (DEC-0039; DEC-0051 §4).
- **O corpo na postura, na finta e em quem foi aparado:** na postura e na finta, os comandos esperam na vaga, o corpo anda devagar, como na guarda, e a direção segue a câmera. Em quem foi aparado, vale o tranco ("O tranco e o corpo").

### A quebra, o tech e a esquiva no tick (TASK-12.4; DEC-0058)

Como a quebra, o tech e a esquiva viram ticks, pelo caminho do golpe, da guarda e do parry (DEC-0051; DEC-0055; DEC-0056). O que não estava no papel é leitura v0 do Claude (DEC-0017), aprovada no plano (F-210). A tecla e a direção da mão são escolhas do Arthur (F-207; F-209). Abaixo, F é o tick do disparo e C, o tick do contato.

- **Os nomes no código:**
  - a quebra é o golpe `guard_break` (`FighterCommand.GUARD_BREAK`), com o toque `TickInput.guard_break`;
  - a ação ganha `GRABBING` (quem agarrou, preso) e `GRABBED` (quem foi agarrado, preso e depois sem agir), no fim do enum;
  - o estado ganha dois carimbos em quem foi agarrado: `grabbed_tick`, o contato do último agarrão, e `tech_tick`, o tick do último tech. Na revisão, entrou um terceiro, `tech_press_tick`, o primeiro aperto da quebra dentro do agarrão: é ele que deixa o tech fora da vaga ("O tech", abaixo).
- **Quando a quebra sai:** como o leve ("O leve no tick"): em pé no chão, sem golpe, sem tranco, sem postura e sem finta. Sai da guarda também, que cai. Custa 15 de stamina, pagos no disparo; sem eles, o aperto espera na vaga pelos 150 ms.
- **As fases:** a preparação de 21 ticks, o ativo de 6 e a recuperação de 24, pelo relógio do leve: preparação desde F, ativo desde F + 21, recuperação desde F + 27 e livre desde F + 51. O corpo anda como no leve (DEC-0052).
- **A direção e o corpo:** a direção segue a câmera em cada tick da preparação, rumo ao ponto da linha da mira a 1,2 m, onde a mão chega (F-209), e fica fixa do primeiro tick ativo ao fim, como no leve ("A espada na mira"). Com o ombro de 0,8 m da câmera do ombro, ela gira ≈ 41,81° para a direita do yaw da câmera; com o ombro 0 do padrão, não gira (DEC-0059, "Consequências"). O corpo olha para ela desde a preparação.
- **A mão:** um segmento reto, a 1,3 m acima dos pés de quem agarra, na direção do golpe.
  - A fatia do tick k do ativo, de 1 a 6, vai de 0,2 × (k − 1) a 0,2 × k m do eixo do corpo: a mão sai do eixo e chega a 1,2 m no último tick.
  - Ela toca o alvo quando a menor distância entre a fatia e o eixo da cápsula dele (o segmento de 0,35 m a 1,45 m acima dos pés) é de até 0,35 m, o raio da cápsula. A conta é exata, como a da lâmina.
  - Com os dois no mesmo chão e a mira no eixo do alvo, a mão pega dos corpos encostados (0,70 m) até 1,55 m de centro a centro na câmera centrada, a padrão; o teste da câmera centrada confere o toque de 0,9 a 1,5 m e o erro a 1,6 m (DEC-0059). Na câmera do ombro, de 0,88 a 1,48 m; apontada reto para o alvo, até 1,55 m.
  - O dado guarda o comprimento da mão, a altura e a convergência, e o código tira os ângulos na carga.
- **Quem a quebra agarra:** quem está no chão (no modo do chão ou no dash) sem bater, pelo próprio estado do fim do tick do contato (DEC-0055 §3).
  - Agarra quem está parado ou andando, bloqueando, na postura do parry, na preparação ou na recuperação de um golpe (o leve, o carregado ou a quebra), no blockstun, na finta e nos ticks do dash que não são invulneráveis.
  - Não agarra quem está no ativo de um golpe, no tranco de um golpe levado, aparado, no ar, na parede, no gancho ou já preso (`GRABBING` ou `GRABBED`). Sem o tranco de golpe levado na lista, não existe laço de quebra, carregado e quebra de novo.
  - Duas quebras que tocam no mesmo tick erram as duas: cada uma acha a outra no ativo.
- **O agarrão:** um ramo do passo 1 do `Combat.step`, antes do parry.
  - Quem foi agarrado o resolve em C + 1: a ação vira `GRABBED` desde C, o `grabbed_tick` recebe C, e ele congela os 4 ticks da paradinha ("O hitstop e o tremor", "Quebra pega"), de C + 1 a C + 4.
  - Quem agarrou lê o `grabbed_tick` do alvo na foto em C + 2, achando o alvo pelo `contact_target`, como lê o `block_tick` (DEC-0055 §4). A ação vira `GRABBING`, e ele congela 4 ticks, de C + 2 a C + 5.
  - Os dois ficam presos, sem input, até C + 23, e se soltam em C + 24: os 20 ticks do agarrão mais os 4 da paradinha.
  - Sem o `grabbed_tick` na foto em C + 2, a quebra errou: ela segue o ativo e a recuperação e fica livre em F + 51 ("No vazio", em "A quebra de guarda e o tech").
- **O tech:** um aperto da quebra de quem foi agarrado, feito de C + 1 a C + 23, conta no primeiro tick em que ele não está congelado: um aperto durante a paradinha conta em C + 5. Um aperto de antes do contato não conta, e o tech não custa stamina.
  - O tech não passa pela vaga: o aperto da quebra conta mesmo com outras teclas apertadas no mesmo tick ou depois dele, dentro do agarrão. A regra da vaga ("A vaga", abaixo) decide qual comando sai, e o tech não é um comando que sai.
  - Com o tech, o `tech_tick` recebe o tick em que ele contou. Quem foi agarrado se solta em C + 24; quem agarrou lê o `tech_tick` na foto e se solta em C + 26, e quem respondeu fica 2 ticks à frente.
  - Sem o tech, quem agarrou se solta em C + 24, e quem foi agarrado segue no `GRABBED`, sem agir, até C + 75, e volta a agir em C + 76 (72 + 4). O carregado que quem agarrou começa em C + 24 pega em C + 66; começado até C + 33, ainda pega antes de C + 76.
  - Um golpe em quem está preso, ou no `GRABBED` depois de solto, pega como em quem está parado: o tranco do golpe toma o lugar do agarrão. É assim que o carregado garantido pega.
- **A esquiva:** no passo do toque, quem bate lê o alvo na foto. Com ele no dash, sem tranco, entre o 3º e o 10º tick do dash (o tick em que o dash sai é o 1º), a lâmina ou a mão passa sem carimbar o contato, e o golpe segue vivo nos ticks seguintes do ativo.
- **O golpe corta o dash:** quem leva um golpe no 1º, 2º, 11º ou 12º tick do dash, ou é agarrado neles, tem o dash cortado no primeiro tick em que o movimento roda depois do contato. O dash acaba como acabaria sozinho, com o modo do chão e a velocidade de saída, e o tranco segura o resto.
- **A vaga:** no mesmo tick, o parry vence a quebra, que vence o carregado, que vence o leve, e qualquer tecla de movimento vence todos (DEC-0039; DEC-0051 §4).
- **O corpo preso:** no `GRABBING` e no `GRABBED`, os comandos esperam na vaga, menos o tech de quem foi agarrado. O corpo não anda, e a gravidade segue, como no tranco.

## O hitstop e o tremor

O **hitstop** é a pausa curta dos dois lutadores no instante do acerto, que faz o golpe parecer ter encostado em algo. No v0 ele é **simulado**, curto e simétrico: os dois congelam o mesmo tempo, o relógio do golpe dos dois para junto, e por isso a vantagem não muda (F-173 §2, princípio 7); o relógio do round e os outros lutadores não param. Ser estado do núcleo faz a animação nunca descolar da simulação e o rollback refazê-lo igual; o custo é uma correção do tamanho do hitstop quando um acerto chega atrasado pela rede, e por isso ele é curto. A definição anterior do glossário, "só apresentação", muda com este desenho (`mudancas.md`). O jogo de luta 2D usa 9 a 13 frames; o Celeste, 3 (F-173 §2); aqui o leve inteiro dura 33 ticks (DEC-0052), então 4 a 7.

| Evento | Quem congela | ms | Ticks | Tremor da câmera (apresentação) |
|---|---|---|---|---|
| Leve acerta | os dois | 67 | 4 | 100 ms, 0,5°, em quem levou |
| Carregado acerta | os dois | 117 | 7 | 200 ms, 1,5°; metade em quem bateu |
| Quebra pega | os dois | 67 | 4 | 100 ms, 0,5° |
| Leve bloqueado | os dois | 33 | 2 | 100 ms, 0,3°, em quem bloqueou |
| Carregado bloqueado | os dois | 67 | 4 | 100 ms, 0,3° |
| Parry | só quem foi aparado | 150 | 9 | 150 ms, 1,0°, nos dois |
| Golpe que mata | os dois | 200 | 12 | 300 ms, 2,0° |

**A paradinha no tick** (TASK-12.2; DEC-0055): cada um congela quando sabe o resultado, pela duração da tabela. Quem levou ou bloqueou sabe no tick seguinte ao contato, quando o resolve (DEC-0051 §3); quem bateu, um tick depois, quando a foto mostra o alvo com o golpe levado ou o golpe bloqueado naquele contato. Um golpe sem resultado, como o esquivado, não congela ninguém. Congelado, o corpo não anda nem cai, e a velocidade que ele tinha volta depois; o relógio do golpe e o do tranco andam a duração para a frente, então a recuperação e o tranco terminam esse tanto mais tarde, e a vantagem não muda. Na tela, os dois param com um tick, 16,7 ms, de diferença. No refino, a leitura era os dois juntos a partir do tick seguinte ao contato (F-182); ela não fechava com a defesa decidida por quem defende (DEC-0026 §3).

O precedente do parry é o perfect shield do Smash: só o atacante congela (F-173 §2). O tremor é só apresentação, toca uma vez por evento pela chave (DEC-0031 §6), tem opção para desligar na tela de opções, e as amplitudes são pequenas porque a câmera também é a mira (DEC-0014). Com mais lutadores na arena (4v4), o hitstop encolhe, como o Smash faz com 8 jogadores (F-173 §2); número da fase 4.

## A matriz de posição (Q-14; DEC-0050; DEC-0053)

Cada lugar tem uma força e uma fraqueza (pilar 2), e a troca tem de ser legível de fora (pilar 1). Escolha do Arthur na rodada 2 (F-174 §2; DEC-0050):

| Onde | Ataca | Defende | Se leva um golpe | O preço |
|---|---|---|---|---|
| Chão (parado, correndo, guarda andando) | leve, carregado, quebra, finta | bloqueio, parry, esquiva | tranco normal | nenhum: é a base |
| Dash | nada: comprometido | invulnerável nos ticks 3 a 10 | nos ticks 1, 2, 11 e 12: tranco normal, e o dash acaba | sai 4 m do alcance; recarga de 400 ms |
| Ar (pulo, pulo duplo, queda) | só o leve, que desce em 45°: o golpe de quem está no alto (F-012 §1); um por pulo (DEC-0053) | nada: "no ar ninguém se defende" (F-001) | tranco, e continua caindo | sem defesa; o pulo duplo é a única carta |
| Parede (corrida) | nada: as mãos estão na parede; o golpe da parede é o pulo da parede seguido do leve no ar (DEC-0053) | nada | cai da parede, com tranco | a altura e o ângulo em troca de até 2,5 s exposto |
| Gancho (puxada) | nada: uma mão no cabo (a regra das mãos); depois da soltura, o leve no ar vale (DEC-0053) | nada | solta o gancho, com tranco | atravessa 25 m em 1,4 s sem poder responder |
| Tranco e preso no agarrão | nada | nada (só o tech) | um acerto por janela ativa; a quebra não agarra quem está no ar | — |

- **A regra das mãos** (proposta na Q-14): uma manobra que ocupa uma mão só deixa usar arma de uma mão. Na fase 2, com a espada longa, a puxada do gancho não ataca; mais tarde, a pistola cabe na puxada e a espada não.
- **A quebra** só agarra quem está no chão: agarrar no ar não se lê. Um agarrão com o cabo do gancho ainda voando solta o cabo no primeiro tick em que o movimento roda a partir do tick em que ele prenderia, max(C + 1 + h, disparo + 6) ("A matriz no tick").
- **O leve no ar** é comprometido como qualquer golpe: pousar durante o ativo ou a recuperação não o corta.
- **Um golpe no ar por pulo** (DEC-0053; F-181): o leve no ar sai uma vez por pulo. Cada um destes dá um: o pulo do chão ou a queda de uma beirada, o pulo duplo, o pulo da parede e a soltura do gancho. Depois do golpe, o aperto espera na vaga até o próximo deles. Na física de hoje, um pulo dura 630 ms e o leve inteiro 550, então a regra é mais clareza do que freio: os "20 golpes no ar" que o Arthur temia não cabem num voo (F-180 §2).
- **O golpe próprio do gancho**, à moda do Naraka, fica para os estilos de luta (Q-52; DEC-0053).
- **O gancho não prende em gente** no v0 (a crítica ao Naraka, F-001; `movimento.md`, "Gancho").
- As alternativas recusadas na rodada 2: o leve sai da parede também (uma lâmina correndo de lado numa parede é difícil de ler); ou tudo vale em todo lugar, sem matriz.
- Os ticks da matriz estão em "A matriz no tick", logo abaixo (TASK-12.5; DEC-0061).

### A matriz no tick (TASK-12.5)

Como a matriz vira ticks, pelo caminho do leve, da guarda, do carregado e da quebra (DEC-0051; DEC-0055; DEC-0056; DEC-0058). O que não estava no papel é leitura v0 do Claude (DEC-0017), que o Arthur julga jogando. As três perguntas do plano são escolhas do Arthur, que seguiu as três recomendações: a parede espera o golpe, o `--dummy=lights` e a reescrita dos testes antigos a partir do papel (F-223 §2; DEC-0061). Abaixo, F é o tick do disparo, C o do contato e h a paradinha.

- **Os nomes no código:**
  - o golpe que desce é `air_light` (`FighterCommand.AIR_LIGHT`), que nenhuma tecla aperta: é o leve apertado no ar (glossário, "Golpe que desce");
  - "no ar" é `Movement.is_airborne(mode)`: os modos `AIR`, `WALL_RUN` e `GRAPPLE` (glossário, "No ar");
  - o estado ganha os carimbos `impulse_tick` e `air_light_tick` (DEC-0053, "Consequências"; glossário, "Impulso");
  - o dado ganha `CombatData.air_light_tilt_deg`, 45 no `combat_v0.tres` (a linha "O leve no ar" da tabela da lâmina), e o `AttackConfig`, a inclinação `tilt`, 0 nos outros golpes.

**O golpe que desce (critério 1).**
- **Quando sai:** o leve apertado no modo `AIR` sai como `air_light`, sem golpe, tranco nem postura, com 8 de stamina e com o golpe do voo livre ("Um golpe por pulo", abaixo).
  - Tempos, custo, dano, tranco e paradinha são os do leve: 15, 6 e 12 ticks, 8 de stamina, 12 de dano, 24 de tranco e 4 de paradinha ("O leve no ar": "o mesmo arco").
  - Leituras v0 do Claude (DEC-0017): sai em cima da cabeça de outro lutador, que é ar (`movimento.md`, "O corpo"); não sai com o cabo do gancho no ar ("Na parede e na puxada, nada"); basta o modo `AIR` no tick, o que o movimento do tick anterior deixou (DEC-0051 §2).
- **A geometria** (leitura v0 do Claude, DEC-0017):
  - o pivô é o centro do anel, no eixo de quem bate, na altura da mão, 1,3 m acima dos pés, como em "O corte do carregado" (`Blade.cut_segment`);
  - cada lâmina do arco desce 45° em volta do eixo horizontal que passa pelo pivô e corta a lâmina em ângulo reto. A mão (0,6 m) fica a ≈ 0,42 m do eixo e 0,42 m abaixo do pivô; a ponta (2,0 m), a ≈ 1,41 m do eixo e 1,41 m abaixo;
  - no chão, o arco é o do leve, de −60° a +60°: a lâmina varre um cone.
- **A fatia do tick k,** de 1 a 6: os ângulos do leve, de −60° + 20°·(k − 1) a −60° + 20°·k, com toda lâmina 45° abaixo do pivô.
- **O toque:** a fatia toca o alvo quando a menor distância entre ela e o eixo da cápsula dele é de até 0,43 m. A conta é exata, pela do carregado ("O toque do carregado"): dentro dos ângulos da fatia, conta a lâmina que aponta para o alvo, no plano vertical dela; fora, a menor das duas das bordas. Com inclinação 0, é a conta do leve.
- **O exemplo:** os pés de quem bate a 1,5 m do chão, e o alvo em pé no chão.
  - Pega com o eixo do alvo de 0,75 a 1,84 m do eixo de quem bate (exatos 0,742 e 1,844), em qualquer ângulo do arco.
  - Um alvo à frente a 1,4 m é tocado no 3º tick ativo, F + 17: a lâmina de 0° cruza o eixo dele a 1,40 m. Ele aplica o contato em F + 18, congela até F + 21 e volta a agir em F + 45. Quem bateu congela no ar de F + 19 a F + 22, sem cair, e fica livre em F + 37. O arco plano passaria 1,0 m acima da cabeça dele, a 1,35 m do topo do eixo da cápsula, fora dos 0,43 m do toque.
  - Com os pés a 1,2 m, pega de 0,45 a 1,84 m (exato 0,442). Com os pés no chão, dos corpos encostados (0,70 m) a 1,55 m (exato 1,558; a conta toca desde 0, com 5,7 mm de sobra). Com os pés a 1,99 m ou mais acima dos do alvo (exato 1,994), não pega ninguém em pé.
  - O leve do chão, plano, pega dos corpos encostados (0,70 m) a 2,43 m, com a mira no eixo do alvo e a câmera centrada, a padrão (a linha "Convergência"; DEC-0059).
- **Pousar não corta** ("O leve no ar é comprometido"): o golpe que desce segue as fases e a inclinação até o fim, pousando em qualquer fase. A forma é a do disparo, como o leve do chão segue plano saindo de uma beirada ("O corpo durante o golpe"). O custo, leitura v0 do Claude (DEC-0017): pousado, o golpe inclinado pega dos corpos encostados (0,70 m) a 1,55 m, contra os 0,70 a 2,43 m do leve plano.
- **O corpo:** controle no ar e gravidade, e nenhum comando sai da vaga (DEC-0052). A direção segue a câmera na preparação e fica fixa no último tick dela, só pelo yaw (DEC-0057 §2).

**No ar, só o leve (critério 2).** O carregado, a quebra e o parry só saem em pé no chão; no ar, esperam na vaga pelos 150 ms e saem no primeiro tick em pé, se couberem neles ("Quando o carregado sai"; "Quando o parry sai"; "Quando a quebra sai"). A guarda não sobe no ar ("A guarda andando"). No mesmo tick, a vaga segue a ordem de sempre: o carregado apertado junto com o leve fica com a vaga, e o leve se perde (DEC-0058 §7).

**No ar ninguém se defende (critério 3).**
- Quem defende resolve o contato pelo próprio estado do fim de C (DEC-0055 §3). Com o modo no ar, o parry e o bloqueio não valem: o golpe pega, com o tranco e a paradinha desde C. Vale para a guarda do tick em que o corpo deixou o chão e, leitura v0 do Claude (DEC-0017), para o blockstun e a postura do parry levados para fora de uma beirada.
- A armadura fica: a preparação do carregado levada para fora de uma beirada segue com armadura contra o leve ("A armadura do carregado"; DEC-0056 §3), porque ela é do golpe, não uma defesa. "O tranco começa" vale para todo golpe que daria tranco no chão sem defesa.
- O corpo segue a trajetória, sem input e com a gravidade, e congela a paradinha onde está ("O tranco e o corpo"; "A paradinha no tick"). A quebra não agarra quem está no ar (DEC-0058 §3).
- O dash que sai de uma beirada segue o dash, invulnerável do 3º ao 10º tick (a linha "Dash" da matriz; DEC-0041 §3; `movimento.md`, "Saindo da beirada"). Leitura v0 do Claude (DEC-0017).

**Na parede e na puxada, nada (critério 4).**
- Na corrida e na puxada, nenhum golpe, parry ou guarda sai: o leve só sai como golpe que desce, no modo `AIR`, e os outros, em pé no chão. O aperto feito em P ainda sai em P + 9 e some em P + 10 (DEC-0039).
- Com o cabo do gancho no ar, voando ou puxando, nenhum golpe nem parry sai, também no chão: o aperto espera, como o dash e a guarda. Sem isso, o leve apertado nos 100 ms do voo do cabo ainda estaria no golpe quando a puxada começa. Leitura v0 do Claude (DEC-0017; `movimento.md`, "Tempo até prender").

**A parede espera as mãos (critério 11; F-223; DEC-0061).**
- Com um golpe em curso (a preparação, o ativo ou a recuperação), o corpo que encosta numa parede não começa a corrida: escolha do Arthur, pela recomendação do Claude (F-223 §2).
- Numa postura (a do parry ou a finta), no tranco (o hitstun, o blockstun ou aparado) ou preso no agarrão, também não: leitura v0 do Claude (DEC-0017), pelo porquê logo abaixo.
- A corrida começa no primeiro tick em que as mãos se soltam, se o corpo ainda encostar na parede com a velocidade de entrada (`movimento.md`, "Como entra").
- Por quê: é a regra das mãos (DEC-0050). Sem ela, quem cai da parede no tranco começa outra corrida na quina ou no colisor seguinte, ainda no tranco e com o pulo duplo renovado. O "não" reabria decisões aceitas: o toque na parede cortar o golpe contraria a DEC-0016 e o leve comprometido, e o golpe seguir na parede é a lâmina correndo de lado, recusada na rodada 2 (F-174 §2).
- O preço, no corredor de 2,8 m de centro a centro, ≈ 34 ticks de voo depois do pulo da parede em T ("Métricas de nível" do `movimento.md`): o leve apertado em T + 1 acaba em T + 34, quando o corpo chega, e a corrida entra ≈ 1 tick depois, na mesma altura; com acerto, tudo anda 4 ticks, sem queda a mais, porque o corpo congela. Apertado em T + 10, o corpo espera ≈ 9 ticks encostado e entra ≈ 1,3 m mais baixo.

**O golpe derruba da parede e solta o gancho (critério 5).**
- Quem está na corrida ou na puxada no fim de C leva o golpe sem defesa: o tranco desde C, congelado de C + 1 a C + h, ainda na parede ou no cabo.
- No primeiro tick em que o movimento roda depois do contato, C + 1 + h, como o dash cortado (DEC-0058 §6):
  - a corrida acaba como pelo contato perdido: o modo do ar, a velocidade que tinha, a gravidade e o pulo duplo como a entrada o deixou. A mesma parede recusa até o chão ou outra parede (`movimento.md`, "Fins da corrida" e "Mesma parede"; DEC-0048);
  - o gancho solta como pela distância: sem cabo, o modo do chão ou do ar, a velocidade conservada, sem coyote, e a recarga de 6 s (360 ticks) desse tick (`movimento.md`, "Como solta" e "Recarga").
- Com o leve, C + 5; com o carregado, C + 8. Um golpe não empurra no v0 ("O tranco e o corpo"). Leitura v0 do Claude (DEC-0017).
- Um golpe ou um agarrão com o cabo ainda voando solta o cabo no primeiro tick em que o movimento roda a partir do tick em que ele prenderia: max(C + 1 + h, disparo + 6), com a recarga desse tick. Um golpe sempre custa o gancho. Leitura v0 do Claude (DEC-0017; DEC-0050 §4).

**A SyncTest da matriz (critério 6).** Os dois carimbos entram no que o netfox grava (DEC-0025; DEC-0027 §3). A cena junta um golpe que desce, um golpe em quem corre na parede e um em quem é puxado, com o rollback de 7 ticks.

**O Arthur joga (critério 7).** Com o `--dummy=lights`, escolha do Arthur (F-223 §2), o boneco aperta um leve a cada 33 ticks, o comprimento do próprio leve (`partida.md`, "O boneco que encadeia leves"). Com o boneco de antes, um golpe a cada 180 ticks e 2 leves em 6, quem corre a 8 m/s fica no alcance até 36 ticks e quem é puxado até 16, contra 6 ticks ativos a cada 180: quase toda passada saía de graça. Leituras v0 do Claude (DEC-0017):
- Só neste modo, ele não gasta stamina, escolha do Arthur (F-227 §1). Pagando como todo lutador (`movimento.md`, "Stamina"), 8 a cada 33 ticks nunca dariam os 48 ticks sem gastar que a recuperação pede: a barra acabaria em 12 leves, do tick 0 ao 363 (6,6 s), e daí sairia um leve a cada 66 ticks.
- O boneco fica no meio do par de 4 m entre a face leste do `Block3m` e a oeste da `ParedeLonga` (`movimento.md`, "Onde ficam na arena"), a 2,0 m de cada uma, dentro dos ≈ 2,78 m (2,43 + 0,35) em que o leve dele alcança quem corre na face.
- Ali, o eixo de quem corre na face passa a 1,65 m do eixo dele (2,0 − 0,35): a 8 m/s, a passada fica ≈ 27 ticks no alcance (2 × √(2,43² − 1,65²) ≈ 3,57 m), o mesmo que o vão de 27 ticks entre dois ativos (33 − 6). Quase toda passada cruza um ativo. A puxada fica no alcance até 16 ticks.
- Quem corre tem de estar com os pés abaixo de 1,38 m do chão do boneco (1,3 − 0,35 + 0,43): toda corrida entrada de um pulo do chão.
- O golpe da parede dado logo depois do pulo (+1,13 a 1,2 m no ativo) só pega o boneco se a corrida estava com os pés abaixo de ≈ 0,8 m; mais alto, aperta-se mais tarde.
- A puxada passa a até 2,43 m do eixo dele, com os pés abaixo de 1,38 m.

**Um golpe por pulo (critério 8; DEC-0053 §1).**
- Carimbam o `impulse_tick`: o corpo que deixa o chão em pé (o pulo, a beirada e o dash que sai dela), o pulo duplo, o pulo da parede e toda soltura do gancho, também a do golpe levado.
- O leve no ar sai quando o impulso é mais novo que o `air_light_tick`, e carimba este no disparo.
- O aperto antes disso espera na vaga pelos 150 ms; se o corpo pousa dentro deles, sai o leve do chão no primeiro tick em pé (DEC-0039).
- Leituras v0 do Claude (DEC-0017): vários impulsos sem golpe dão um golpe só, no espírito de "um pulo, um golpe" (F-180 §2); o coyote é o impulso da beirada; sair do chão puxado, sair de uma cabeça ou cair nela e o fim da corrida não são impulsos; a corrida não dá nem gasta o golpe, como o pulo duplo na queda (`movimento.md`, "Fins da corrida"); o golpe conta gasto desde o disparo, mesmo cortado, porque pagou os 8.

**O golpe da parede e o da soltura (critério 9; DEC-0053 §2 e §3).**
- O pulo da parede no tick T é um impulso. O combate lê o modo do tick anterior (DEC-0051 §2): o golpe que desce sai a partir de T + 1.
- Uma vaga só (DEC-0051 §4): o leve apertado no mesmo tick do pulo perde a vaga. O leve apertado com um pulo já esperando na vaga toma a vaga, e o pulo da parede não sai. O golpe da parede pede o leve pelo menos um tick depois do pulo.
- A soltura do gancho no tick T também é um impulso: o leve apertado de T − 8 a T sai em T + 1; o de T − 9 some em T + 1. A soltura pelo pulo gasta o pulo.
- Nenhum dos dois sai durante a corrida nem a puxada ("Na parede e na puxada, nada").

**O sinal (critério 10; F-139).** A espada e o rastro do golpe que desce, e o que se vê na queda da parede e na soltura pelo golpe, estão no `visual-e-audio.md`, "O golpe que desce na tela", com os números v0 do Claude (DEC-0017).

## Fora do v0

- **Anti-fuga:** a regra do tempo esgotado pela vida já pune a fuga (`partida.md`); o For Honor só precisou de um anti-fuga depois do jogo real (F-173 §2). Entra se o duelo pedir (Q-50).
- **Dano que atravessa a guarda** (chip damage): o bloqueio custa stamina, não vida.
- **Empurrão no acerto e no agarrão:** no v0, nenhum golpe move o outro; o recuo é pose.
- **Travar a mira no oponente** (lock-on): não; o golpe sai para onde a mira aponta, pelo ponto fixo da convergência, que não depende de onde o outro está ("A espada na mira"; DEC-0057).
- **Cancelamentos além da lista** da DEC-0016: a finta, e a passagem da recuperação do leve para a esquiva, que fica como hipótese até o duelo jogável.
- **O estado "sem stamina"** do For Honor e o desarme do Chivalry.

## Times (F-001)

- **1v1:** preserva o "pensado".
- **4v4:** também preserva, com proteção contra 2 em 1: um anel visível.
- **8v8:** vira leitura de mapa, e a rede passa de 56 para 240 pares de jogadores por atualização.
- **Ordem:** 1v1, depois 4v4, e o 8v8 como evento.

## Decidido no Desenho 1

- **Tribo For Honor e Chivalry 2** (Q-06; DEC-0014): tempo fixo e aviso claro. A profundidade vem de ler e escolher, não de manipular a animação.
- **Cancelamento só desenhado** (DEC-0016): na lista, com preço, com aviso e com janela larga. O que não está na lista não cancela. A lista do v0, como hipótese até a fase 2:
  - a finta, que corta a preparação por 15 de stamina;
  - a recuperação do golpe leve, que pode passar para a esquiva, pagando os 20 de stamina da esquiva.
- **A barra de stamina** (máximo e recuperação) está em `movimento.md`, porque o pulo duplo e o dash também gastam dela (DEC-0017).

## A rede no combate (Desenho 3; DEC-0026)

Com ping, o golpe do outro chega atrasado na tela de quem defende. No relógio do servidor, ninguém defende por reação com ping de 100 ms ou mais (F-028 §3). O jogo julga cada um pela própria tela, até um teto. O detalhe está em `docs/arquitetura/rede.md` §6.

| Número ou regra | Valor | Unidade | Nota |
|---|---|---|---|
| Teto de compensação | 200 | ms | 12 ticks a 60. Número v0, fechado pelo Claude (DEC-0017). O estudo propõe de 150 a 200 para a espada (F-001). Acima dele, quem tem o atraso paga o excesso |
| Quem tem razão sobre a posição | a tela de quem ataca | — | A espada pega o que quem ataca via, e o contato nunca é desfeito. Escolha do Arthur (F-032 §2) |
| Quem tem razão sobre a defesa por tempo | a tela de quem defende | — | Parry, bloqueio, esquiva e o tech valem como quem defende viu. Direção da DEC-0011 |

**O que se sente:**

- Até o teto, quem defende tem a preparação inteira para reagir, como sem lag: o mesmo parry do ping 0.
- Quem ataca descobre o resultado depois do contato: uns 240 ms com ping 100.
- Quem só correu para sair do alcance leva o golpe se, na tela de quem ataca, ainda estava nele. A esquiva, o parry e o bloqueio salvam, porque valem no tempo de quem defende.

## Em aberto

- **Q-07:** qual a técnica própria do jogo, o equivalente ao K-style do GunZ? O duelo é o próximo lugar onde ela pode aparecer (F-166).
- **Q-34 e Q-44:** o dash no ar e a escalada voltam com o primeiro oponente, na filha do bot (F-166 §4 e §6).
- **O que o duelo jogável mede,** na ordem em que o Arthur vai sentir: se o leve de 250 ms se lê e se bloqueia segurando a guarda (DEC-0052); se o carregado de 700 se apara contando; se a quebra se responde com o tech; se o bloqueio a 5 e 15 de stamina sustenta; se o hitstop de 4 e 7 ticks pesa sem grudar; se a recuperação do leve para a esquiva (DEC-0016) faz falta. Cada um é um número no Resource, trocado sem tocar no código (DEC-0004, regra 3).
