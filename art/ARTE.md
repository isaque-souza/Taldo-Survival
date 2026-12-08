# Arte do Taldo Survival

Hoje quase tudo é desenhado em código (`_draw()`). A meta da v1.0 é trocar por sprites com **um estilo só**: o do tileset que o mapa já usa, o **Kenney Tiny Town** (pixel art de 16×16, cores suaves, contorno escuro leve). Tudo o que entrar precisa parecer do mesmo pacote.

Regra de tamanho: o jogo amplia tudo **3×**. Um tile de 16×16 vira 48×48 na tela. Os tamanhos abaixo são do sprite **antes** de ampliar.

Quando um arquivo ficar pronto, salve com o nome indicado na pasta indicada e marque aqui. O Claude Code troca o desenho em código pelo sprite.

### Como a arte entra no jogo

A imagem do ChatGPT vai inteira para `tools/processar_arte.gd`, que tira o fundo (branco ou xadrez pintado), corta os quadros e reduz para os pixels de verdade. Cada imagem tem uma linha na lista `ITENS` no fim do arquivo:

```
ORIGEM=~/Downloads Godot --headless --path . -s tools/processar_arte.gd
```

Escala na tela: **personagens (player, funcionário, slime) em 2×**, para o player ter mais ou menos a altura de um tile; **mundo, prédios e chefe em 3×**, como os tiles.

## 1. Pegar pronto (Kenney, licença CC0: pode usar e modificar à vontade)

Baixe em kenney.nl/assets. Use só pacotes do **mesmo estilo 16×16 "Tiny"**. Confira o conteúdo do pacote antes; se o item não estiver lá, ele passa para a lista de criar.

| Item no jogo | Onde procurar | Salvar em |
|---|---|---|
| Árvore, arbusto, cerca, placa, poço, caixotes, barris | Tiny Town (já está em `art/tiles/tiny_town.png`) | nada a baixar: só apontar o tile |
| Paredes, telhados e portas para montar casas e lojas | Tiny Town | idem; prédios podem ser montados com tiles |
| Personagens (player, funcionário, moradores) | Tiny Dungeon | `art/kenney/tiny_dungeon.png` |
| Espada, machado, picareta, poções, baú | Tiny Dungeon | idem |
| Monstros (procure algum que sirva de slime) | Tiny Dungeon | idem |

Guarde a licença de cada pacote junto (como `art/tiles/LICENSE_kenney_tiny_town.txt`).

**Não copie sprites de outros jogos** (Stardew, Terraria etc.), mesmo editados: são protegidos por direito autoral e impedem mandar o jogo para outras pessoas. Pacote gratuito com licença ou arte feita por você, sim.

## 2. Como gerar no ChatGPT

1. **Comece sempre colando o bloco de estilo** abaixo, e depois o prompt do item.
2. **Gere primeiro o player**. Nos pedidos seguintes, anexe a imagem do player e diga "mesmo estilo desta imagem". É o que mantém tudo com a mesma cara.
3. **Uma coisa por imagem** (ou uma folha de animação por imagem).
4. O ChatGPT entrega imagem grande e não exatamente no grid. Depois:
   - reduza para o tamanho indicado com redimensionamento **"vizinho mais próximo" (nearest neighbor)**, nunca suavizado. Dá para fazer no Piskel ou Aseprite, ou peça para o Claude Code fazer;
   - confira se o fundo ficou transparente. Se veio com fundo magenta, o Claude Code remove.

### Bloco de estilo (colar antes de todo prompt)

```
Pixel art top-down para um jogo 2D, no estilo do pacote "Tiny Town" da Kenney:
sprites de 16x16 pixels por tile, vista de cima levemente inclinada (3/4),
paleta pequena de cores suaves e um pouco dessaturadas, contorno escuro
de 1 pixel, sombreamento simples com 2 ou 3 tons, sem degradê, sem
anti-aliasing, sem brilho, sem texto. Pixels grandes e nítidos, alinhados
ao grid. Fundo totalmente transparente (se não der, magenta #FF00FF liso).
Um único objeto centralizado, sem cenário em volta.
```

## 3. Criar (prompts)

Os itens já marcados com "Kenney?" podem sair do pacote; só gere se não achar lá.

