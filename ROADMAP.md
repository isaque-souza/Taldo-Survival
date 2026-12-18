# Taldo Survival — plano do projeto

_Criado em 4 de dez. de 2026 · revisado em 4 de dez. de 2026, depois da v0.1_

## Conceito

Um jogo 2D visto de cima em que você começa sem nada e precisa sobreviver e subir na vida ao mesmo tempo. A graça está no aperto: cada moeda vai para **sobreviver hoje** (comida) ou para **investir no amanhã** (conhecimento). Gastar tudo em comida te deixa preso; investir demais te deixa com fome.

O dinheiro compra **conhecimento**: aprender a fabricar ferramentas melhores, construir máquinas e abrir empresas. As ferramentas destravam **serviços rápidos** pela cidade (capinar um lote exige foice, fazer entrega exige transporte) e regiões novas do mapa, mais perigosas e com recursos mais valiosos. A meta de longo prazo é ter empresas próprias e vencer na vida.

Referências: Stardew Valley (andar pelo mapa, rotina diária), Minecraft e Don't Starve (coletar, sobreviver, explorar), BitLife (subir na vida).

O ciclo principal, que todo o resto do jogo alimenta:

1. **Sobreviver:** fome e energia caem com o tempo. A fome precisa ter ritmo, não virar uma barra que você fica reabastecendo o tempo todo.
2. **Trabalhar:** coletar recursos ou fazer serviços rápidos na cidade. Gasta energia e horas do dia.
3. **Ganhar:** vender o que coletou ou receber pelo serviço.
4. **Investir:** comprar conhecimento, que destrava ferramentas, máquinas e empresas.
5. **Progredir:** ferramentas melhores rendem mais, abrem serviços que pagam mais e dão acesso a regiões novas. Empresas geram dinheiro enquanto você faz outras coisas.

### Como biomas, mobs e chefes se encaixam

**Cada bioma é um degrau econômico.** O jogador explora porque lá está o recurso que alimenta o próximo conhecimento, serviço ou empresa.

- **Mobs** guardam os recursos bons e deixam a viagem arriscada. À noite aparecem mais.
- **Chefes** são porteiros: vencer um abre uma região ou um mercado novo, não só dá loot. Você se prepara comprando conhecimento de arma e armadura.
- **Combate também é serviço:** limpar um lote infestado de slimes paga e exige arma; uma entrega na vila do outro lado da floresta passa por perigo.
- **Empresas fecham o ciclo:** cada uma precisa de uma licença (comprada como conhecimento), de matéria-prima de um bioma e de funcionários.

| Região | Recursos | Mobs | Chefe | O que destrava |
|---|---|---|---|---|
| Cidade | — | nenhum (zona segura) | — | Lojas, conhecimento, serviços |
| Floresta | Madeira, frutas, fibra | Slimes; lobos à noite | Raiz Antiga, que bloqueia a passagem | Serraria; acesso às colinas |
| Colinas e mina | Pedra boa, minério | Morcegos, esqueletos | Guardião da Mina | Fornalha; empresa de mineração |
| Montanha | Ferro, gemas | Mobs de gelo | Chefe final | Ferraria; ferramentas de topo |

_Os nomes de chefes e regiões são provisórios._

### Exemplos de conhecimento

| Conhecimento | Custa | Destrava | Efeito |
|---|---|---|---|
| Foice | $25 | Fabricar a foice | Serviço de capinar lote |
| Machado de pedra | $40 | Fabricar com 5 madeiras e 3 pedras | Árvore rende 2× e gasta menos energia |
| Picareta | $80 | Fabricar a picareta | Minerar minério, que vale mais na loja |
| Serraria | $150 | Construir a máquina | Madeira vira tábua, que vale 3× mais |
| Fornalha | $250 | Construir a máquina | Minério vira lingote, para ferramentas melhores |

_Preços e efeitos são pontos de partida para testar, não valores finais._

## Ferramentas e setup

