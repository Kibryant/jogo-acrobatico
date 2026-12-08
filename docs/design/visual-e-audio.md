---
revisado_em: 2026-12-08
fontes: [F-001, F-050, F-051, F-052, F-053, F-054, F-056, F-058, F-059, F-061, F-062, F-063, F-100, F-121, F-122, F-137, F-139, F-140, F-141, F-146, F-147, F-148, F-152, F-153, F-156, F-157, F-158, F-161, F-162, F-170, F-172, F-173, F-174, F-175, F-182, F-224, F-225]
---

# Visual e áudio

Estado atual: a base decidida no Desenho 5 (TASK-7; DEC-0029, DEC-0030 e DEC-0031). Nenhuma arte final existe: a arena é de blocos e o lutador é a cápsula até o movimento ser divertido (DEC-0030 §7). O que está aqui é como a arte entra, de onde vem, como o golpe se lê e qual é a base da interface. Cada número traz a fonte; os números v0 são do Claude (DEC-0017) e o Arthur julga jogando.

## A política de assets (DEC-0029)

### As licenças aceitas e recusadas

| Entra | Com o quê | Fonte |
|---|---|---|
| CC0 1.0, primeiro | Nada; registra-se a origem mesmo assim | F-050 §1.1 a §1.4 |
| CC BY 3.0 e 4.0 | O crédito com autor, copyright, licença com link, isenção de garantia, link do material e "modificado" | F-050 §6 |
| OFL 1.1, para fontes | O copyright e a licença em cada cópia; sem vender a fonte sozinha; sem o Reserved Font Name em versão modificada ou subset | F-050 §3 |
| MIT, Apache 2.0 e ISC, para ícones e código | O aviso e a licença; o NOTICE na Apache | F-050 §2 |
| CC BY-SA | Só com o ok do Arthur | F-050 §6 |

Fica fora, pago ou grátis: NC, ND, Editorial, só-Unreal, uso pessoal, RemArc, EULA e "não redistribua" (Synty, Mixamo, Sonniss GDC, Fab Standard, ZapSplat), e qualquer coisa com "GunZ" ou "MAIET" (F-050 §6; F-001). Nada se compra (F-058).

### A linha do `CREDITS.md` por tipo

Toda linha: pack e caminho, autor, licença com versão e link, URL de origem, data do download, modificado (o quê), onde é usado, arquivo de licença (F-050 §6).

| Tipo | A mais |
|---|---|
| CC0 | Nada; a linha é prova de proveniência |
| CC BY | O texto exato do crédito que vai na tela de créditos do jogo, e a marcação "modificado" |
| OFL | O nome da fonte e o `OFL.txt` ao lado do `.ttf` |
| Apache | O `NOTICE`, se houver |

### O arquivo de licença ao lado do pack

`assets/third_party/<fonte>/<pack>/`, em snake_case, com a licença dentro, com o nome com que veio: `LICENSE.txt`, `License.txt`, `OFL.txt`, `COPYING` (DEC-0029 §3). O UAL2, por exemplo, traz `License.txt` (F-056 §2). O portão derruba o pack sem o arquivo ou sem a linha (DEC-0029 §4).

### A regra do repositório privado para EULA

Um asset com EULA ou "não redistribua" obrigaria o repositório a ficar privado para sempre, ou o histórico a ser reescrito antes de abrir, porque o git guarda cada commit e cada objeto do LFS: na sonda, um pack apagado dois commits antes voltou inteiro num clone (F-056 §1; F-050 §6). O repositório abre no Desenho 6 (F-058; Q-04). Por isso nenhum asset assim entra, nem em privado (DEC-0029 §1).

### A conta da cota do LFS

| Número | Valor | Fonte |
|---|---|---|
| Armazenamento | 10 GiB por conta | F-050 §5; veredicto C10 |
| Banda | 10 GiB por mês; o CI gasta ao baixar | F-050 §5 |
| Arquivo | Até 2 GB | F-050, veredicto C11 |
| Orçamento sem cartão | Zero: estourou, o LFS trava até o mês seguinte | F-050, veredicto C12 |
| Excedente, se houver cartão | US$ 0,07 por GiB-mês guardado e US$ 0,0875 por GiB baixado | F-050, veredicto C12 |
| Cada versão enviada | Conta o arquivo inteiro | F-050 §5 |

Um exemplo, com os valores de partida da calculadora da vitrine (F-054, contexto), não uma medida: 300 MB de assets com 3 versões por mês somam 0,9 GiB guardados por mês; 20 rodadas do CI que baixam os assets somam 6 GiB de banda. Baixar os assets em toda rodada não cabe por muito tempo; o CI faz checkout com LFS hoje (`.github/workflows/ci.yml`), e a conta volta quando o primeiro pack entrar.

### A lista de formatos do LFS, e o que fica fora

| Vai para o LFS | Por quê |
|---|---|
| Modelos: `.glb`, `.gltf`, `.bin`, `.fbx`, `.obj`, `.dae`, `.blend` | Binários, ou texto grande sem diff útil; o `.gltf` traz o `.bin` ao lado |
| Imagens: `.png`, `.jpg`, `.jpeg`, `.webp`, `.tga`, `.exr`, `.hdr`, `.dds`, `.ktx2`, `.psd`, `.kra` | Binários |
| Áudio: `.wav`, `.ogg`, `.mp3`, `.flac` | Binários |
| Fontes: `.ttf`, `.otf`, `.woff`, `.woff2` | Binários |
| Vídeo: `.mp4`, `.webm` | Binários |

| Fica fora | Por quê |
|---|---|
| `.svg` | Texto; o diff de um ícone importa, e é pequeno |
| `.tres`, `.tscn`, `.import`, `.gd` | Texto do Godot; o diff é a revisão (F-051 §1.7) |
| `.csv`, `.po` | Texto das traduções (F-051 §3.5) |
| `.res`, `.scn` | Binários do Godot: não se usam; só os de texto |
| `.blend`, `.psd`, `.kra` | Estão na lista do LFS, mas não entram no projeto; se um arquivo de origem entrar um dia, fica numa pasta com `.gdignore` (F-051 §1.9; DEC-0030 §1) |

O portão prova a lista pelo próprio git (`git check-attr`) a cada rodada (DEC-0029 §4).

## O pipeline de import (DEC-0030)

| O quê | Como | Fonte |
|---|---|---|
| Formato | glTF 2.0 binário (`.glb`); FBX só sem glTF, medindo a altura depois; `.blend` fora | F-051 §1.1 |
| Escala | 1 unidade = 1 m; o lutador com 1,8 m pela escala de import (`nodes/root_scale`, com `apply_root_scale`); o UAL2 ficou em 1,800 m com `0,98414` | F-051 §1.2; F-056 §3 |
| Nomes | `-col` e `-colonly` para a colisão dos mapas; `-noimp` para luzes e câmeras de apoio; `loop` no nome do clipe | F-051 §1.3 |
| Animação | O import tira o `_Loop` e marca o laço; cada clipe cai de 195 para 57 trilhas | F-056 §3 |
| Texturas | Detect 3D nos materiais 3D: mipmaps e compressão de vídeo, S3TC no Compatibility; ícones e HUD em Lossless | F-051 §1.8 |
| O que vai para o git | O `.import` ao lado de cada asset; a `.godot/` e os `.translation` não | F-051 §1.7 |
| Pastas e arquivos | snake_case, porque o pacote do jogo diferencia maiúsculas e o Windows não | F-051 §1.9 |
| O import de um pack | 5,8 s para os dois `.glb` do UAL2, sem tela | F-056 §3 |

## O caminho da animação (DEC-0030)

