# Próximos passos: proposta de roadmap depois da v1.0

_Proposta de 7 de dez. de 2026, para analisar. Nada daqui entra no `ROADMAP.md` antes de você aprovar._

Marque o que aprova, risque o que não quer e escreva do lado o que mudaria. Depois eu passo para o `ROADMAP.md` só o que ficar.

## 1. Onde o jogo está

O que existe e funciona hoje, do começo ao meio do jogo:

| Fase | Dias (robô) | O que o jogador faz |
|---|---|---|
| Começo | 1 a 3 | Coleta madeira e pedra, vende, compra comida, aprende mesa, machado e picareta |
| Serviços | 3 a 6 | Quadro de serviços (capinar, encomendas, entregas, praga), carroça, espada |
| Raiz Antiga | ~3 | Vence o chefe, abre as colinas e o minério |
| Primeira empresa | 6 a 7 | Fornalha, serraria e funcionário |
| Casa própria | 14 a 16 | Junta $3000 e constrói a casa, fugindo do aluguel que sobe |
| **Depois da casa** | **16 em diante** | **Nada novo.** O robô só junta dinheiro: $5.280 no dia 26, sem onde gastar |

Os buracos, do mais sério para o menos:

1. **Não há o que fazer depois da casa própria.** O dinheiro acumula sem destino. É por isso que o ritmo pareceu rápido: o jogo acaba cedo, não é que o começo esteja fácil.
2. **Sem som nenhum.** Nem efeito, nem música. O controle de volume nas configurações já existe, mas ainda não tem nada para tocar.
3. **Só uma empresa e um chefe.** A promessa do conceito ("ter empresas próprias e vencer na vida") ainda não tem fim nem meta.
4. **Comida é só comprar e comer na hora.** Não dá para levar comida numa viagem, plantar ou cozinhar.
5. **Técnico:** o `globals/status.gd` passou de 1.000 linhas. Cada sistema novo vai deixar ele mais difícil de mexer.

## 2. O que guia a proposta

- **Primeiro, dar destino ao dinheiro do meio do jogo.** Toda versão nova precisa criar algo em que valha gastar (melhorias, empresas, equipamento), não só mais coisa para coletar.
- **Uma versão = uma coisa que você sente jogando.** Cada uma termina jogável, testada pelo robô, com o que você precisa conferir anotado.
- **Arte junto, mas por último em cada versão.** Primeiro funciona com o desenho em código; depois você gera os sprites com os prompts que eu passo.
- **Tamanho:** P = uma sessão de trabalho, M = duas ou três, G = quatro ou mais.

## 3. Versões propostas

### v1.1 · Som e sensação · tamanho M

**Por quê:** é o que mais muda a impressão do jogo com menos trabalho. Hoje bater numa árvore é silencioso e sem reação.

- [ ] Efeitos sonoros: golpe, coletar madeira e pedra, moeda (vender e receber), passos, dano, slime, abrir e fechar menus, dormir
- [ ] Música: uma da cidade de dia, uma da noite, uma de combate com o chefe. Troca suave entre elas
- [ ] Separar o volume das configurações em música e efeitos (hoje é um volume geral só)
- [ ] Reação na coleta: a árvore balança, saem lascas, aparece "+2 Madeira" subindo em cima dela
- [ ] Tela treme de leve quando você leva dano; números de dano em cima do inimigo

**Fonte do som:** pacotes gratuitos CC0 do Kenney (RPG Audio, Impact Sounds, Interface Sounds, Music Jingles) e música CC0 do OpenGameArt. Eu listo o que baixar, como fiz com a arte.

**Pronto quando:** você joga 5 minutos e nenhuma ação importante fica muda.

---

### v1.2 · Melhorar a casa e a serraria · tamanho M

**Por quê:** é o jeito mais rápido de dar destino ao dinheiro, usando o que já existe. Cada melhoria é cara e tem efeito que se sente.

Melhorias da casa (compradas na imobiliária, construídas com B dentro do terreno):

- [ ] **Baú:** guarda recursos sem limite (fica na base; o inventário vira "o que você carrega")
- [ ] **Cama boa:** acorda com mais energia ou gasta menos fome à noite
- [ ] **Cozinha:** destrava cozinhar (ligado à v1.3)
- [ ] **Quintal com horta:** destrava plantar (ligado à v1.3)

Melhorias da serraria (no menu dela):