| Ferramenta | Para quê |
|---|---|
| Godot 4 (versão estável mais recente, gratuita) | Engine: cenas, mapa, colisão, rodar o jogo |
| GDScript | Linguagem do Godot, parecida com Python |
| VS Code + Claude Code | Escrever e revisar os scripts `.gd` |
| GitHub | Repositório do projeto, com histórico e roadmap |
| Kenney e itch.io | Sprites gratuitos para não travar na arte |

O Godot é onde você monta as cenas (mapa, personagem, árvores) e aperta play. O VS Code é onde ficam os scripts. Os dois abrem a mesma pasta, então o que um salva o outro enxerga.

Setup do repositório:

- [x] Criar o repositório no GitHub com o `.gitignore` do template Godot
- [x] Clonar no Mac pelo VS Code
- [x] Criar o projeto Godot dentro desta pasta
- [x] Conferir se `.godot/` está no `.gitignore`
- [ ] Commit a cada coisa que funcionar

## Roadmap

A v0.1 já é o jogo inteiro em miniatura. Cada versão seguinte acrescenta uma camada ao mesmo ciclo. Cada versão só começa quando a anterior estiver jogável.

### v0.1 · Sobreviver ✓
- [x] Os 9 passos da seção "Primeiros passos no Godot"
- [x] Deixar a fome mais lenta (hoje zera em pouco mais de 3 minutos)
- [x] Jogar 15 minutos e anotar o que irritou

### v0.2 · Dia e noite ✓
- [x] Relógio do jogo com dias contados e escurecer à noite
- [x] Dormir só faz sentido à noite (ou com energia baixa)
- [x] Salvar e carregar o jogo (salva ao dormir; morrer apaga o save)

### v0.3 · Conhecimento e ferramentas
- [x] Inventário com slots e recursos empilháveis (tecla E; interagir passou para F; sem limite por enquanto)
- [x] Loja de conhecimento: comprar receitas com dinheiro (Escola de Ofícios)
- [x] Modo construção (tecla B): o jogador coloca a mesa de trabalho no mapa, encaixada no grid
- [x] Loja: escolher o que vender e quanto, em vez de vender tudo
- [x] Bancada para fabricar o que foi aprendido (mesa de trabalho)
- [x] Machado de pedra: árvore rende 2× e gasta metade da energia
- [x] Picareta: pedra rende 2× e minera veios de minério ($15 na loja)
- [x] Playtest com robô (`tools/playtest_bot.gd`) e ajustes: energia cai pouco sozinha, cochilo de dia no lugar de pular o dia, minério a $30
- [ ] Mandar para um ou dois amigos testarem (adiado)

### v0.4 · Serviços rápidos
- [x] Quadro de serviços na cidade, com pagamento por serviço
- [x] Foice: conhecimento na Escola e receita na mesa
- [x] Capinar um lote (exige foice)
- [x] Encomendas: entregar recursos no quadro, pagando mais que a loja
- [x] Fazer entregas (exige meio de transporte): carroça fabricada na mesa, tecla R
- [x] Serviços novos aparecem conforme você aprende mais coisas
- [x] Rever o bônus das ferramentas: de 4× para ~2,7× (rende 2×, gasta 75% da energia); robô: ~$230/dia, dinheiro ainda só acumula até ter aluguel/casa

### v0.5 · Perigo
- [x] Vida e combate básico: ataque (Espaço), esquiva (Shift), knockback, invulnerabilidade curta ao levar dano; fome em 0 tira vida
- [x] Slimes na floresta a leste, mais numerosos à noite; param de perseguir longe do território; largam gosma
- [x] Conhecimento de arma (espada de pedra) e serviço de limpar praga
- [x] Morte menos punitiva: volta na cama e o que carregava fica numa lápide que dá para recuperar

### v0.6 · Primeiro chefe
- [x] Raiz Antiga bloqueia a passagem para as colinas
- [x] Vencer abre as colinas e a mina: minério e fornalha