- **As fontes:** a base CC0 com um rig só, o UAL1 v2.0 do itch e o UAL2; o KayKit para arco, pistola e mosquete depois de um teste de retarget; os 15 a 18 clipes de identidade à mão, no Blender, grátis, pela escolha do Arthur na rodada 2 do desenho do duelo (F-052 §2.1, §2.2, §7.5 e §8; DEC-0050; F-174 §2).
- **Quando o manequim entra:** a cápsula fica até as regras do duelo estarem jogáveis e julgadas; depois entra o manequim do UAL2 com os clipes da base CC0 (TASK-12.9) e os clipes de identidade feitos no Blender (TASK-12.10), antes de os amigos jogarem (DEC-0050; F-174 §2). O motivo: a pose é o canal que a cápsula menos dá (F-063 §3), e o Arthur julga o leve e o parry pela leitura antes de a arte entrar.
- **O rig:** o do UAL2, 65 ossos com nomes no padrão do Unreal; o manequim feminino tem o mesmo esqueleto (F-056 §3). Retarget só para juntar fontes, com o `BoneMap` e o perfil humanoide (F-051 §1.5).
- **A pose como função do estado:** a cada quadro, qual clipe e em que ponto, a partir do modo, do tick de início e do tick atual; o mixer em modo manual; sem máquina de estados no AnimationTree; os clipes in place, nunca root motion para mover (DEC-0022 §3; F-051 §1.6; F-052 §6). Posar 16 lutadores custou 0,7 ms por quadro na sonda (F-056 §5).
- **As marcas e o tempo:** o ativo marcado à mão em cada clipe de golpe (no `Sword_Regular_A`, de 46% a 69%); todo clipe reajustado fase a fase pelo estado, porque nenhum tem os nossos tempos (F-056 §4; F-052 §6.2).
- **Os buracos:** cerca de 22 clipes de movimento, 25 de espada v0, 22 de arco e armas e 8 a 12 transições, de 77 a 150 no total; faltam em qualquer fonte grátis a corrida na parede, o pulo da parede, o gancho, o virar parado, o carregado em fases, o parry, a finta, o atordoado, a troca de arma e a recarga do mosquete (F-052 §7).

## O orçamento de vértices e o quadro (DEC-0030)

Medido na sonda da rodada 1, em 1080p, no PC do piso, com 16 lutadores animados, toon, contorno e sombra (F-056 §5 e §6):

| O quê | Custo com 16 lutadores | Valor v0 |
|---|---|---|
| 16 manequins de 8.546 vértices | 127 a 129 fps; 105 nos 1% piores | O orçamento é 10 mil vértices por lutador, com a arma: uns 9,4 ms pela reta entre os dois pontos medidos |
| 16 manequins de 25.636 vértices | 37 fps | Fora do orçamento |
| Sombra | Cerca de 2,6 ms | Ligada: mostra a altura de quem está no ar |
| MSAA 4x | Cerca de 1,5 ms | 2x, cerca de 0,8 ms, no `project.godot` |
| Contorno | Cerca de 1,1 ms | Ligado, 1,2 cm; sai de quem está longe se o quadro apertar, nunca de vez (F-059) |
| Posar os 16 | Cerca de 0,7 ms | A função pose = f(estado) |

A sonda não tem rede, física, efeitos, interface nem arena; o jogo de verdade pesa mais (F-056 §6). A confirmação vem no 4v4 e no 8v8 (DEC-0004, regra 6; Q-22).

## Os tokens do combate (DEC-0031)

### Os três canais por estado

| Estado | Cor | Pose | Som |
|---|---|---|---|
| Leve, preparação (250 ms; DEC-0052) | Nenhuma: é o padrão | A lâmina vai para trás | "Whoosh" curto |
| Carregado, preparação (700 ms) | Azul celeste `#56B4E9` na lâmina e na aura, desde o tick 0 | A espada acima da cabeça desde o tick 0 | Som longo, subindo |
| Ativo | Vermelhão `#D55E00` na lâmina e no rastro | O arco da lâmina | "Swish" |
| Parry, janela (200 ms) e acerto | Amarelo `#F0E442` na lâmina e na aura; flash e faíscas no acerto | A lâmina cruzada à frente | Um toque; o "clang" no acerto, o mais forte |
| Quebra de guarda, preparação (350 ms) | A mão em vermelhão desde o tick 0 (hipótese, F-063 §4) | A espada baixa, a mão à frente, o contorno pulsando | Um pisão |
| Finta, o corte (300 a 450 ms) | Nenhuma | A pose volta num estalo | Um estalo seco |
| Arma de longe carregada | Roxo-avermelhado `#CC79A7`, a conferir sob deuteranopia | A puxada | A puxada ouvida pelo alvo, com direção |
| Bloqueio (100 ms para subir) | Nenhuma | A lâmina vertical à frente | Um som baixo ao subir; "tunk" no impacto |
| Reação | Um flash branco | O corpo recua | "Thud" |
| Armadura (o carregado levando um leve) | O azul do carregado não some | O corpo não recua: só um tremor | O "thud" abafado |
| Agarrão (a quebra que pegou), 333 ms | Nenhuma | Os dois presos, a mão no peito do outro; o contorno de quem foi agarrado pulsa | Um baque; o estalo do tech quando a pessoa responde |
| Hitstop, de 2 a 12 ticks | — | Os dois parados na pose do impacto; a câmera treme (só apresentação, com opção para desligar) | — |
| Golpe que mata | Um flash | O corpo cai | O "thud" mais grave, e o hitstop de 12 ticks |

Os tempos são do `combate.md`, com os números do desenho do duelo desde a TASK-12.1 (os 300, os 500 a 900 e os 80 ms eram os do estudo); as cores, da Okabe-Ito (F-053 §3.6); as poses e os sons, os da sonda (F-061 §1). As quatro linhas de baixo entraram no desenho do duelo (TASK-12; `combate.md`, "O tranco e a vantagem", "A quebra de guarda e o tech", "O hitstop e o tremor").

**A quebra na cápsula** (TASK-12.4; até o manequim da TASK-12.9 e o som da TASK-12.6). A primeira versão baixava a espada em vermelhão e não mostrava o agarrão; jogando, o Arthur não entendeu o que acontecia, e o replay mostrou 12 agarrões dele que a tela não deixou ver (F-211). Ele escolheu a rodada de tela abaixo (F-212):
- **Na preparação da quebra,** a espada fica na pose de descanso. Uma mão em vermelhão, uma esfera de 0,1 m de raio, aparece no eixo do corpo, a 1,3 m de altura, desde o tick 0. O HUD mostra uma seta para cima, na mesma cor.
- **No ativo,** a mão sai pela reta da quebra, 0,2 m por tick, até 1,2 m: a mesma conta do toque, então quem joga vê a mão passar ou pegar. Na recuperação, a mão volta para o corpo e some no fim dela.
- **O agarrão:** quando a quebra pega, a mão para no peito do outro, no eixo dele a 1,3 m, e os dois lutadores acendem em vermelhão, pulsando, enquanto estão presos. A cápsula inteira vira vermelhão, porque uma luz vermelha sobre o cinza claro sairia branca; o brilho vai de 0,1 a 0,9 e pulsa duas vezes nos 400 ms presos, os dois no mesmo compasso, contado do contato. A mão chega ao peito um tick depois de quem foi agarrado saber, porque quem agarrou só sabe pela foto (leitura v0 do Claude, DEC-0017).
- **Aceso = preso** (F-213): um lutador fica aceso enquanto a ação exibida dele é a de quem agarra ou a de quem foi agarrado, ou seja, enquanto o agarrão não o deixa agir.
  - **Nos 400 ms presos,** os dois pulsam, como acima.
  - **Depois da soltura, sem o tech,** quem agarrou apaga em C + 24, porque já age. Quem foi agarrado continua aceso: o brilho salta para 0,9 no primeiro tick depois da soltura, C + 24, e cai em linha reta até 0,2 no último tick preso, C + 75. Ele apaga em C + 76, quando volta a agir (`combate.md`, "O agarrão").
  - **Com o tech,** quem foi agarrado apaga na soltura, C + 24, porque age ali, e quem agarrou apaga dois ticks depois, em C + 26.
  - **Um golpe que pega** quem está aceso troca o agarrão pelo tranco do golpe, e o brilho apaga.
  - **Por quê:** na primeira versão, o tranco depois da soltura não acendia. Os dois apagavam juntos, e nada na tela dizia que o outro seguia preso até C + 75: o Arthur agarrou 12 vezes e não viu a vantagem (F-213). O brilho que cai é o relógio de quem agarrou: um golpe que chega enquanto o outro está aceso pega sem defesa, e o carregado garantido é o que sai logo depois da soltura (`combate.md`, "A quebra de guarda e o tech").
  - Os números 0,9 e 0,2 e a queda em linha reta são leitura v0 do Claude (DEC-0017); o Arthur julga jogando.
