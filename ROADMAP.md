# Jogo de sobrevivência 2D — plano do projeto

_4 de dez. de 2026_

## Conceito

Um jogo 2D visto de cima em que você começa sem nada e precisa sobreviver e subir na vida ao mesmo tempo. A graça está no aperto: trabalhar demais te deixa exausto, trabalhar de menos te deixa sem comida.

Referências: Stardew Valley (andar pelo mapa, rotina diária), Minecraft (coletar e sobreviver), BitLife (subir na vida).

O ciclo principal, que todo o resto do jogo alimenta:

1. **Sobreviver:** fome, sede e energia caem com o tempo. Se a fome zerar, é game over.
2. **Trabalhar:** coletar recursos ou cumprir um turno num emprego. Gasta energia e horas do dia.
3. **Ganhar:** vender o que coletou ou receber o salário.
4. **Gastar:** comida, um lugar para dormir, ferramentas.
5. **Progredir:** ferramentas melhores e estudo destravam trabalhos que pagam mais. A meta de longo prazo é casa própria e um negócio próprio.

**Nome:** ainda em aberto. Dá para decidir depois que a v0.1 estiver jogável.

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

### v0.1 · Sobreviver  ← você está aqui
- [ ] Os 9 passos da seção "Primeiros passos no Godot"
- [ ] Jogar 15 minutos e anotar o que irritou

### v0.2 · Dia e noite
- [ ] Relógio do jogo com dias contados e escurecer à noite
- [ ] Sede, com água para comprar ou pegar num rio
- [ ] Salvar e carregar o jogo

### v0.3 · Ferramentas e recursos
- [ ] Inventário simples
- [ ] Machado e picareta: rendem mais e gastam menos energia
- [ ] Pedra, minério e pesca, cada um com preço de venda
- [ ] Mandar para um ou dois amigos testarem

### v0.4 · Empregos
- [ ] Primeiro emprego com horário de entrada e salário por turno
- [ ] Faltar ou chegar atrasado tem consequência
- [ ] Dois ou três empregos com exigências diferentes

### v0.5 · Estudo e carreira
- [ ] Cursos que custam dinheiro e tempo
- [ ] Curso concluído destrava emprego melhor

### v0.6 · Moradia
- [ ] Aluguel mensal; atrasar tem consequência
- [ ] Comprar casa própria como grande meta

### v0.7 · Negócio próprio
- [ ] Abrir uma loja que gera dinheiro enquanto você faz outras coisas
- [ ] Contratar um funcionário

### v1.0 · Lançamento
- [ ] Menu inicial, tela de pausa e configurações
- [ ] Arte própria ou pacote de sprites consistente
- [ ] Balanceamento: jogar várias partidas do zero até a casa própria
- [ ] Exportar para Mac e Windows e mandar para os amigos

### Ideias para depois
- [ ] (anote aqui o que aparecer no meio do caminho)

## Primeiros passos no Godot (rumo à v0.1)

Cada passo termina com algo que você vê funcionando na tela. Só passe para o próximo quando o atual rodar.

- [x] **1. Hello world:** crie uma cena `Main` com um `Node2D` e aperte play. Janela abrindo = setup ok.
- [x] **2. Personagem andando:** cena `Player` com `CharacterBody2D`, um `Sprite2D` e um `CollisionShape2D`. Script com movimento nas 4 direções (setas ou WASD).
- [ ] **3. Mapa:** um `TileMapLayer` com grama e caminho, usando um tileset do Kenney. Câmera seguindo o player (`Camera2D` como filha dele).
  - _Parcial: câmera ok; o chão ainda é um `Polygon2D` liso, falta o `TileMapLayer`._
- [ ] **4. Necessidades:** um script global (Autoload) chamado `Status`, com fome e energia de 0 a 100 caindo a cada segundo de jogo.
- [ ] **5. HUD:** um `CanvasLayer` com duas barras (`ProgressBar`) mostrando fome e energia, mais o dinheiro.
- [ ] **6. Árvore:** cena `Arvore` com colisão. Chegou perto e apertou E: ganha madeira, gasta energia, a árvore some e volta depois de um tempo.
  - _Parcial: a coleta funciona com pedras (E perto da pedra, contador no HUD). Falta: árvore dar madeira, gastar energia e o recurso voltar depois._
- [ ] **7. Loja:** um balcão no mapa. Apertou E: vende toda a madeira e abre um menu simples para comprar comida.
- [ ] **8. Casa:** uma cama. Apertou E: dorme, a energia volta, a fome cai um pouco e começa um novo dia.
- [ ] **9. Game over:** fome em 0 mostra a tela de fim com o número de dias sobrevividos e um botão de recomeçar.

> **Dica de aprendizado:** escreva você mesmo os passos 1 e 2, seguindo a documentação oficial do Godot ("Your first 2D game"). Use o Claude Code para revisar e explicar, não para escrever tudo. Do passo 3 em diante, vá dosando.

## Regras para não desanimar

- **Uma versão por vez.** Nada da v0.3 entra enquanto a v0.2 não estiver jogável.
- **Ideia nova vai para a lista, não para o código.** Anote em "Ideias para depois" e siga a versão atual.
- **Arte por último.** Sprite gratuito ou quadrado colorido até a v0.5. Arte bonita não salva jogo chato.
- **Jogue a cada versão.** Ao terminar uma versão, jogue 15 minutos antes de programar mais. O que te irritar vira tarefa.
- **Mostre cedo.** Na v0.3, mande para um ou dois amigos testarem, mesmo feio.
- **Pausa não é abandono.** Se cansar, pare uma semana. O roadmap guarda onde você parou.
