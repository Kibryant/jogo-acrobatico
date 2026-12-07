---
id: F-225
titulo: "A pesquisa verificada dos pacotes de som CC0 para a TASK-12.6: Kenney, StarNinjas e Still North Media (sessão 25, 05/12/2026)"
recebido_em: 2026-12-05
como: "Pesquisa de dois agentes na sessão 25: um buscou e escolheu três pacotes, outro abriu cada página e cada licença e conferiu as frases palavra por palavra. Escrita pelo agente a partir do resultado verificado."
status: vigente
substituida_por:
---

# A pesquisa verificada dos pacotes de som CC0 para a TASK-12.6

> **Contexto.** A regra é a DEC-0029: só entram licenças que permitem redistribuir e modificar os arquivos crus, porque o repositório é público. Os dez sons procurados são: golpe leve, golpe carregado (longo), choque de parry, golpe no corpo, agarrão que quebra a guarda, batida de bloqueio, finta, escape do tech, atordoamento (stun) e nocaute (KO). O Arthur escolheu StarNinjas + Kenney (F-224). Este documento guarda o que a pesquisa achou e o que a verificação corrigiu.

## 1. Kenney Impact Sounds e Kenney RPG Audio

- **Autor:** Kenney (Kenney Vleugels).
- **Páginas:** https://kenney.nl/assets/impact-sounds e, do mesmo autor, https://kenney.nl/assets/rpg-audio. O zip do RPG Audio também está espelhado em https://opengameart.org/content/50-rpg-sound-effects.
- **Licença como o verificador viu:** CC0 1.0 Universal. Ela aparece em quatro lugares: nas páginas dos pacotes ("CC0 License", ligada ao termo zero/1.0), em kenney.nl/support, no License.txt dentro de cada zip e na página do espelho no OGA ("License(s): CC0").
- **Frase da licença (kenney.nl/support, como vista):**
  > "Yes, all game assets on the asset pages are public domain licensed (CC0). You’re free to use them, even in commercial projects. For full details, see the included license file or visit the asset page."
- **Atribuição (kenney.nl/support):**
  > "Attribution is not required. If you want to support us mention "Kenney" or use one of the badges. Refrain from using the 'Kenney' logo seen on top of the page separately."
- **License.txt do zip do Impact Sounds (o verificador baixou o zip):**
  > "Impact Sounds (1.0) Created/distributed by Kenney (www.kenney.nl) Creation date: 19-12-2019 ... License: (Creative Commons Zero, CC0) http://creativecommons.org/publicdomain/zero/1.0/ This content is free to use in personal, educational and commercial projects. Support us by crediting Kenney or www.kenney.nl (this is not mandatory)"
- **license.txt do zip do RPG Audio no OGA (RPGsounds_Kenney.zip):**
  > "License (CC0) http://creativecommons.org/publicdomain/zero/1.0/ You may use these graphics in personal and commercial projects. Credit (Kenney or www.kenney.nl) would be nice but is not mandatory."
- **Termo CC0 lido pelo verificador:**
  > "You can copy, modify, distribute and perform the work, even for commercial purposes, all without asking permission."
- **Formatos:** OGG Vorbis. O Impact Sounds é estéreo a 44,1 kHz. O RPG Audio é estéreo a 48 kHz. Os dois precisam de conversão para mono, como os outros pacotes.
- **Arquivos e tamanho:** o Impact Sounds tem 130 assets, lançado em 19/12/2019. O zip tem 800.850 bytes e traz 130 OGG em `Audio/`, mais License.txt, Kenney.url e Patreon.url. O RPG Audio tem 51 OGG (não 50). O zip do espelho no OGA tem 690.952 bytes. O zip oficial do kenney.nl tem 964.837 bytes, com os mesmos 51 sons, mais Preview.ogg e a sua própria License.txt. As páginas do kenney.nl não dizem formato nem tamanho do zip. Esses dados vêm só do zip.
- **Onde baixar:** o zip do Impact Sounds baixa sem navegador. O fluxo da própria página é um GET em https://kenney.nl/download-link/<data-download-id>, que devolve uma URL assinada.
- **Quais arquivos servem a quais sons (nomes reais, em camelCase):**
  - Golpe no corpo: `Audio/impactPunch_medium_000..004.ogg`.
  - Agarrão que quebra a guarda e nocaute: `Audio/impactPunch_heavy_000..004.ogg`. A pesquisa propôs o `heavy_000` mais grave para o nocaute.
  - Batida de bloqueio: `impactSoft_heavy_*`, `impactSoft_medium_*` e `impactPlate_light/medium/heavy_*` existem. Foram escolhidos só pelo nome.
  - Atordoamento: `impactBell_heavy_000..004` existe (o 000 tem 1,48 s). Fica para audição.
  - Finta: do RPG Audio, `drawKnife1-3`, `knifeSlice`, `knifeSlice2`, `metalClick` e `metalLatch`.
  - Escape do tech: `cloth1-4`, `clothBelt`, `clothBelt2` e `beltHandle1-2`.
  - Agarrão (pegada): `handleSmallLeather` e `handleSmallLeather2`.
  - Também existem no Impact Sounds: `impactMetal_light/medium/heavy_*`, `impactGeneric_light_*`, `impactWood_*` e `footstep_*` (carpet, concrete, grass, snow, wood).