- **Quem é agarrado** ganha um flash branco na cápsula no tick em que sabe, como o da reação a um golpe, visto em todas as telas. A tela dele mostra "Botão do meio!", ou o rótulo da tecla da quebra mais "!" se ela foi remapeada, 48 px abaixo do centro, no tamanho de letra do HUD. O aviso fica enquanto a janela do tech está aberta e some no aperto, não quando o tech conta. A câmera ainda treme 100 ms e 0,5°, a linha "Quebra pega" do `combate.md`, e a opção "Tremor da câmera" desliga só o tremor.
- **O tech** apaga o aviso e solta um sopro na cor do lutador, enquanto o som não chega.
- **O contorno que pulsa** do desenho espera o manequim: a cápsula não tem contorno, e o brilho dos dois faz esse papel até lá.

### O som entra na fase 2 (F-172 §2; DEC-0050)

Os três canais só valem com os três (DEC-0031 §1), e o som nunca entrou no jogo porque só entra áudio com licença livre (DEC-0029; Q-32). Pela escolha do Arthur, a fase 2 traz um pacote CC0 pequeno, com um som por token da tabela acima (o "whoosh" do leve, o som longo do carregado, o "swish", o "clang", o "tunk", o "thud", o pisão, o estalo da finta e o baque do agarrão), no bus "leitura" com o sidechain de 12 dB (DEC-0031 §4). A filha do som o escolhe pela política de assets, com a licença ao lado e a linha no `CREDITS.md` (DEC-0029). O som entrou na TASK-12.6, com o StarNinjas e a Kenney (F-224): "O som na tela".

### O HUD do duelo (TASK-12)

A vida dos dois no topo, o placar e o relógio no centro, a stamina onde já está, e o token do golpe do outro repetido com forma e cor (`partida.md`, "O que se vê"). O detalhe sai na filha da partida. Por que o leve não tem cor: ninguém reage a 300 ms com os 100 ms do bloqueio, então ele se defende por leitura ou distância, e a cor marca a exceção que exige outra resposta (F-053 §2.4; For Honor e Naraka, F-053 §1).

### O leve na tela (TASK-12.1)

Leituras v0 do Claude (DEC-0017), na cápsula, antes do manequim (DEC-0050):

- **A espada de blocos:** uma caixa de 1,4 × 0,06 × 0,02 m, presa na mão, a 0,6 m do eixo e 1,3 m acima dos pés. Em repouso, à direita, apontando para a frente e para baixo. Na preparação, vai para trás, sem cor: a pose do leve é a lâmina indo para trás. No ativo, varre exatamente o arco que a regra testa, da direita para a esquerda, em vermelhão `#D55E00`. Na recuperação, volta ao repouso. A pose é uma função do estado (a ação, o tick em que a fase começou e a direção do golpe) e do tick, como a DEC-0030 §4 pede ao manequim; o rollback nunca a toca.
- **Dois sinais, uma vez por evento, pela chave** (DEC-0031 §6): o rastro do arco em vermelhão, um por golpe, pela chave do tick em que o ativo começou; e o flash branco do corpo de quem levou, 100 ms, pela chave do tick do contato do golpe levado. A re-simulação não os toca de novo, e a SyncTest exige os sinais apresentados iguais aos golpes mais os acertos.
- **As duas vidas no HUD:** a de quem joga no topo à esquerda e a do outro lutador no topo à direita, cada uma com a barra e o número, lidas do estado exibido a cada quadro, como a stamina. A do boneco desce 12 por acerto e volta a 100 dois segundos depois do último (`partida.md`, "A vida sem partida"). O HUD do duelo da TASK-12.7 parte delas.
- **Detalhes do implementer** (TASK-12.1, leituras v0 do Claude, DEC-0017):
  - **A espada de blocos** tem a origem na mão. Em repouso, a mão fica a −60° da frente, à direita, e a lâmina aponta 20° para a direita e 50° para baixo; a ponta fica a uns 0,23 m do chão. No último tick da preparação, a mão vai a −80° e a lâmina aponta para trás, a −150°, nivelada. A preparação e a recuperação passam entre essas poses em linha reta, tick a tick. No ativo, a mão e a lâmina ficam no fim da fatia do tick, exatamente onde a regra mede (`Blade.segment`). Fora do ativo, a lâmina é cinza neutro, (0,55; 0,55; 0,57), fora das cores dos tokens; no ativo, vermelhão sem luz, para não escurecer na sombra.
  - **O rastro do arco** é a coroa da fatia varrida, de 0,6 m a 2,0 m do eixo, na altura da mão, do começo do arco até o fim da fatia do tick exibido, em vermelhão a 40 % de opacidade, como os outros rastros. Ele segue o corpo enquanto dura o ativo daquele golpe e some em 200 ms depois dele.
  - **O flash** pinta a cápsula de branco sem luz por 100 ms e volta ao tom do lutador. Ele toca no tick seguinte ao do contato, o primeiro em que o estado de quem levou o mostra (DEC-0051 §3), e a chave é o tick do contato.
  - **As barras de vida** têm 300 × 24 px na base de 1080p, a largura da barra da stamina e o dobro da altura, com a margem de 24 px do HUD. O número fica do lado de dentro da tela: à direita da barra da esquerda e à esquerda da barra da direita. As cores são as da stamina, do mesmo Theme.

### A guarda e o tranco na tela (TASK-12.2)

Leituras v0 do Claude (DEC-0017), na cápsula e na espada de blocos, antes do manequim (DEC-0050). Os números do tremor são do `combate.md` ("O hitstop e o tremor").

- **Os tokens como dado** (DEC-0031 §5): `data/tokens_v0.tres` (`TokensData`, um `TokenData` por estado) guarda a cor, o nome da pose e a forma do HUD dos quatro estados que o duelo já lê. A cor "Nenhuma" fica guardada com alfa 0.

  | Estado | Quando | Cor | Pose | Forma no HUD |
  |---|---|---|---|---|
  | Leve, preparação | `WINDUP` | Nenhuma | `blade_back`, a lâmina para trás | Triângulo |
  | Ativo | `ACTIVE` | Vermelhão `#D55E00` | `arc`, o arco da regra | Losango |
  | Guarda | `BLOCK` e `BLOCKSTUN` | Nenhuma | `blade_upright`, a lâmina quase vertical à frente | Quadrado |
  | Reação | `HITSTUN` | Branco, o flash do corpo | `recoil`, a lâmina jogada para baixo e para fora | Círculo |

  A recuperação e o repouso não têm token. A espada, os sinais e o HUD leem o arquivo; a simulação, nunca.
- **A pose da guarda:** a mão a −20° da frente, a 0,9 m do chão, e a lâmina erguida a 80°, a ponta perto da cabeça. Ela sobe do repouso até lá em linha reta nos 6 ticks da guarda, e no blockstun fica alta. Na reação, a mão vai a −75°, e a lâmina aponta −70° para o lado e 70° para baixo. A cor da reação é a do flash do corpo, nunca a da lâmina.
- **A paradinha na tela:** congelado, o corpo fica parado, e a espada e o rastro do arco seguram a pose do impacto: a pose lê o último tick da paradinha, que, com o relógio do golpe andado para a frente, é a do tick antes dela (`Combat.posed_tick`). A chave do rastro é o tick em que o ativo começou antes da paradinha (`Combat.active_began`), então a paradinha de quem bateu nunca faz um segundo rastro.
- **O tremor da câmera:** no golpe que pega, a câmera de quem levou treme 100 ms com até 0,5°; no bloqueio, a de quem bloqueou, 100 ms com até 0,3° (`combate.md`). É um tremor de 25 Hz no pitch e de 15 Hz no yaw, que cai em linha reta da amplitude a zero nos 100 ms: uma batida, não um balanço. Ele inclina só a vista, nunca o yaw e o pitch que o input lê, então a mira e o corpo ficam onde o mouse os pôs. Toca uma vez por evento, pela chave do lutador e do `hurt_tick` ou do `block_tick`, só na câmera do lutador que este PC vê, e nunca na re-simulação (DEC-0031 §6). Um novo toma o lugar do que toca. A linha "Tremor da câmera" das opções o desliga.
- **O sinal do bloqueio:** um evento novo dos sinais, uma vez por golpe bloqueado, pela chave do tick do contato, como o do golpe que pega; no v0 ele só treme a câmera, e o "tunk" entra com o som (TASK-12.6).
- **O token no HUD:** ao lado da vida do outro lutador, do lado de dentro da tela, uma marca de 24 × 24 px na base de 1080p mostra a forma e a cor do token do estado exibido dele: a cor do token, ou o branco neutro do HUD (0,92; 0,92; 0,92) num token sem cor, sobre o contorno escuro do HUD, a 55 %. As formas cabem no círculo da marca, e o lado do quadrado é 80 % do diâmetro, para ele não pesar mais que as outras. Na recuperação e no repouso, nada. As cores e o contorno vêm do Theme (`TokenMark`).
- **O boneco que ataca** (`partida.md`): virado para quem joga, ele dá um leve a cada 3 s, sem andar. Com a guarda alta de frente, quem joga vê a lâmina erguida, o tremor de 0,3° e a vida cheia; pelas costas, o flash, o tremor de 0,5° e 12 de vida a menos.

