# Relatório: o que existe no Taldo Survival (v1.2) e como dar mais vida

_11 de dez. de 2026. Para analisar: marque `[x]` no que aprova, risque o que não quer e escreva do lado o que mudaria. Nada daqui entra no `ROADMAP.md` antes de você aprovar._

Fontes: leitura do código, uma partida do robô (`DIAS=30 SEMENTE=3`) e uma segunda opinião do ChatGPT sobre este relatório (as ideias dele aproveitadas estão marcadas com _(ChatGPT)_).

## 1. O que tem no jogo hoje

**Sobrevivência**
- Fome, energia e vida. A fome zera em ~8 min; com fome em 0, a vida cai; bem alimentado, a vida volta sozinha.
- Relógio: 2 min de jogo por segundo real. Escurece à noite. Dorme a partir das 18:00, cochila de dia com energia abaixo de 20, desmaia às 2:00.
- Morrer: acorda na cama no dia seguinte e deixa uma lápide com o que carregava.
- Salva ao dormir. Tela inicial, pausa e configurações.

**Conteúdo**

| Tipo | Quantos | Quais |
|---|---|---|
| Recursos | 6 | madeira, pedra, minério, gosma, barra de ferro, tábua |
| Conhecimentos (Escola) | 8 | mesa, machado, picareta, foice, carroça, espada, fornalha, serraria |
| Ferramentas | 5 | machado, picareta, foice, carroça, espada (todas de pedra) |
| Construções (tecla B) | 5 | mesa, fornalha, serraria, casa, baú |
| Serviços no quadro | 8 | 3 encomendas, capinar, 3 entregas, limpar praga |
| Comidas | 2 | pão ($5) e marmita ($15), comidas na hora |
| Inimigos | 1 + 1 chefe | slime e Raiz Antiga |
| Empresas | 1 | serraria, com 3 melhorias (fornecedor, galpão, segunda serra) |
| Moradia | — | aluguel que sobe, casa de $3000, baú, cama boa |
| Personagens | 0 | só o funcionário, parado na serraria |
| Som | 0 | nenhum arquivo de áudio no projeto |

**Mapa**
- Cidade: loja, escola, quadro, imobiliária e cama.
- Perto da cidade: só 4 árvores e 3 pedras.
- Floresta a leste: um único ponto onde nascem slimes.
- Colinas a oeste, atrás da Raiz Antiga: 5 veios de minério, cercadas de penhascos.
- Caixas de correio longe (sítio do leste, casa do sul, vila do norte): só a caixa existe; o caminho e o destino são grama vazia.

## 2. Partida do robô (semente 3, 30 dias)

| Marco | Dia |
|---|---|
| Ferramentas básicas | 1 a 3 |
| Vence a Raiz Antiga (1ª tentativa) | 4 |
| Serraria com funcionário | 7 |
| Compra a casa | 13 |
| Termina de construir a casa | 19 (6 dias parado juntando material) |
| Compra todas as melhorias | 19 a 22 |
| Dinheiro no dia 30 | **$7.663**, ganhando ~$800/dia sem onde gastar |

Nenhuma morte, 49 slimes derrotados, mochila nunca encheu, ~2 cochilos por dia.

## 3. Onde o jogo fica sem vida

1. **Mundo estático:** ninguém andando, nenhum animal, nenhum som. A cidade parece cenário.
2. **Explorar não compensa:** entre a cidade e as caixas de correio não há nada para achar. O único motivo para sair é o minério.
3. **Todo dia é igual:** sem clima, eventos ou surpresas; só o sorteio do quadro muda.
4. **Combate raso:** só o slime, e o chefe cai na primeira tentativa.
5. **Sem fim de jogo:** depois do dia 22 o dinheiro só acumula.
6. **Comida é só comprar e comer na hora.**
7. **Falta pressão:** o robô nunca morre e a mochila nunca enche. Isso se resolve com lugares mais perigosos e longe, não com mais punição.

## 4. Caminhos para dar mais vida

Do que mais muda a sensação para o que menos. Tamanho: P = uma sessão, M = duas ou três, G = quatro ou mais.