### Personagens e criaturas

- [x] **Player andando** · folha 4×4 de 16×16 (64×64) · `art/player/player_walk.png`
  ```
  Folha de animação 4x4 de um aventureiro jovem e simples, roupa de
  trabalhador (camisa de pano, calça marrom, botas). Cada quadro 16x16.
  Linha 1: andando para baixo (4 quadros). Linha 2: para cima.
  Linha 3: para a esquerda. Linha 4: para a direita. Sem arma na mão.
  ```
- [x] **Player atacando e esquivando** · folha 4×4 de 16×16 · `art/player/player_acoes.png` (Kenney? só se o personagem bater com o player)
  ```
  Mesmo personagem da imagem anexa. Folha 4x4, cada quadro 16x16.
  Linhas 1 e 2: golpe de espada curto para baixo e para cima (4 quadros cada).
  Linha 3: golpe para a esquerda. Linha 4: rolamento rápido de esquiva
  para o lado (4 quadros).
  ```
- [x] **Funcionário da serraria** · 16×16, 2 quadros lado a lado (32×16) · `art/player/funcionario.png` (Kenney?)
  ```
  Trabalhador de serraria de avental de couro e camisa azul, segurando
  uma tábua. 2 quadros de animação parado (respirando), lado a lado.
  ```
- [x] **Slime** · folha 4×1 de 16×16 (64×16) · `art/mobs/slime.png` (Kenney?)
  ```
  Slime verde gelatinoso, fofo, com dois olhinhos e brilho branco.
  4 quadros: parado, se encolhendo, no ar esticado, caindo achatado.
  ```
- [x] **Raiz Antiga (chefe)** · 64×64, 2 quadros (128×64) · `art/mobs/raiz_antiga.png`
  ```
  Chefe: um toco de árvore antigo e enorme com raízes grossas
  saindo do chão, casca escura, musgo, dois olhos brilhando em âmbar
  numa fenda do tronco. Ocupa 64x64. 2 quadros: parado e
  se preparando para atacar (raízes levantadas, olhos mais fortes).
  ```
- [x] **Raiz saindo do chão (ataque do chefe)** · 3 quadros de 16×32 (48×32) · `art/mobs/raiz_ataque.png`
  ```
  Raiz pontuda de madeira escura rompendo o chão de terra.
  3 quadros: rachadura no chão, raiz saindo pela metade, raiz inteira.
  ```

### Mundo e recursos

- [x] **Árvore** (Kenney? Tiny Town tem) · 32×32 · `art/mundo/arvore.png`
  ```
  Árvore de copa redonda verde e tronco curto, 32x32.
  ```
- [x] **Toco de árvore** (quando é cortada) · 16×16 · `art/mundo/toco.png`
  ```
  Toco de árvore cortado, com anéis visíveis no topo e serragem em volta.
  ```
- [x] **Arbusto** (Kenney?) · 16×16 · `art/mundo/arbusto.png`
  ```
  Arbusto verde baixo e arredondado.
  ```
- [x] **Pedra** · 16×16 · `art/mundo/pedra.png`
  ```
  Pedra cinza grande de coleta, com rachaduras e um lado mais claro.
  ```
- [x] **Veio de minério** · 16×16 · `art/mundo/veio_minerio.png`
  ```
  Pedra cinza-escura com pontos de minério laranja-cobre brilhante.
  ```
- [x] **Mato do lote** · 16×16, 2 quadros (32×16) · `art/mundo/mato.png`
  ```
  Tufo de mato alto e desarrumado. 2 quadros: inteiro e cortado rente ao chão.
  ```
- [x] **Lápide** · 16×16 · `art/mundo/lapide.png`
  ```
  Lápide de pedra pequena e arredondada, com uma cruz gravada e um
  saquinho de pano ao lado (os itens que ficaram).
  ```
- [x] **Penhasco das colinas** · tile 16×16 que repete na horizontal · `art/mundo/penhasco.png`
  ```
  Tile de penhasco de pedra marrom-acinzentada visto de cima, borda de
  grama no topo, que encaixe sem emenda repetido lado a lado.
  ```

### Construções