### O carregado, o parry e a finta na tela (TASK-12.3)

Leituras v0 do Claude (DEC-0017), na cápsula e na espada de blocos, antes do manequim (DEC-0050) e antes do som (TASK-12.6). As cores e o que cada estado mostra são os da tabela "Os três canais por estado"; os números do tremor são do `combate.md` ("O hitstop e o tremor").

- **Os tokens novos** (`data/tokens_v0.tres`), cada um com forma própria no HUD, oito no total:

  | Estado | Quando | Cor | Pose | Forma no HUD |
  |---|---|---|---|---|
  | Carregado, preparação | `WINDUP` do carregado | Azul celeste `#56B4E9` | `overhead`, a espada acima da cabeça | Hexágono |
  | Parry, janela | `PARRY`, só nos 12 primeiros ticks | Amarelo `#F0E442` | `crossed`, a lâmina cruzada à frente | Cruz (um X) |
  | Finta | `FEINT` | Nenhuma | `snap`, a pose voltando num estalo | Anel |
  | Aparado | `PARRIED` | Nenhuma | `reflect`, a lâmina jogada para cima e para trás | Estrela |

  O token passa a ser escolhido pela ação, pelo golpe e, na postura do parry, pelo tick (`TokensData.for_state`): a preparação do leve e a do carregado são a mesma ação com golpes diferentes, e o amarelo só vale na janela. Depois da janela, a postura segue com a lâmina cruzada, sem cor, e o HUD não mostra nada, como numa recuperação. O ativo do carregado usa o token do ativo, o vermelhão.
- **A espada no carregado:** desde o primeiro tick da preparação, a mão vai a 1,9 m do chão, a −15° da frente, e a lâmina passa da vertical, a 115°, com a ponta atrás da cabeça, em azul; a pose não espera a preparação encher, porque o azul do tick 0 é o que a pessoa conta para aparar. No ativo, a mão e a lâmina ficam onde a regra mede, no fim da fatia de elevação do tick (`Blade.cut_segment`), em vermelhão, e a ponta desce de 2,2 a 0,6 m. Na recuperação, volta do fim do corte ao repouso em linha reta.
- **O rastro do corte:** o mesmo anel do rastro do leve, de 0,6 a 2,0 m, em pé no plano vertical da direção do golpe, do começo do corte até o fim da fatia exibida, em vermelhão a 40 %.
- **A armadura:** quando um leve bate na preparação, a espada treme sem recuar: a mão pula 4 cm para um lado e para o outro, a cada tick, e o pulo encolhe até parar em 6 ticks (100 ms), a partir do tick seguinte ao contato, o primeiro em que o estado o mostra. A altura e o giro da lâmina não mudam, e o azul não some. A chave é o `hurt_tick`, um carimbo, então o rollback refaz o mesmo tremor. O corpo pisca branco como num acerto: o leve pegou, só não parou o golpe.
- **O parry:** na postura, a mão fica à frente, a −25° da frente e a 1,35 m do chão, e a lâmina atravessa o corpo, virada 80° para a esquerda e 20° para cima, em amarelo só na janela. Leitura v0 do Claude (DEC-0017).
- **A finta:** a pose volta da espada acima da cabeça ao repouso em 2 ticks (`SNAP_TICKS`), um estalo e não um balanço. Leitura v0 do Claude (DEC-0017). O estalo seco entra com o som (TASK-12.6).
- **Quem foi aparado:** a lâmina fica jogada para cima e para trás, por cima do ombro direito, durante todo o tranco: a mão a −50° da frente e a 1,7 m do chão, a lâmina virada −160° e 55° para cima (leitura v0 do Claude, DEC-0017); é o "reflexo" que o Arthur imaginou (F-188), na versão da cápsula; a animação dele é da TASK-12.10.
- **Os sinais do parry**, uma vez por evento, pela chave (DEC-0031 §6): em quem aparou, pelo `parry_tick`, no tick seguinte ao contato; em quem foi aparado, pelo `parried_tick`, dois ticks depois do contato, quando a foto mostra o parry a ele. Nos dois, o corpo pisca no amarelo do parry por 150 ms, e saem faíscas: dez riscos amarelos em leque, a partir do meio da lâmina à frente do corpo, que crescem até 0,6 m e somem em 150 ms (leitura v0 do Claude, DEC-0017), sem sorteio, iguais em todo PC. O "clang" entra com o som.
- **Os tremores:** o parry treme a câmera do lutador que este PC vê, 150 ms a 1,0°, dos dois lados, cada um pelo próprio evento. No carregado que pega, a câmera de quem levou treme 200 ms a 1,5°, e a de quem bateu, 200 ms à metade da amplitude, 0,75° (`hit_shake_attacker_share`, 0,5; `combate.md`: "metade em quem bateu"); a metade de quem bateu toca pelo mesmo evento do golpe levado, no tick seguinte ao contato. O leve não treme quem bate. Todos respeitam a opção "Tremor da câmera".
- **O token no HUD:** as quatro formas novas cabem no círculo da marca, como as outras: o hexágono regular, a cruz de duas barras em X, o anel com a espessura de metade do raio e a estrela de cinco pontas, com as pontas de dentro a 45 % do raio.

### O golpe que desce na tela (TASK-12.5)

O sinal nasce com a manobra (F-139; "Toda manobra nasce com o seu sinal"; TASK-12.5, critério 10). Números v0 do Claude (DEC-0017), na cápsula e na espada de blocos, antes do manequim (DEC-0050) e do som (TASK-12.6). A regra do golpe está no `combate.md`, "A matriz no tick".

- **A espada no golpe que desce:** a preparação vai do repouso do leve ("O leve na tela"), sem inclinação, à pose do fim da preparação já no cone, em linha reta, tick a tick: a mão a −80°, a 0,42 m do eixo e 0,42 m abaixo dos 1,3 m, e a lâmina a −150°, 45° abaixo do plano. A recuperação volta do fim do arco inclinado ao repouso, também em linha reta. No ativo, a mão e a lâmina ficam onde a regra mede, no fim da fatia do tick, com a inclinação (`Blade.segment`), em vermelhão `#D55E00`.
- **O rastro do cone:** o anel do rastro do leve, de 0,6 a 2,0 m do pivô, ao longo da lâmina (0,42 a 1,41 m do eixo), mas na superfície do cone que a lâmina varre, 45° abaixo da altura da mão, do começo do arco até o fim da fatia exibida, em vermelhão a 40 %. Some em 200 ms, como o do leve.
- **O acerto:** o flash e o tremor são os do leve ("O leve na tela"; `combate.md`, a linha "Leve acerta" de "O hitstop e o tremor").
- **A queda da parede e a soltura pelo golpe:** nenhum sinal novo. O flash do golpe toca em C + 1, e em C + 1 + h o rastro da corrida acaba ("O rastro da corrida", em "A parede na tela") e o cabo some ("O cabo", em "O gancho na tela"), pelos carimbos de sempre, no tick em que acontecem.
- **O aperto sem golpe no voo:** sem sinal, como todo aperto que espera na vaga.

### O som na tela (TASK-12.6)