### A. Som e reação · M
É a v1.1 da proposta (`PROXIMOS_PASSOS.md`), que foi pulada.
- [ ] Efeitos: golpe, coleta, moeda, passos, dano, slime, menus, dormir
- [ ] Música de dia, de noite e do chefe, com troca suave
- [ ] Volume separado em música e efeitos
- [ ] "+2 Madeira" subindo, árvore balançando, tela tremendo ao levar dano

### B. Mundo habitado · M
- [ ] 4 moradores com função, horário e casa, com fala curta ao apertar F _(ChatGPT)_:
  - [ ] **Ferreiro:** compra minério, vende equipamento (liga com a v1.4)
  - [ ] **Fazendeiro:** sementes e entregas (liga com a v1.3)
  - [ ] **Mercador:** itens que mudam e preços variáveis
  - [ ] **Ancião:** dá os objetivos principais e libera áreas
- [ ] Pedidos com nome ("o ferreiro precisa de 5 tábuas") no lugar de parte das encomendas anônimas
- [ ] Bichos de ambiente que fogem quando você chega: pássaros, coelhos, vaga-lumes à noite
- [ ] Lojista e professor atrás do balcão

### C. Lugares para descobrir · M a G
Regra: toda região nova precisa de pelo menos **3 motivos** para ser visitada _(ChatGPT)_.
- [ ] Sítio do leste de verdade: plantação, pedidos, recursos
- [ ] Vila do norte com 2 ou 3 casas: moradores, comércio, pedidos
- [ ] Ruína com baú escondido
- [ ] Frutas e cogumelos coletáveis pelo caminho
- [ ] Pedra rara que só aparece às vezes
- [ ] Caverna pequena que antecipa a mina

### D. Variedade diária · P a M
- [ ] Clima: chuva gasta mais energia e faz crescer mato (mais serviço de capinar)
- [ ] Eventos sorteados de manhã: ataque de slimes à cidade, mercador viajante com item único
- [ ] Feira em dia fixo da semana, com preço dobrado de um recurso _(ChatGPT: calendário em vez de sorteio)_
- [ ] Preço da loja oscilando um pouco (motivo para guardar no baú e vender depois)

### E. Plantar e cozinhar · G
É a v1.3 da proposta. Comida vira item, horta, fogueira, cozinha.
- [ ] Aprovar a v1.3 como está em `PROXIMOS_PASSOS.md`

### F. Mina, Guardião e equipamento de ferro · G
É a v1.4. Combate de verdade, mais inimigos, uso para a barra de ferro.
- [ ] Aprovar a v1.4 como está em `PROXIMOS_PASSOS.md`

### G. Metas e registro · P
- [ ] Lista de conquistas ("ganhe $1000 num dia", "derrote 50 slimes", "tenha 2 empresas")
- [ ] Diário de coleções: recursos, criaturas, regiões e itens raros encontrados _(ChatGPT)_

### H. Depois, para o fim do jogo
- [ ] Reputação com a cidade: sobe com serviços e pedidos, libera serviços, descontos e áreas _(ChatGPT)_

## 5. O que ficou de fora

- **Habilidades que sobem com o uso** _(ChatGPT)_: mais uma camada de números num jogo que ainda precisa de conteúdo.
- **Desmaio mais punitivo** _(ChatGPT)_: o problema é falta de pressão, não de punição (seção 3, item 7).
- Sugestões do ChatGPT que **já existem**: serraria automática com estoque e compra de madeira, limite da mochila, esquiva, cama boa, chefe com ataques avisados.

## 6. Recomendação

1. **Fechar a v1.2:** você conferir jogando os menus da serraria, a imobiliária, o baú e o painel Q.
2. **Vida:** A (som) + B (moradores). O jogo continua igual, mas deixa de parecer vazio.
3. **D (variedade diária):** barato e quebra a rotina.
4. **Jogabilidade:** C, E e F, que dão motivo para sair da cidade e destino para o dinheiro.
5. G entra junto de qualquer uma, por ser pequena.

## 7. Decisões que são suas

1. Qual a ordem? (sugestão acima)
2. Quantos moradores no começo: os 4 com função, ou menos?
3. Eventos: sorteados, em dia fixo, ou os dois?
4. As decisões que continuam abertas em `PROXIMOS_PASSOS.md`, seção 8 (horta, vitória, funcionário, morte na mina, estilo da música).