- [x] **Loja** · 48×48 · `art/predios/loja.png` (Kenney? montar com tiles)
  ```
  Pequena mercearia de madeira com toldo listrado vermelho e branco,
  balcão na frente com pães e caixotes de verdura, porta no centro.
  ```
- [x] **Escola de Ofícios** · 48×48 · `art/predios/escola.png`
  ```
  Prédio de tijolos claros com telhado vermelho, porta de madeira,
  duas janelas e um sino pequeno no topo. Ar de oficina-escola.
  ```
- [x] **Imobiliária** · 32×32 · `art/predios/imobiliaria.png`
  ```
  Escritório pequeno de paredes creme e telhado verde-escuro, vitrine
  com plaquinhas de casas à venda, porta escura no centro.
  ```
- [x] **Cama alugada** · 16×16 · `art/predios/cama.png`
  ```
  Cama de solteiro de madeira vista de cima, cobertor azul, travesseiro branco.
  ```
- [x] **Casa própria** · 48×48 · `art/predios/casa.png`
  ```
  Casinha aconchegante de tábuas de madeira clara, telhado azul,
  chaminé de pedra, porta no centro, duas janelas com luz amarela.
  ```
- [x] **Quadro de serviços** · 16×16 · `art/predios/quadro.png`
  ```
  Quadro de avisos de madeira em dois postes, com papéis presos.
  ```
- [x] **Caixa de correio** · 16×16 · `art/predios/caixa_correio.png`
  ```
  Caixa de correio de metal vermelho num poste de madeira, bandeirinha levantada.
  ```
- [x] **Mesa de trabalho** · 16×16 · `art/predios/mesa.png`
  ```
  Bancada de carpinteiro de madeira com martelo e serrote em cima.
  ```
- [x] **Fornalha** · 16×24 · `art/predios/fornalha.png`
  ```
  Fornalha de pedra com chaminé curta e boca com fogo laranja aceso.
  ```
- [x] **Serraria** · 32×32 · `art/predios/serraria.png`
  ```
  Galpão aberto de madeira com telhado marrom, bancada com serra
  circular no centro e pilha de toras ao lado.
  ```
- [x] **Carroça** · 32×16 · `art/predios/carroca.png`
  ```
  Carroça de madeira de duas rodas puxada à mão, vista de lado-cima, vazia.
  ```
- [ ] **Baú** · 16×16 · `art/predios/bau.png` (hoje desenhado em código em `scenes/world/bau.gd`)
  ```
  Baú de madeira fechado, tampa arredondada, duas cintas de ferro e
  fechadura de ferro na frente.
  ```

### Ícones do inventário (16×16 cada; pode ser uma folha só)

- [x] **Folha de ícones** · 8×2 ícones de 16×16 (128×32) · `art/ui/icones.png`
  ```
  Folha de ícones de inventário, 8 colunas x 2 linhas, cada ícone 16x16,
  na ordem. Linha 1: tora de madeira, pedra cinza, pedra com minério
  laranja, bolinha de gosma verde, barra de ferro, duas tábuas
  empilhadas, pão, marmita de alumínio. Linha 2: machado de pedra,
  picareta, foice, espada de pedra, carroça pequena, moeda de ouro,
  coração vermelho, raio amarelo (energia).
  ```

### Tela inicial

- [x] **Fundo da tela inicial** · 480×270 · `art/ui/fundo_titulo.png`
  ```
  Cena de fundo para a tela inicial: uma vila pequena ao entardecer
  vista de cima, casinhas, uma serraria, floresta à direita e colinas
  ao fundo à esquerda. Espaço livre no centro para o título e os botões.
  Mesmo estilo pixel art, 480x270.
  ```
- [x] **Logo "Taldo Survival"** · 256×64 · `art/ui/logo.png`
  ```
  Logotipo em pixel art escrito "Taldo Survival", letras grossas de
  madeira com contorno escuro, um machadinho cruzando a letra T.
  Fundo transparente, 256x64.
  ```
  > Texto em imagem gerada costuma sair com letras erradas. Se sair, mantenha o título como texto (já funciona) e use só o machadinho como enfeite.

## Ordem sugerida

1. Player (define o estilo de todo o resto)
2. Ícones do inventário
3. Slime, pedra, veio, mato, toco
4. Prédios
5. Raiz Antiga e o ataque dela
6. Tela inicial