O terceiro canal entra com os pacotes que o Arthur escolheu, o do StarNinjas e os da Kenney, todos CC0 (F-224; F-225; DEC-0029), em `assets/third_party/` com a linha no `CREDITS.md`. Cada estado da tabela "Os três canais por estado" toca o seu som uma vez, pela chave do evento, quando aparece pela primeira vez no estado exibido, no bus "leitura"; a re-simulação não o toca de novo, e um som tocado não se desfaz (DEC-0031 §4 e §6). A arma de longe espera o arco. O "thud" mais grave do golpe que mata espera o KO da partida (TASK-12.7): é a sequência que o orquestrador deu às tasks, não uma decisão. O golpe que desce é um leve e toca os sons do leve ("O golpe que desce na tela").

| Estado | Som | Arquivo | Nível | Quando toca |
|---|---|---|---|---|
| Leve, preparação | "Whoosh" curto | `sword_4.wav` (StarNinjas) | −9 dB | No tick em que a preparação começa |
| Carregado, preparação | Som longo, subindo | `sword_10.wav` (StarNinjas), a partir de 180 ms, com o tom de 0,8 a 1,25 | −8 dB | No tick em que a preparação começa; o tom sobe tick a tick até o último tick dela |
| Ativo, golpe de lâmina | "Swish" | `sword_6.wav` (StarNinjas) | −5 dB | No tick em que o ativo começa; a mão da quebra não corta o ar e não tem |
| Parry, janela | Um toque | `impact_metal_light_002.wav` (Kenney, Impact Sounds) | −10 dB | No aperto do parry |
| Parry, acerto | "Clang", o mais forte | `sword_clash_1.wav` (StarNinjas) | 0 dB | No tick seguinte ao contato, em quem aparou: um por parry, porque é um choque só de duas lâminas, embora os dois corpos pisquem |
| Quebra de guarda, preparação | Um pisão | `impact_wood_heavy_002.wav` (Kenney, Impact Sounds) | −3 dB | No tick em que a preparação começa |
| Finta, o corte | Um estalo seco | `metal_latch.wav` (Kenney, RPG Audio) | −4 dB | No tick do corte |
| Bloqueio, a guarda subindo | Um som baixo | `cloth_2.wav` (Kenney, RPG Audio) | −14 dB | Quando a guarda sobe do repouso; não depois do blockstun com o botão segurado, em que ela já está alta |
| Bloqueio, o impacto | "Tunk" | `impact_plate_heavy_003.wav` (Kenney, Impact Sounds) | −6 dB | No tick seguinte ao contato bloqueado |
| Reação | "Thud" | `impact_punch_medium_000.wav` (Kenney, Impact Sounds) | −3 dB | No tick seguinte ao contato |
| Armadura | O "thud" abafado | `impact_soft_medium_002.wav` (Kenney, Impact Sounds) | −9 dB | No lugar do "thud", quando o golpe pega na preparação do carregado e não a para |
| Agarrão | Um baque | `impact_punch_heavy_004.wav` (Kenney, Impact Sounds) | −3 dB | No tick seguinte ao contato da quebra |
| Agarrão, o tech | O estalo | `belt_handle_1.wav` (Kenney, RPG Audio) | −4 dB | No tick em que o tech conta |

Leituras v0 do Claude (DEC-0017), que o Arthur julga ouvindo, com fone (TASK-12.6, critério 6):

- **Os arquivos:** ninguém tinha ouvido os 20 do StarNinjas nem os da Kenney (F-225 §1 e §2), e o Claude não ouve: escolheu pela medida, no próprio Godot. A duração, o pico, o começo (o som tem de começar no tick do evento), o brilho e a soma dos canais, porque um par estéreo que se cancela em mono ficou de fora. O `sword_clash_1` é o choque mais forte e o que soa mais tempo, depois do corte do silêncio. O `sword_10` é o único longo que começa cedo: o `sword_9`, que a pesquisa também propôs, fica quase mudo nos primeiros 400 ms.
- **Os níveis:** nove repetem, som por som, os ganhos do `GAINS_DB` do `probe_audio.gd` da sonda da rodada 2, um arquivo fora do repositório, em `../netfox-sonda/sonda/` (F-061 §6): o "whoosh" curto a −9 dB, o som longo a −8, o pisão a −3, o estalo da finta a −4, o "swish" a −5, o toque do parry a −10, a guarda a −14, o "tunk" a −6 e o "thud" a −3. O "clang" passou de +1 dB na sonda a 0 dB, o topo do bus, e segue o som mais forte (F-061 §1). Três são leituras novas: a armadura a −9 dB, o "thud" 6 dB abaixo, abafado; o agarrão a −3 dB, o nível do "thud", que a sonda tocava também na quebra que passava; e o tech a −4 dB, o nível do estalo da finta. Cada arquivo tem o pico em −1 dBFS, então o nível da tabela é o volume do som no bus.
- **Quem toca o quê:** o "clang" toca uma vez por parry, em quem aparou, e não nos dois lados, como o flash; a mão da quebra não toca o "swish", como não desenha o arco; o "thud" abafado toma o lugar do "thud" quando o golpe pega na preparação do carregado; e a guarda só soa quando sobe do repouso, porque no blockstun ela fica alta ("A guarda e o tranco na tela").
- **O começo do carregado:** 180 ms adentro do arquivo, onde o som sobe de −44 para −13 dB. O corte do import, a −50 dB, não tira essa entrada.
- **A subida do carregado:** o tom vai de 0,8 a 1,25 do primeiro ao último tick da preparação, em linha reta, pelo tick exibido, como a pose da espada. É o `pitch_scale` do Godot, que acelera o som junto: uns 7,7 semitons em 700 ms.
- **O fim do som da preparação:** quando o estado exibido sai da preparação, para o ativo, a finta ou o golpe levado, o som dela some em 60 ms, para não estalar. Os outros sons tocam até o fim.
- **Onde o som mora:** no meio do corpo do lutador, e a posição dá a direção, esquerda ou direita, sem Doppler (DEC-0031 §4). O som não cai com a distância, também leitura v0 do Claude, sem fonte: no 1v1, os dois ficam perto da câmera; no 4v4, a queda com a distância volta à mesa.
- **O sidechain:** em "musica" e em "ambiente", um compressor com o sidechain no "leitura": limiar −40 dB, razão 20:1, ataque de 20 µs, soltura de 100 ms e mistura de 0,75. O compressor do Godot baixa em proporção a quanto o token passa do limiar, e a mistura deixa um quarto da música sem compressão, então a queda fica em 12 dB com qualquer token, do mais alto ao mais baixo (20 log10 0,25 = −12 dB). Medido no motor: −20 dB antes, −32 durante e −20 depois, nos dois buses, com o token mais alto e com o mais baixo; a música volta em menos de meio segundo depois do fim do token. A sonda abaixou de 33 a 39 dB, demais (F-061 §4).
- **O formato:** WAV mono de 16 bits na taxa original, 44,1 ou 48 kHz, com o Trim do import e a compressão QOA, o padrão do Godot (DEC-0031 §4; F-051 §5.3). O OGG dos pacotes foi decodificado pelo próprio Godot, sem ferramenta de fora.
- **Sem tela:** o servidor e as rodadas do portão não carregam os sons nem criam player. A contagem segue, e a SyncTest do leve confere 12 sons apresentados para 12 eventos.
- **Fica para depois:** a música e o ambiente, que têm os buses, vazios (fora do escopo da TASK-12.6); e, pela sequência que o orquestrador deu às tasks, não por uma decisão, os sons das manobras do movimento, que os mesmos pacotes podem servir, e o golpe que mata, com o KO (TASK-12.7).

### Onde o sinal mora

No mundo: a pose, o rastro e o brilho na arma. O HUD repete com forma e cor, e cobre o que está fora da tela (F-053 §5). Nunca só por cor (F-053 §2.2).

### A paleta

O eixo azul–amarelo e o claro–escuro da Okabe-Ito; nenhum verde; laranja nunca junto do vermelhão ou do amarelo; 3:1 contra o fundo (F-053 §3.3, §3.4 e §3.6). Sob deuteranopia, o par vermelho × verde vira dois tons de oliva, e os tokens seguem separados pelo brilho; o roxo "de longe" chega perto do cinza do leve, a conferir no arco (F-061 §4). A cor de time é o contorno e o anel, nunca uma cor de token; o anel do 2 em 1 usa forma (F-053 §6).