- [ ] **Segunda serra:** o funcionário produz o dobro
- [ ] **Segundo funcionário:** outro salário, mais produção
- [ ] **Depósito maior e compra de madeira:** o funcionário compra madeira sozinho, se você deixar dinheiro, em vez de depender do seu estoque (hoje falta madeira)

- [ ] **Painel "Minhas empresas":** uma tecla abre o caixa, o estoque e os funcionários de cada empresa, sem precisar ir até lá

**Pronto quando:** o robô gasta o dinheiro do meio do jogo em melhorias, em vez de acumular, e a renda dele cresce por causa delas.

---

### v1.3 · Plantar e cozinhar · tamanho G

**Por quê:** muda o dia a dia. A comida deixa de ser só "ir à loja" e vira um plano: plantar hoje para comer daqui a 3 dias.

- [ ] Comida vira item do inventário: compra, carrega e come quando quiser (tecla de comer). Dá para levar marmita numa expedição
- [ ] Sementes na loja (2 ou 3 tipos: rápida e barata, lenta e que sacia mais)
- [ ] Horta: arar com enxada, plantar, regar ou não (decidir), colher depois de N dias. O save guarda o crescimento
- [ ] Fogueira (construir com B) e cozinha (melhoria da casa): ingredientes viram refeição que sacia mais e dá um bônus curto (mais energia ou vida)
- [ ] Frutas na floresta, coletáveis (já estavam no conceito da floresta)
- [ ] Vender a colheita: mais um caminho de renda, que pode virar a terceira empresa depois

**Decisão sua:** regar todo dia (mais rotina, estilo Stardew) ou plantar e esperar (mais simples)?

**Pronto quando:** dá para passar uma semana do jogo sem comprar comida na loja, e isso compensa.

---

### v1.4 · Mina e Guardião da Mina · tamanho G

**Por quê:** é a continuação da exploração que parou nas colinas. Dá motivo para usar a espada e as barras de ferro.

- [ ] Entrada da mina nas colinas; a mina é uma cena separada (escura, com tocha)
- [ ] Andares: cada andar tem mais minério e mais perigo
- [ ] Mobs novos: morcego (rápido, voa em zigue-zague) e esqueleto (lento, bate forte)
- [ ] Recursos novos: carvão (combustível da fornalha) e pedra boa
- [ ] Equipamento: espada de ferro, armadura de couro e de ferro (menos dano). Usa a barra de ferro, que hoje só serve para a casa
- [ ] Ferramentas de ferro: machado e picareta de ferro (rendem 3×)
- [ ] **Guardião da Mina** no último andar: chefe com padrão diferente da Raiz (anda, investe, chama morcegos)
- [ ] Vencer abre a passagem para a montanha e a licença de mineradora

**Pronto quando:** o robô (ou você) consegue descer, voltar com lucro e vencer o Guardião com equipamento de ferro, mas não sem ele.

---

### v1.5 · Mineradora · tamanho M

**Por quê:** a segunda empresa. Aproveita o sistema da serraria, que a essa altura já está generalizado (v1.2).

- [ ] Licença de mineradora (Escola) e construção na entrada da mina
- [ ] Funcionários mineram sozinhos durante o dia; você paga salário e equipamento
- [ ] Risco: mineiro sem equipamento pode se machucar e faltar no dia seguinte (decidir se entra)
- [ ] Serviços novos no quadro: encomendas de barra de ferro e de carvão, que pagam bem

**Pronto quando:** ter duas empresas rende claramente mais que uma, e administrar as duas é uma decisão (onde pôr o dinheiro, quem contratar).

---

### v1.6 · Montanha e chefe final · tamanho G

**Por quê:** dá um fim ao jogo, a meta de "vencer na vida".

- [ ] Montanha: região nova com neve (frio gasta energia mais rápido sem casaco)
- [ ] Mobs de gelo; recursos: ferro bom e gemas (valem muito)
- [ ] Ferraria (terceira empresa): fabrica e vende ferramentas e armas de ferro
- [ ] Chefe final no topo
- [ ] **Meta de vitória:** por exemplo, vencer o chefe final + ter 3 empresas + $20.000. Tela de vitória com estatísticas (dias, dinheiro ganho, mortes, chefes) e opção de continuar jogando

**Decisão sua:** qual é a vitória? Só o chefe, só a riqueza, ou os dois?

**Pronto quando:** dá para zerar o jogo do começo ao fim. O robô zera em X dias e você acha justo.

---