- **Durações (lidas nos cabeçalhos Ogg):** heavy de 0,46 a 0,65 s. Medium de 0,40 a 0,54 s.
- **Lacunas:** nenhum whoosh nem golpe de espada. Sem som de carga, sem clang. Ver o §2 para as espadas.
- **Correções do verificador à pesquisa:**
  1. Os nomes `impact_punch_*` eram renomeações de uma compilação de terceiros. Cite os nomes oficiais no CREDITS.md e pegue os arquivos do kenney.nl, não da compilação.
  2. O medium dura 0,40 a 0,54 s, não 0,35 a 0,44 s como a pesquisa disse.
  3. O zip do espelho do RPG Audio traz também 51 arquivos `.ogg.sfk` (arquivos de pico do Sound Forge). Eles não podem ser commitados. O zip oficial do kenney.nl não tem esses arquivos, e é o preferido.
  4. Os palpites por nome (impactBell, impactSoft, impactPlate) agora estão confirmados como existentes.
  5. As medidas de volume (pico e RMS) não foram refeitas.
- **Resultado:** verificado. Licença, redistribuição e arquivos conferem.

## 2. StarNinjas, 20 Sword Sound Effects (Attacks and Clashes)

- **Autor:** StarNinjas, que é também quem enviou.
- **Página:** https://opengameart.org/content/20-sword-sound-effects-attacks-and-clashes
- **Licença como o verificador viu:** CC0 1.0 Universal. É a única licença da página. A afirmação de um resumo de busca, de que o pacote não era CC0, está errada. Nenhum comentário contesta a licença. O único comentário de moderador (MedicineStorm, 17/02/2021) trata de o primeiro envio ser um arquivo de prévia, corrigido no mesmo dia.
- **Frases da página (HTML cru, como vistas):**
  > License(s): CC0 [com o link http://creativecommons.org/publicdomain/zero/1.0/]
  >
  > "Copyright/Attribution Notice: Credit is appreciated, thanks! (Just put a link to my OGA profile) I'd also appreciate if you could show me the projects you use these in!"
  >
  > "There are ten sword attacks and ten sword clashes (these can also be used for a shield block) in this pack. I created these by moving two knives against each other, then editing them a bit in Audacity."
- **Formatos:** OGG Vorbis, estéreo, 44,1 kHz. Precisa de conversão para WAV mono para o barramento de leitura (DEC-0031 §4).
- **Arquivos e tamanho:** 20 arquivos em dois zips, cerca de 294 KB no total.
  - `sword_-_starninjas.zip`: 149.512 bytes, 10 arquivos `sword.1..10.ogg` dentro da pasta `sword - StarNinjas/`. Seis são de 17/02/2021. Quatro (sword.7, .8, .9, .10) são de 22/02/2021.
  - `sword_clash_-_starninjas.zip`: 144.575 bytes, 10 arquivos `sword_clash.1..10.ogg` na raiz do zip, de 06/03/2021.
- **URLs reais de download:** https://opengameart.org/sites/default/files/sword_-_starninjas_1.zip e https://opengameart.org/sites/default/files/sword_clash_-_starninjas_0.zip
- **Quais arquivos servem a quais sons (só pela duração, ninguém ouviu os arquivos):**
  - Golpe leve: `sword.3` (0,62 s), `sword.4` (0,58 s) e `sword.6` (0,54 s, o mais curto).
  - Golpe carregado (longo): `sword.9` (1,38 s) ou `sword.10` (1,14 s). Precisa de uma subida de tom ou de um fade-in feito por nós.
  - Choque de parry: `sword_clash.1` a `.10` (0,66 a 1,32 s). O `.6` (1,32 s) e o `.7` (1,17 s) são os mais longos e fortes.
  - Bloqueio: o autor diz que os clashes servem de bloqueio de escudo, mas são metálicos, não um baque.
  - Finta: `sword.6` ou `sword_clash.5`, cortados bem curtos.
- **Lacunas:** sem golpe no corpo, baque, agarrão, tech, stun nem KO, e sem sons de movimento. São de 5 a 6 sons sem cobertura. Os arquivos têm só números, sem nomes de categoria, então quem implementa precisa ouvir os 20. As caudas chegam a 1,4 s e precisam de corte. Não há dados de volume.
- **Estilo:** uma só fonte, estilo coerente (faca contra faca: brilhante e um pouco fino, um "shing", não uma espada larga pesada).
- **Correções e pontos do verificador:**
  1. Nenhum dos dois zips tem arquivo de licença. A DEC-0029 §3 quer o arquivo de licença dentro da pasta do pacote, e o gate confere isso. Quem implementa precisa criar um (um texto com a URL da página, a linha CC0 como aparece e a data do download). Esse arquivo é nosso, não do autor.
  2. A data do campo da página (sábado, 6 de março de 2021, 13:26) é a da última atualização. O primeiro envio foi em 17/02/2021, segundo os comentários.
  3. O crédito é um pedido, não uma condição. A linha do CREDITS.md deve citar o perfil do autor no OGA mesmo assim (pedido da pesquisa).
  4. A licença se apoia na declaração do próprio autor do envio (gravado por ele com duas facas). É o caso normal no OGA.
  5. Todo o resto que a pesquisa disse confere com os zips baixados.
- **Resultado:** verificado. É o menor download e o caminho legal mais fácil dos três.

## 3. Still North Media, Medieval Sound Effects (Weapon Textures e Weapon Impacts)

- **Autores:** Ben Jaszczak e Brian Nelson (Still North Media). Enviado ao OGA por MedicineStorm, que é moderador do OGA.
- **Páginas:** https://opengameart.org/content/medieval-sound-effects-weapon-textures e https://opengameart.org/content/medieval-sound-effects-weapon-impacts
- **Licença como o verificador viu:** CC0 (campo de licença do OGA nas duas páginas, ligado a http://creativecommons.org/publicdomain/zero/1.0/). A etiqueta foi posta por um enviador terceiro, não pelos autores.
- **Frases das duas páginas do OGA (palavra por palavra):**
  > From StillNorthMedia site: "You may use any of our sounds freely, with no royalties, and no credit needs to be given (although it is always appreciated)."
  >
  > And from FreeFirearmsSFX, the project that prompted Still North Media's inception: "Our team holds CC0 NO RIGHTS RESERVED for this library. It may be used without royalty or credit (though we would love to hear how you've used our sounds) for any application, personal or professional. Have at it!"
- **Outros campos das páginas:** "Author: Ben Jaszczak & Brian Nelson (Submitted by MedicineStorm)", "Copyright/Attribution Notice: These sounds were created and recorded by Ben Jaszczak and Brian Nelson" e "Please note that OGA is not affiliated with this project."
- **Frase mais forte, achada pelo verificador (descrição do Kickstarter dos autores, snapshot de 28/12/2016 de kickstarter.com/projects/bjjaszcz/the-medieval-weapons-sound-effects-library/description):**
  > "On that note, our library will have a CC0 license, so you can use, share, download, upload...all completely free, with no royalties or need to give us credit!"
- **Formato:** WAV PCM, mono, 24 bits, 192 kHz (quatro arquivos amostrados). Vem em arquivos `.7z`, que precisam do 7-Zip.
- **Arquivos e tamanho:** cerca de 332 MB no total.
  - Textures: 89.924.031 e 86.084.389 bytes, 44 WAVs no total. A parte 1 tem 25 WAVs (por exemplo `Katana Swing.wav`, de 4.967.042 bytes e 8,62 s, `Katana Sheath Fast/Slow`, `Crossbow Shoot`, `English Longbow Draw` e `Scythian Recurve Shoot`).
  - Weapon Impacts: 82.085.493 e 73.817.773 bytes, 48 WAVs (29 + 19), de 2,18 a 12,96 MB cada.
- **Quais arquivos servem a quais sons:**
  - Choque de parry: os arquivos de arma contra arma, como `Axe Sabre Blade on Blade`, `Dagger Katana Blade on Blade`, `Sabre Norse Sword Blade on Blade` e `Seax Katana Blade on Blade`. Os quatro nomes existem.
  - Golpe leve: `Katana Swing.wav` (com cauda, um só golpe; precisa de corte). Existem seis golpes: Katana, Axe, Dagger, Sabre, Seax e Spear, um arquivo cada. Não há golpe de Norse Sword nem de maça.
  - Golpe carregado: um golpe lento, com o tom mexido por nós.
  - Finta: `Katana Sheath Fast.wav` cortado, ou uma batida Haft on Blade.
  - Escape do tech: uma batida de bainha ou de haste.
  - Opcionais para a futura tarefa do arco: `Crossbow Shoot.wav`, `English Longbow Draw.wav` e `Scythian Recurve Shoot.wav`.
- **Lacunas:** sem golpe no corpo, baque, agarrão, stun, KO nem sons de movimento. Apesar da etiqueta "armor armour", os arquivos não têm batidas em armadura.
- **Peso e volume (medidas da pesquisa, não refeitas):** é o mais pesado do repositório. As caudas vão de 4 a 8 s. O golpe tem pico de -4,9 dBFS e RMS de -30 dB. Os choques têm pico de -6,2 e -4,2 dBFS e RMS de -38 dB. A bainha tem pico de 0 dBFS. Cada escolha precisa de corte, reamostragem para 44,1 ou 48 kHz e ajuste de nível. Só as escolhas processadas (algumas centenas de KB cada) entrariam no repositório via LFS, e o CREDITS.md marcaria cada uma como modificada. Os arquivos de 300 MB nunca entram no repositório.
- **Correções e pontos do verificador:**
  1. A cadeia de licença é mais fraca que a dos outros dois. A pesquisa chamou a segunda frase de "declaração CC0 dos próprios autores". Mas no freefirearmsfx.com "this library" é a Free Firearm Sound Library, não a medieval.
  2. A frase do Still North que cobre a biblioteca medieval diz "use ... freely". Ela não nomeia licença e não fala de redistribuição nem de modificação. O rodapé da mesma página diz "Copyright 2017 Still North Media, LLC. All rights reserved."
  3. O que fecha a lacuna é a frase do Kickstarter, dos próprios autores e sobre esta biblioteca. Mas ela está no futuro ("will have") e só se lê pelo Archive.org, como o site dos autores.
  4. O verificador julga a redistribuição permitida com base nessa frase mais a etiqueta CC0 do OGA. Ele avisa que é uma prova mais fraca que um arquivo de licença no pacote.
  5. A linha do CREDITS.md deveria citar os snapshots do Kickstarter e do Still North, não só o OGA. O arquivo de licença que a DEC-0029 §3 exige na pasta do pacote teria de ser escrito por nós. Nenhum dos quatro arquivos traz licença ou readme. Os WAVs só têm um trecho bext com o nome do som.
  6. O "textures parte 2 não pôde ser listada" e o "81,6 MB" eram um download truncado (81.604.608 de 86.084.389 bytes), não um arquivo quebrado. Completo, ele passa no teste e lista 19 WAVs: Axe Swing, Dagger Draw Fast/Slow, Dagger Sheath Fast/Slow, Dagger Swing, Katana Draw Fast/Slow, Sabre Draw Fast/Slow, Sabre Sheath Fast/Slow, Sabre Swing (13,3 MB), Seax Draw Fast/Slow, Seax Sheath Fast/Slow, Seax Swing e Spear Swing.
  7. A segunda página do OGA se chama "Medieval sound effects - Weapon impacts". "Weapon on weapon" é só o nome do arquivo.
- **Resultado:** verificado, com a ressalva da cadeia de licença.

## 4. A combinação recomendada

- Nenhum pacote sozinho cobre os dez sons. Uma combinação de dois pacotes fecha.
- **Espadas, de uma só fonte:** StarNinjas (golpe leve, golpe carregado, choque de parry, finta). Ou Still North Media, para mais realismo, se o peso de 192 kHz for aceitável (choque e `Katana Swing`).
- **Corpo, do Kenney:** o Impact Sounds para golpe no corpo, agarrão, baque de bloqueio e KO. O RPG Audio para finta (`metalClick` ou `knifeSlice`), tech (`cloth`, `beltHandle`) e stun (um toque de sino). Para o stun, a pesquisa deu duas opções: `metal-ringing.wav` do RPG Sound Pack ou o `impactBell` do Kenney. As duas ficam para audição.
- Isso cobre 9 dos 10 sons. O único som feito por nós é a subida de tom do golpe carregado, uma rampa de pitch sobre o `sword.9` ou o `sword.10` do StarNinjas. Modificar CC0 é permitido.
- **Complementos, todos CC0 e verificados nas páginas:**
  - artisticdude, Swishes Sound Pack (13 swishes WAV, de 0,07 a 0,2 s, 44,1 kHz, estéreo, 24 bits, https://opengameart.org/content/swishes-sound-pack, pico de -0,1 dBFS em todos, RMS de -16 a -11 dB), para um whoosh leve mais limpo.
  - Independent.nu, Hits and Punches (37 golpes, enviado por qubodup, 7z de 1,7 MB com FLAC feito de MP3, https://opengameart.org/content/37-hitspunches), e qubodup, Punch (CC0, https://opengameart.org/content/punch), para variar o golpe no corpo.
- Os sons de movimento opcionais (pulo duplo, dash, wall run, grapple) não são cobertos por esses pacotes, salvo um possível whoosh de dash dos pacotes de swish. A saída da TASK-12.6 de abrir outra tarefa filha continua valendo.
- **Estilo:** Kenney (foley seco) com StarNinjas (facas brilhantes) forma um par crível, mas não idêntico. O barramento de leitura e um ajuste manual de volume escondem a maior parte da diferença.
- **Caminho de menor risco para o repositório:** StarNinjas (0,3 MB) mais Kenney (já uma fonte verificada pela DEC-0029). O Arthur ouve cerca de 40 arquivos.
- A ação pendente da pesquisa era baixar o zip do Impact Sounds e conferir a lista e a licença. A verificação já fez isso: o zip tem 130 OGG e um License.txt CC0 (§1).

## 5. O que ficou de fora e por quê

- **Sonniss GDC bundles, Zapsplat, Mixkit, Pixabay e Fab Standard:** excluídos pela DEC-0029 (EULA ou sem redistribuição avulsa).
- **untamedpixels, 150 Combat Sound Effects (OGA node/195932, CC0 com LICENSES.txt):** uma compilação de um enviador com cerca de um mês. Os 23 arquivos corpo a corpo são socos do Kenney, bips retrô e saques de faca, sem golpe de espada nem clang. Tem 38 MB. Pegue as fontes originais que ela cita (Kenney, Kronbits e lentikula).
- **3 Melee Sounds (remaxim, CC0, 3 arquivos, 247 KB):** pequeno demais, e o autor avisa que tem ar demais.
- **artisticdude, RPG Sound Pack (CC0, 95 WAV) e Battle Sound Effects (oferece CC-BY 3.0, CC-BY-SA, GPL e CC0 na mesma página):** só 3 golpes e 5 saques de lâmina servem. Do primeiro, ficar só com `metal-ringing.wav` e `swing.wav`.
- **rubberduck, 100 CC0 SFX e 100 CC0 Metal and Wood SFX (CC0, gravados num celular Android):** qualidade irregular.
- **SFXMint (sfxmint.com, CC0 1.0 em todos os sons):** a página About diz que todo som é gerado por IA (Stability AI) ou procedural, com downloads limitados a 3 por dia. Uma dedicação CC0 sobre saída de IA tem origem fraca. Não recomendado. Fica só como último recurso para um stun ou KO.
- **muted.io, Metallic Blades (a página diz CC0, 21 gravações, 96 kHz, 24 bits):** a entrega é por um download no Ko-fi, sem lista de arquivos. A frase de licença e os arquivos não puderam ser verificados.
- **itch.io (Hove Audio, rawAmbience, Ad-Sounds, Kajiya, Elixir Sound Lab, Cyberwave Orchestra, Marcos-L Sword Fight Elements, Levi VB Blade Swings and Hits):** os pacotes de combate achados são pagos, pague-quanto-quiser sem declaração CC0, ou têm restrições de uso (o último proíbe treino de IA e reivindicar autoria). Nenhum mostra CC0.
- **Freesound:** nenhum pacote CC0 achado, só sons avulsos com licença por arquivo (com CC BY-NC no meio). Caro demais para checar um a um por dez sons.