### O som com prioridade

O bus "leitura", com um player por som, nunca cortado pelo limite de vozes (o Godot corta o mais antigo, sem prioridade, F-051 §5.1), e um compressor em sidechain que abaixa música e ambiente em uns 12 dB (v0; a sonda abaixou 33 a 39 dB, demais, F-061 §4). WAV mono com Trim para golpes e passos, Ogg para música; Doppler desligado (F-051 §5.3 e §5.1).

### A chave do evento

Som e efeito tocam uma vez por evento, pela chave (nó, tipo, id), quando o evento aparece pela primeira vez no estado exibido; nunca na re-simulação; e nunca se desfazem (DEC-0031 §6; F-061 §2). O `is_fresh` do netfox cobre só o nó que o PC simula: na sonda a ping 120, ele veria de um terço a metade dos eventos. O atraso de visão vem do tick que o próprio estado carrega (DEC-0031 §7).

### O que a sonda mediu e o que o Arthur leu

| Medida | Valor | Fonte |
|---|---|---|
| SyncTest com rollback forçado: eventos apresentados, `is_fresh`, ingênuos | 42, 42, 168, com zero divergência em 10.752 conferências | F-061 §2 |
| Cliente a ping 120, 36 s: apresentados, `is_fresh`, ingênuos | 42 a 56, 18 a 24, 98 a 113 | F-061 §2 |
| O bot leitor de 200 ms a ping 120: carregado, quebra, finta, leve | 8 de 8, 13 de 16, 12 de 12, 5 de 12 | F-061 §3 |
| O Arthur, 4 jogos: a cor do carregado | Lida: F em meio segundo, 29 de 29 no primeiro par de jogos | F-062 §3 |
| O tempo do parry no carregado de carga sorteada | 1 em 29, depois 0 em 21: o F de 200 a 770 ms cedo | F-062 §3; F-063 §2 |
| O parry no leve, de preparação fixa | 3 e 3, com margem de 0 a 33 ms | F-062 §2; F-063 §2 |
| A forma da quebra, depois com a mão vermelha | F em vez de esquiva; esquiva a tempo 1 de 27 e 2 de 22 | F-062 §3; F-063 §2 |
| A ping 14 contra a ping 119 | O mesmo padrão: não é o lag | F-063 §3 |

## A base da interface e a acessibilidade mínima (DEC-0031)

| O quê | Como | Fonte |
|---|---|---|
| O Theme | Um só, em `gui/theme/custom`, criado com a primeira cena de interface, o HUD: `ui/theme/game_theme.tres`; tipos como seletores, itens como propriedades, variações como classes | F-051 §3.1 e §3.2; F-100 §1; TASK-10.2 |
| A base | 1920 × 1080 com `canvas_items` e `expand`, guardada no teste de configurações; hoje valia 1152 × 648 | F-051 §3.3; F-054 §2 |
| A escala | `content_scale_factor` nas opções, de 0,8 a 1,5 (v0) | F-051 §4.4 |
| As teclas | Posição física, remapeáveis desde o primeiro dia, salvas em `user://`, com o rótulo do teclado ativo | F-051 §4.2 e §4.3 |
| A cor | Nenhuma informação só por cor | F-053 §2.2 |
| Os menus | Nomes de acessibilidade; o leitor de tela na partida fica fora do v0 | F-051 §4.1 |
| As traduções | Chaves por ID, com pt-BR e en | F-051 §3.5 |
| O HUD | Barras e números leem o estado, nunca um timer | F-051 §3.4 |

### O HUD da stamina (TASK-10.2)

Leitura v0 do Claude, que o Arthur julga jogando (DEC-0017; TASK-10.2).

- **A barra:** 300 × 12 px na base de 1080p, no canto inferior esquerdo. O papel não tem pixel; a medida é a da tela (TASK-10.2).
- **O número:** ao lado da barra, em pontos inteiros, arredondado para baixo. O modo vem acima, em texto: "No chão" ou "No ar" (TASK-10.2).
- **O traço:** abaixo do custo do pulo duplo, 10 pontos, o número ganha um traço de 2 px embaixo. É forma, não cor (DEC-0031 §2; `movimento.md`, "Pulo e ar").
- **De onde vem:** a barra se calcula do estado exibido a cada quadro, pelo valor e pelo carimbo da stamina. Nenhum timer, nenhum contador (F-051 §3.4; `movimento.md`, "Stamina").
- **Quem tem:** só o PC com tela; o servidor dedicado nunca cria o HUD (`arquitetura/visao-geral.md`, "As cenas").

### O Theme, o lugar das fontes (TASK-10.2)

- O Theme único, `ui/theme/game_theme.tres`, guarda a fonte, os tamanhos e as cores de toda a tela. Nenhuma cena de interface carrega fonte ou cor própria; um teste confere (DEC-0031 §8).
- A fonte é a padrão do Godot, em 16 px na base de 1080p, o tamanho que os textos da TASK-9 já tinham. O texto ganha um contorno escuro de 4 px, para se ler sobre os blocos claros. A margem do canto é de 24 px. Leitura v0 do Claude (DEC-0017; TASK-10.2).
- As cores do HUD são branco e preto: a barra cheia em branco sobre um fundo preto translúcido. Nenhuma cor de token (DEC-0031 §1 e §3).
- Cada texto da tela é uma chave de tradução, com pt-BR e en. Um teste reprova a chave sem mensagem num dos dois idiomas (DEC-0031 §8).

### Toda manobra nasce com o seu sinal (F-139)

Decisão do Arthur, depois de jogar a parede ajustada: "Ter um feedback visual de tudo" (F-137; F-139).

- **A regra:** toda manobra nova entra no jogo já com um sinal visual que mostra que ela aconteceu e em que fase está: o rastro e a baforada (TASK-10.4), a marca, a inclinação e o rastro da parede (TASK-10.5; TASK-10.10). Uma manobra sem sinal não está pronta.
- **No plano de cada task de manobra:** o sinal é um critério de aceite, com os números v0 do Claude escritos aqui antes do código (DEC-0017).
- **Como os outros sinais:** só na tela, fora do estado, uma vez por chave e nunca na re-simulação (DEC-0031 §6); no tom neutro do lutador e sem ativo novo enquanto não houver arte (DEC-0029).
- **O som** segue a Q-32: entra quando houver um pacote com licença.

### O dash na tela (TASK-10.4)

Leituras v0 do Claude, que o Arthur julga jogando (DEC-0017; TASK-10.4).

- **A tecla:** o dash é o Shift esquerdo, por posição física; o Shift direito não faz nada. O toque duplo na direção, como no GunZ, fica para depois, se o Arthur pedir (F-121; `project.godot`, `[input]`).
- **O modo:** o HUD diz "No dash" ("Dashing" em inglês) nos 200 ms do dash, além de "No chão" e "No ar" (TASK-10.4).
- **O arco da recarga:** acima do modo, um anel de 24 × 24 px na base de 1080p, com 4 px de espessura: o arco branco sobre o anel preto translúcido, as cores e a espessura do Theme (`DashCooldownArc`). Ele começa cheio no tick do dash e esvazia, no sentido horário a partir do topo, até o próximo poder sair: 600 ms, os 200 do dash mais os 400 da recarga (`movimento.md`, "Dash"). Ao lado, os décimos de segundo que faltam, arredondados para cima, para nunca dizer 0 enquanto espera: de "0,6 s" a "0,1 s", com a vírgula em pt-BR e o ponto em en, pela chave `HUD_DASH_COOLDOWN`. Com o dash livre, os dois somem, e a linha guarda a altura, para o resto não pular. Tudo se calcula do `dash_tick` e do tick, sem timer (F-051 §3.4).
- **Os sinais das manobras:** só visuais no v0; o som espera um pacote com licença (DEC-0029; Q-32).
  - **O rastro do dash:** a caixa do espaço que a cápsula varreu, da largura do diâmetro e da altura da cápsula, do ponto em que o dash apareceu até o corpo. Ela segue o corpo enquanto o dash dura e some em 200 ms, a duração do próprio dash.
  - **A baforada do pulo duplo:** um disco fino sob os pés, onde o pulo duplo saiu, que cresce do raio da cápsula até 3 raios e some na subida do pulo, 350 ms.
  - Os dois são translúcidos, a 40 %, sem luz, e usam o tom neutro do próprio lutador: o cinza claro de quem joga, o escuro do outro. Nenhum usa cor de token, nem o branco do flash da reação (DEC-0031 §1 e §3).
  - Tocam uma vez por chave (lutador, tipo, carimbo), quando aparecem pela primeira vez no estado exibido, e nunca na re-simulação (DEC-0031 §6). Sem tela, como no servidor dedicado e no portão, contam e não desenham.