### v0.7 · Primeira empresa
- [x] Licença de serraria como conhecimento ($200 na Escola; construir com 25 madeiras e 10 pedras, só uma)
- [x] Serrar na mão: 1 madeira vira 1 tábua ($12, 3× a madeira) por 3 de energia
- [x] Contratar um funcionário ($40/dia): das 8:00 às 17:00 serra 2 tábuas por hora do estoque e vende para o caixa; trabalha também enquanto você cochila; sem salário, vai embora
- [ ] Jogar 15 minutos com a serraria e ver se compensa (robô: caixa de ~$100–170/dia depois do salário, mas falta madeira no estoque)

### v0.8 · Moradia
- [x] Aluguel: a cada 7 dias (começa em $100 e sobe $100 por cobrança), cobrado de manhã; sem dinheiro vira dívida, +$15 por manhã de atraso e despejo na 3ª (a cama só volta depois de pagar na imobiliária)
- [x] Imobiliária na cidade: ver o aluguel, pagar a dívida e comprar a casa
- [x] Casa própria: $3000 na imobiliária + construir com B (30 madeiras, 20 pedras, 2 barras de ferro); a cama vai para ela, o aluguel acaba e a noite custa 10 de fome em vez de 20
- [ ] Jogar 15 minutos e ver se o aluguel aperta no começo (robô: atrasou uma vez no dia 8; casa comprada no dia 20 e pronta no 24)

### v1.0 · Lançamento
- [x] Menu inicial, tela de pausa e configurações (tela inicial com continuar/novo jogo; Esc pausa; tela cheia, VSync, volume e lista de controles em `user://config.cfg`)
- [x] Arte própria ou pacote de sprites consistente (lista, tamanhos e prompts em `art/ARTE.md`; tudo trocado por sprites, processados por `tools/processar_arte.gd`)
- [x] Balanceamento: jogar várias partidas do zero até a primeira empresa
  - [x] Robô, 5 partidas: primeira empresa sempre no dia 10, nenhuma morte em 30 dias; depois dela a renda pula para ~$300/dia e o aluguel fixo deixava de pesar
  - [x] Aluguel sobe $100 a cada cobrança ($100, $200, $300...): casa comprada no dia 20–21 e pronta no 23–26, com a cobrança de $300 chegando logo depois da compra
  - [x] Jogando de verdade: a coleta gastava energia demais. Árvore 8→5, pedra 12→7, veio 15→9, mato 5→3. Robô (semente 1): serraria do dia 11 para o 7, casa comprada do 19 para o 14, 3 cochilos/dia viraram 2
  - [x] Jogado com a energia nova: começo aprovado. Ficou um pouco rápido, mas é porque ainda há pouco conteúdo; rever o ritmo quando entrar coisa nova
- [ ] Exportar para Mac e Windows e mandar para os amigos

### v1.2 · Melhorar a casa e a serraria  ← você está aqui
Destino para o dinheiro do meio do jogo (proposta em `PROXIMOS_PASSOS.md`).
- [x] Técnico: `Status` dividido em `Servicos`, `Moradia` e `Empresas`; save com versão e migração
- [x] Empresa genérica: catálogo `Empresas.EMPRESAS` (entrada, saída, produção, salário, melhorias em dados); save versão 2
- [x] Melhorias da serraria: fornecedor de madeira ($500), galpão maior para 2 funcionários ($600), segunda serra ($800)
  - Com fornecedor, recolher o caixa deixa $20 de troco: zerado, a serraria parava sem poder comprar madeira
- [x] Mochila com limite de 40 por recurso (o excesso não é coletado)
- [x] Melhorias da casa, na imobiliária depois da casa pronta: baú ($400, construído com B, guarda sem limite e não perde ao morrer) e cama boa ($1200, cochilo +50 de energia e a noite custa 5 de fome)
- [x] Painel "Minhas empresas" (tecla Q): caixa, estoque, funcionários, ritmo e melhorias, sem ir até lá
  - Robô (semente 3, 30 dias): compra tudo entre os dias 19 e 22 ($5.100); serraria estável em ~$580/dia; nunca encheu a mochila. Ainda acumula ~$900/dia no fim: falta destino para depois (v1.3+)
