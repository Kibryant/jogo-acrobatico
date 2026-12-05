---
id: DEC-0060
titulo: A conferência que não trava — o exemplo prático junto da pergunta e a resposta explicada quando ela não bate; a DEC-0043 muda só nisso
data: 2026-12-05
status: aceita
decidido_por: Arthur (F-223 §2)
fontes: [F-020, F-198, F-199, F-201, F-208, F-218, F-223]
substitui: DEC-0043, só o §3 (explicar de outro jeito até a resposta bater)
substituida_por:
---

# DEC-0060 — A conferência que não trava: o exemplo prático junto da pergunta e a resposta explicada quando ela não bate; a DEC-0043 muda só nisso

## Contexto

A DEC-0043 fez da conferência uma pergunta aberta, respondida com as palavras do Arthur, antes de uma decisão que depende da explicação. O §3 dela mandava, quando a resposta não batesse, explicar de outro jeito, nomeando a ideia que atrapalhou, antes da decisão (F-038). Na prática, a sessão esperava a conferência bater:

- **Na sessão 22,** a conferência sobre a convergência errou três vezes e foi adiada para o teste jogando (F-198; F-199; F-201).
- **Na sessão 24,** uma conferência que a vitrine já respondia foi "uma pergunta meio besta" (F-218).
- **Na sessão 25,** a conferência sobre o corredor saiu sem exemplo, e o Arthur pediu de novo o que já tinha pedido na F-208: "Me deu um exemplo para ver como ficaria na prática. Lembra dos exemplos, de dar sempre um exemplo com pergunta" (F-223 §1). Com o exemplo, a pergunta seguinte continuou "bem abstrata [...] bem no campo das ideias". Ele pediu a resposta e que a conferência nunca segurasse a task: "Se eu acertar, você fala, oh, parabéns, não sei o que. Errou, você me explica e é isso, tá ligado? Pra gente não ficar preso nisso" (F-223 §2).

A conferência existe para o Arthur nunca decidir no escuro (F-020 §2), e ela confere a explicação do Claude, não o Arthur (DEC-0043, "Contexto").

## Opções consideradas

1. **A conferência que não trava:** a pergunta aberta continua no fim da mensagem, com um exemplo prático logo antes. A decisão e o trabalho seguem sem esperar. Acertou, o Claude diz; errou ou não entendeu, o Claude explica a resposta e segue. A escolhida.
2. **Manter o §3 da DEC-0043:** explicar de outro jeito até bater, antes da decisão. Protege mais contra decidir no escuro, mas segura a sessão e cansa (F-223 §2).
3. **Tirar a conferência:** é o mais leve, mas perde o retrato do que ele entendeu, que ele mesmo pediu (F-020 §2).

## Decisão

Decidida pelo Arthur em 05/12/2026: "Inclusive isso daqui pra frente. Não trava nisso não" (F-223 §2).

1. **O exemplo vem junto da pergunta.** Toda conferência traz, na mesma mensagem e logo antes dela, um exemplo prático: dois casos do jogo lado a lado, com os números que ele vai sentir, e uma linha do mundo dele (F-223 §1; F-208). Quando há vitrine, o exemplo aponta o controle que mostra os dois casos.
2. **A conferência não trava.** Ela continua aberta, no fim da mensagem, com as palavras dele (DEC-0043 §1 e §2). A decisão e o trabalho seguem sem esperar a resposta.
3. **Acertou, o Claude diz. Errou, não entendeu ou não respondeu, o Claude explica a resposta,** em termos concretos, e segue. A mesma conferência não volta. Este item substitui o §3 da DEC-0043.

O resto da DEC-0043 continua valendo: uma pergunta só, sem opções, sobre uma ideia nova da qual uma decisão depende; e as perguntas de decisão com opções, cada uma com a recomendação do Claude, no máximo três por vez, contando a de conferência.

## Consequências

- **A DEC-0043** ganha o aviso de substituição parcial no topo e continua valendo no resto.
- **O `AGENTS.md`** ("Explain in Arthur's world") troca "if it misses, explain another way, naming the wrong idea (F-038)" pela regra nova.
- **A memória do Claude** ("uma ideia antes da conferência") registra o exemplo dos dois casos e a conferência que não trava.
- **O risco aceito** é decidir sem ter entendido. A explicação da resposta chega na mesma rodada, e o teste jogando julga o que ficou (DEC-0017).

## Revisitar se

- Uma decisão tomada com a ideia mal entendida voltar como retrabalho.
- A conferência virar formalidade que ele pula. Aí ela pode ficar só para os conceitos novos de arquitetura, como a DEC-0043 já previa.