- **A régua do dash:** faixas de 0,1 × 0,01 × 2 m a cada 4 m, a distância do dash, em x de −10 a 30 e em z de 14 a 16, ao sul dos pontos de nascimento, na cor das peças ("A cara da arena"). São só malha, sem colisão, e ficam fora do percurso da referência e das cenas da SyncTest (TASK-10.4).

### A parede na tela (TASK-10.5)

Leituras v0 do Claude, que o Arthur julga jogando (DEC-0017; TASK-10.5).

- **O modo:** o HUD diz "Na parede" ("Wall running" em inglês) da entrada ao fim da corrida, pela chave `HUD_MODE_WALL_RUN`, além de "No chão", "No ar" e "No dash".
- **A marca do pulo da parede:** a baforada do pulo duplo em pé contra a parede. Um disco fino com o eixo na normal da parede, na altura do meio do corpo, onde o lutador estava ao pular, que cresce do raio da cápsula até 3 raios e some na subida do pulo, 350 ms. Translúcido a 40 %, sem luz, no tom neutro do próprio lutador, como os outros sinais; toca uma vez por chave, pelo `wall_jump_tick`, durante o voo que o pulo começou, e nunca na re-simulação (DEC-0031 §6).
- **A inclinação da cápsula (TASK-10.10):** na corrida, a malha da cápsula e a viseira inclinam 15° para longe da parede, com o pivô nos pés, entrando em 100 ms na entrada e saindo em 100 ms no fim, de forma linear, a cada quadro exibido. Ao sair, ela volta inclinando para longe da parede que deixou. Só na tela: o estado, o corpo e a cápsula de colisão não mudam, e o rollback, o replay e a SyncTest não a veem (`movimento.md`, "O que se vê na parede"; DEC-0031 §6; Q-37).
- **O rastro da corrida (TASK-10.10):** o rastro do dash, curto. A mesma caixa translúcida no tom do lutador, mas só do ponto em que o corpo estava há 200 ms, a duração do dash, até o corpo: uns 1,6 m a 8 m/s, que acompanham a corrida em vez de desenhar a parede inteira. O comprimento conta os ticks do netfox, não o tempo do quadro, para ser o mesmo em qualquer fps. Some em 200 ms depois do fim da corrida. Toca uma vez por chave, pelo tick em que a corrida começou, então uma emenda continua o mesmo rastro, e o rollback não o duplica. "Curto" sem número no papel: a duração do dash é a leitura v0 do Claude (DEC-0017), e nenhum ativo novo entra (DEC-0029).
- **A câmera** não inclina na corrida no v0 (`movimento.md`, "Corrida na parede").
- **As peças da arena:** a `ParedeLonga`, o `CorredorOeste`, o `CorredorLeste` e o `PatamarDoCorredor` usam a cor das peças ("A cara da arena"; `movimento.md`, "Métricas de nível").

### O gancho na tela (TASK-10.6)

Leituras v0 do Claude, que o Arthur julga jogando (DEC-0017; F-141). O sinal nasce com a manobra (F-139).

- **A tecla:** o gancho é o Q, por posição física (F-140 §1; DEC-0031 §8).
- **A mira:** um anel de 24 × 24 px na base de 1080p, no centro da tela, com 2 px de traço, branco com contorno escuro translúcido, as cores do HUD. Ele ganha um ponto de 5 px no centro quando o Q prenderia agora: um raio só da tela acha cenário de 3 a 25 m, e o gancho está livre, fora do dash, sem outro gancho no ar e fora da recarga. É forma, não cor (DEC-0031 §2). O raio da mira sai do ponto O exibido, os pés exibidos mais 1,6 m para cima e a subida da câmera, e o ombro para a direita do yaw da câmera (no padrão, a câmera centrada, 2,2 m e 0, TASK-12.15 e DEC-0059; na câmera do ombro, 1,6 m e 0,8 m, F-222), pela câmera, a cada quadro, e nunca entra no estado (`movimento.md`, "Gancho"; DEC-0045). O anel fica onde esse raio se projeta na tela: o centro, com a câmera livre; quando uma parede empurra a câmera, para trás ou pelo ombro, o anel acompanha o raio, para nunca mentir (TASK-10.11). As cores e o traço vêm da classe `Reticle` do Theme, e o ponto lê as mesmas regras do núcleo que a simulação (`Movement.can_grapple` e `Movement.in_reach`) e o mesmo segundo raio da quina, então ele nunca promete um gancho que a regra recusa. No `--watch` de um replay, a câmera fica com o pitch em 0, e o ponto mostra a mira nivelada, não a gravada; o replay em si toca o pitch gravado.
- **O modo:** o HUD diz "No gancho" ("Grappling" em inglês) durante a puxada, pela chave `HUD_MODE_GRAPPLE`. Com o cabo voando, o modo ainda é o de antes.
- **A recarga:** uma linha acima da do dash, com um anel igual ao dele, de 24 × 24 px e 4 px de espessura (a classe `GrappleCooldownArc` do Theme, com os valores da `DashCooldownArc`), e o texto "Gancho 5,9 s" ("Grapple 5.9 s"), em décimos arredondados para cima, pela chave `HUD_GRAPPLE_COOLDOWN`. O anel começa cheio na soltura e esvazia no sentido horário a partir do topo, em 6 s. Com o gancho livre, os dois somem, e a linha guarda a altura. Tudo se calcula do `grapple_end_tick` e do tick, sem timer (F-051 §3.4).
- **O cabo:** uma linha de 3 cm de espessura, opaca, sem luz, no tom neutro do próprio lutador, do ombro exibido (1,6 m acima dos pés) até a ponta. Nos 100 ms de voo, a ponta vai do ombro ao ponto, contando os ticks do netfox; na puxada, fica no ponto; na soltura, o cabo some. Toca uma vez por chave, pelo `grapple_fired_tick` (DEC-0031 §6).
- **A puxada:** o rastro curto da corrida na parede, a mesma caixa translúcida a 40 %, do ponto em que o corpo estava há 200 ms até ele, enquanto o modo é o gancho. Some em 200 ms depois da soltura. Toca uma vez por chave, pelo tick em que a puxada começou.
- **Nenhum ativo novo** entra: o anel, o ponto, a linha e a caixa são formas do Godot (DEC-0029). O som do cabo espera a Q-32.
- **As peças da arena:** a `TorreA`, a `TorreB` e o `Pilar10m` usam o cinza-azulado das peças altas, que as separa dos blocos ("A cara da arena"; TASK-10.12; `movimento.md`, "Métricas de nível").

### A cabeça do outro na tela (TASK-10.7)

Leituras v0 do Claude, que o Arthur julga jogando (DEC-0017; F-152). O sinal nasce com a regra (F-139).

- **O escorregão:** o rastro curto do dash, da parede e da puxada, a mesma caixa translúcida a 40 %, acompanha quem escorrega de uma cabeça, do ponto em que o corpo estava há 200 ms até ele. Some em 200 ms depois de ele sair. Toca uma vez por pouso, pelo tick em que o contato com a cabeça começou (DEC-0031 §6). Ele lê como "o jogo me empurrou", e não como um bug.
- **O modo:** o HUD diz "No ar" em cima de uma cabeça, porque para as regras é ar.
- **O boneco:** o segundo lutador do Sozinho, parado no `SpawnB` (com o `--dummy=lights`, no meio do par de 4 m entre o `Block3m` e a `ParedeLonga`; `partida.md`, "O boneco que encadeia leves"), usa o tom do outro lutador, o mais escuro, como um adversário.
- **A borda:** as quatro paredes de 50 m não fazem sombra (`movimento.md`, "Métricas de nível"); a cor delas está em "A cara da arena" (TASK-10.12).
- **A tampa da arena:** a placa sobre a borda, a 50 m, é invisível: não tem malha, então ninguém a vê e ela não faz sombra. Só o corpo do lutador a sente, quando a cabeça bate nela (DEC-0049 §1; F-170; `movimento.md`, "Métricas de nível": "A tampa da arena").
- **Nenhum ativo novo** entra (DEC-0029).