- [x] Jogar e conferir: menus da serraria (rola?), imobiliária, baú e painel Q
  - Conferido com prints do jogo aberto (rolagem com a roda do mouse funciona) e robô por 25 dias (semente 7) sem erro; corrigidos "8.0 por hora" e plurais no painel
  - Ainda em aberto: se o limite de 40 incomoda (o robô nunca encheu a mochila)
- [ ] Arte: baú (prompt em `art/ARTE.md`; hoje desenhado em código)

### Depois do 1.0
- [ ] Montanha, Guardião da Mina e chefe final
- [ ] Mais empresas (mineradora, ferraria)
- [ ] Mais biomas: pântano, deserto, ruínas

### Ideias para depois
- [ ] Sede, só se o jogo pedir mais uma necessidade (muitas barras viram manutenção chata)
- [ ] Bordas do caminho automáticas no TileSet (terrains)
- [ ] Baú na base para guardar recursos
- [ ] Plantações: plantar e colher a própria comida; comprar comida vira plano B, não o foco
- [ ] Cozinhar: ingredientes da plantação e da coleta viram refeições que saciam mais
- [ ] Fogueira para cozinhar e iluminar a base à noite
- [ ] Durabilidade moderada das ferramentas, com reparo na base
- [ ] Ataque pesado gastando energia
- [ ] Peso no inventário, se o limite de slots não bastar
- [ ] Recursos raros longe da base, para incentivar exploração
- [ ] Mais conteúdo para o meio do jogo (depois da casa própria): com pouco a fazer, o ritmo parece rápido demais
- [ ] Cada região com clima próprio (luz, música, vegetação) para o jogador sentir que entrou em área perigosa

## Primeiros passos no Godot (rumo à v0.1)

Cada passo termina com algo que você vê funcionando na tela. Só passe para o próximo quando o atual rodar.

- [x] **1. Hello world:** crie uma cena `Main` com um `Node2D` e aperte play. Janela abrindo = setup ok.
- [x] **2. Personagem andando:** cena `Player` com `CharacterBody2D`, um `Sprite2D` e um `CollisionShape2D`. Script com movimento nas 4 direções (setas ou WASD).
- [x] **3. Mapa:** um `TileMapLayer` com grama e caminho, usando um tileset do Kenney. Câmera seguindo o player (`Camera2D` como filha dele).
- [x] **4. Necessidades:** um script global (Autoload) chamado `Status`, com fome e energia de 0 a 100 caindo a cada segundo de jogo.
- [x] **5. HUD:** um `CanvasLayer` com duas barras (`ProgressBar`) mostrando fome e energia, mais o dinheiro.
- [x] **6. Árvore:** cena `Arvore` com colisão. Chegou perto e apertou E: ganha madeira, gasta energia, a árvore some e volta depois de um tempo.
- [x] **7. Loja:** um balcão no mapa. Apertou E: vende toda a madeira e abre um menu simples para comprar comida.
- [x] **8. Casa:** uma cama. Apertou E: dorme, a energia volta, a fome cai um pouco e começa um novo dia.
- [x] **9. Game over:** fome em 0 mostra a tela de fim com o número de dias sobrevividos e um botão de recomeçar.

> **Dica de aprendizado:** escreva você mesmo os passos 1 e 2, seguindo a documentação oficial do Godot ("Your first 2D game"). Use o Claude Code para revisar e explicar, não para escrever tudo. Do passo 3 em diante, vá dosando.

## Regras para não desanimar

- **Uma versão por vez.** Nada da v0.3 entra enquanto a v0.2 não estiver jogável.
- **Ideia nova vai para a lista, não para o código.** Anote em "Ideias para depois" e siga a versão atual.
- **Arte por último.** Sprite gratuito ou quadrado colorido até a v0.5. Arte bonita não salva jogo chato.
- **Jogue a cada versão.** Ao terminar uma versão, jogue 15 minutos antes de programar mais. O que te irritar vira tarefa.
- **Mostre cedo.** Na v0.3, mande para um ou dois amigos testarem, mesmo feio.
- **Pausa não é abandono.** Se cansar, pare uma semana. O roadmap guarda onde você parou.