### v1.7 · Lançar para os amigos · tamanho P

- [ ] Exportar para Mac e Windows (instalar os modelos de exportação do Godot uma vez)
- [ ] Ícone do aplicativo e nome certo na janela
- [ ] Número da versão na tela inicial
- [ ] Mandar para 2 ou 3 amigos, com 3 perguntas: onde travou, o que irritou, o que fez querer continuar
- [ ] O que eles disserem vira a próxima versão

**Dá para adiantar:** se quiser mostrar antes, esta versão pode vir logo depois da v1.1 ou da v1.2. Ela é independente das outras.

## 4. Técnico, em paralelo (sem versão própria)

Coisas que eu faço junto das versões, quando chegar a hora, sem mudar nada que você veja:

- [ ] **Dividir o `status.gd`:** separar moradia, empresas, serviços e combate em scripts próprios. Fazer antes da v1.2, que mexe muito em empresa
- [ ] **Sistema de empresa genérico:** a serraria vira um caso de "empresa" (estoque, caixa, funcionários, melhorias). A mineradora e a ferraria só preenchem os dados
- [ ] **Versão do save:** o save ganha um número de versão, para nunca perder uma partida quando o formato mudar
- [ ] **Robô acompanha tudo:** a cada versão o robô aprende a mecânica nova, e o relatório mostra se o dinheiro está sendo gasto ou só acumulando

## 5. O que fazer com as "Ideias para depois"

| Ideia | Proposta |
|---|---|
| Baú na base | Entra na **v1.2** |
| Plantações | Entra na **v1.3** |
| Cozinhar | Entra na **v1.3** |
| Fogueira | Entra na **v1.3** (cozinhar e iluminar à noite) |
| Recursos raros longe da base | Entra na **v1.4** e **v1.6** (carvão, gemas) |
| Cada região com clima próprio | Entra junto com cada região nova (música da **v1.1** + luz e neve da **v1.6**) |
| Mais conteúdo para o meio do jogo | É a **v1.2** inteira |
| Ataque pesado gastando energia | Junto com o Guardião, na **v1.4**, se o combate pedir |
| Bordas do caminho automáticas | Polimento; quando sobrar tempo |
| Durabilidade das ferramentas | **Deixar de fora**: com as melhorias da v1.2, já há onde gastar sem irritar |
| Sede | **Deixar de fora**: o roadmap já diz "só se o jogo pedir", e ele não pede |
| Peso no inventário | **Deixar de fora**: o baú da v1.2 resolve o problema de carregar muita coisa |
| Mais biomas (pântano, deserto, ruínas) | **Depois da v1.7**, se os amigos pedirem mais |

## 6. Arte que cada versão vai pedir

Para você já ir pensando (os prompts eu escrevo no `art/ARTE.md` quando a versão começar):

| Versão | Arte nova |
|---|---|
| v1.1 | Nenhuma (só som); talvez partículas simples em código |
| v1.2 | Baú, cama boa, segunda serra; ícone de empresa |
| v1.3 | Sementes, 3 plantas em 4 fases de crescimento, enxada, fogueira, cozinha, 4 a 6 ícones de comida |
| v1.4 | Entrada e chão da mina, tocha, morcego, esqueleto, Guardião, carvão, ferramentas e armadura de ferro |
| v1.5 | Mineradora, mineiro |
| v1.6 | Tiles de neve, mobs de gelo, gemas, ferraria, chefe final, tela de vitória |

## 7. Ordem sugerida e alternativas

**Sugerida:** v1.1 → v1.2 → v1.3 → v1.4 → v1.5 → v1.6 → v1.7

**Alternativa "mostrar cedo":** v1.1 → v1.2 → **v1.7** → v1.3 → ... Os amigos jogam algo com som e com o que fazer depois da casa, e a opinião deles guia o resto.

**Alternativa "aventura primeiro":** v1.1 → v1.4 → v1.2 → ... Para quem prefere explorar e lutar a administrar.

## 8. Decisões que são suas

1. Qual ordem (seção 7)?
2. Na horta: regar todo dia ou só plantar e esperar?
3. Qual é a vitória do jogo: o chefe final, a riqueza, ou os dois?
4. Funcionário pode se machucar ou faltar (mais gestão), ou sempre trabalha (mais simples)?
5. Morrer na mina perde o que você carregava (lápide lá dentro) ou volta tudo com você?
6. Música: prefere calma estilo Stardew, ou mais aventura?