### A cara da arena (TASK-10.12)

A cara "Dia claro", escolhida pelo Arthur na vitrine "A cara da arena" (F-158), no ajuste v0 do Claude: o sol um pouco mais quente, a luz do céu mais fraca, as peças num concreto neutro e a cápsula de quem joga em 0,86, para estourar menos (DEC-0017). Nenhum ativo novo: o céu procedural, a luz, a neblina e as cores dos materiais do próprio Godot (F-157; DEC-0029). O cenário fica em tons médios e pouco saturados, atrás dos sinais do combate (DEC-0031; "A paleta"). As cores são `Color` do Godot, de 0 a 1.

| O quê | Valor | Nota |
|---|---|---|
| Fundo | o céu procedural | Antes, uma cor chapada |
| Céu, topo | (0,12, 0,32, 0,72) | Azul de dia claro |
| Céu, horizonte | (0,62, 0,74, 0,88) | |
| Chão do céu, fundo | (0,14, 0,14, 0,15) | Neutro, para a luz de baixo não azular as sombras |
| Chão do céu, horizonte | (0,45, 0,47, 0,50) | |
| Disco do sol, ângulo máximo | 25° | |
| Luz ambiente | do céu, energia 0,4 | O céu pinta as sombras de azul; mais forte, a arena inteira azula |
| Tonemapping | Filmic, exposição 0,9 | Comprime as luzes fortes antes da tela; com 1,0, a cápsula estourava |
| Neblina | ligada, cor (0,66, 0,74, 0,86), densidade 0,0015, efeito no céu 0,15 | Leve: só dá profundidade à borda |
| Ajustes de cor | saturação 1,05, contraste 1,08 | |
| Sol | 50° de altura, 30° de giro (`rotation_degrees` = (−50, 30, 0)), cor (1,0, 0,95, 0,86), energia 1,5, com sombra | Branco um pouco quente |
| Chão | (0,18, 0,18, 0,19) | Asfalto neutro, mais escuro que tudo, menos o outro lutador |
| Peças: blocos, plataformas, rampa, paredes, corredor, patamar e a régua do dash | (0,56, 0,54, 0,50) | Concreto neutro, um pouco quente |
| Torres e pilar | (0,32, 0,36, 0,44) | Cinza-azulado: as peças altas se separam dos blocos |
| Borda | (0,13, 0,15, 0,19), sem sombra | Uma moldura escura, que não toma o quadro |
| Quem joga | (0,86, 0,86, 0,84) | Mais claro que toda superfície da arena (F-156 §3) |
| O outro, e o boneco | (0,11, 0,11, 0,13) | Mais escuro que toda superfície da arena |

- **O céu quase não aparece:** a borda de 50 m o esconde de quase todo ponto da arena. Ele ainda conta, porque é ele que pinta a luz ambiente.
- **Os 60 fps em 1080p** no PC do Arthur seguem valendo, medidos com o `tools/measure_fps.sh` (DEC-0002).

### A tela de opções (TASK-10.9)

A tela que a DEC-0031 §8 promete a quem joga, com as escolhas do Arthur (F-161) e as leituras v0 do Claude (DEC-0017). Vitrine "A tela de opções".

- **Onde abre:** com o Esc, no Sozinho e online, onde quem joga tem tela; por cima do jogo e do HUD. O Esc ou o botão "Fechar (Esc)" fecham.
- **Aberta:** o jogo não pausa; o lutador de quem joga fica parado, porque as teclas vão para a tela; o mouse aparece. Fechada, o mouse volta para a câmera (F-161).
- **O layout:** o título "Opções" e três grupos, nesta ordem. Teclas: "Andar para a frente", "Andar para trás", "Andar para a esquerda", "Andar para a direita", "Pular", "Dash", "Gancho" e, desde a TASK-12.1, "Golpe leve", desde a TASK-12.2, "Guarda", desde a TASK-12.3, "Golpe carregado", no E, e "Parry", no F (F-191 §2), e desde a TASK-12.4, "Quebra de guarda", no botão do meio (F-207), cada uma com o rótulo da sua tecla. A finta não tem linha: ela segue a tecla da "Guarda" (`combate.md`, "As teclas"). Mouse: "Sensibilidade". Interface: "Escala" e, desde a TASK-12.2, "Tremor da câmera", ligado por padrão, que desliga o tremor do impacto (`combate.md`, "O hitstop e o tremor"). Embaixo, "Voltar ao padrão" e "Fechar (Esc)".
- **O rótulo da tecla:** o da tecla física no teclado ativo (`DisplayServer.keyboard_get_label_from_physical`): o lugar do W mostra "Z" num teclado francês. Os botões do mouse aparecem como "Mouse 3" (o do meio), "Mouse 4" e "Mouse 5" (os laterais); o esquerdo, o padrão do golpe leve, como "Mouse esquerdo".
- **Remapear:** clicar numa tecla mostra "Aperte a nova tecla para <ação>. O Esc cancela."; a próxima tecla, ou o botão do meio ou um lateral do mouse, toma o lugar. O esquerdo do mouse só vale para o "Golpe leve", que o tem de padrão (F-175 §2), e o direito só para a "Guarda", que o tem de padrão (F-182 §2; DEC-0054). Uma tecla que já é de outra ação não troca, e a tela diz "<tecla> já é de <ação>. Escolha outra tecla ou troque <ação> primeiro."
- **A sensibilidade:** de 0,02 a 0,20 grau por pixel, de 0,005 em 0,005, com o padrão 0,06 (`movimento.md`, "Câmera"); ao lado, "Uma volta inteira com uns N cm de mouse, a 800 DPI", com N = 360 ÷ sensibilidade ÷ 800 × 2,54, arredondado.
- **A escala:** de 0,8 a 1,5, de 0,1 em 0,1, com o padrão 1,0, pelo `content_scale_factor` (DEC-0031 §8). Multiplica a barra, os textos, as recargas e a mira; a mira segue no centro da tela com a câmera livre.
- **Vale na hora e fica salvo:** toda mudança aplica e grava no `user://options.cfg`. Uma entrada ruim volta ao padrão, com um aviso no log; "Voltar ao padrão" restaura tudo.
- **O visual:** o Theme único e as chaves do `GameText`, em pt-BR e en (DEC-0031 §8). Nenhum ativo novo (DEC-0029).
- **Detalhes do implementer** (TASK-10.9, leituras v0): a escala mostra o valor ao lado ("1,2"); arrastando a escala, ela vale ao soltar o mouse, para o controle não fugir de baixo dele, e um clique ou as setas valem na hora; um valor do arquivo entre dois passos vai para o passo mais perto, sem aviso; o painel reusa o preto a 55 % e a margem de 24 px do HUD, os controles têm 300 px de largura, e os botões e os controles usam o visual padrão do Godot. Os textos em inglês estão no `ui/translations/en.po`; "Dash", "Mouse", "Interface", "Mouse {n}" e, desde a TASK-12.3, "Parry" são iguais nas duas línguas (`GameText.SAME_IN_BOTH`). Os testes que usavam o E e o F como "teclas livres" passaram a usar o G e o T.
- **Fora da tela:** o `--watch` de um replay não tem a tela de opções.

## Em aberto

- O roxo da arma de longe sob deuteranopia; o som lido com fone, que o Arthur ouve no critério 6 da TASK-12.6 ("O som na tela"); a pose com o boneco (F-063 §3), na filha do manequim (TASK-12.9), depois de as regras estarem jogáveis (DEC-0050).
- A Q-21 e a Q-25 fecharam no desenho do duelo (`combate.md`, "O parry" e "A quebra de guarda e o tech").
- Q-09: o jitter da entrega, que a sonda viu e o simulador do netfox não tem (F-061 §3).
- Q-13: a explicação da acrobacia no mundo do jogo, para a fase 1.
