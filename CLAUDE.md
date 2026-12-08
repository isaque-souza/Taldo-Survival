# Taldo Survival

Jogo 2D de sobrevivência visto de cima, em Godot 4.7 com GDScript. Plano, versões e o que falta: `ROADMAP.md` (a versão atual tem `← você está aqui`). Responda em português.

## Rodar e testar

Godot no Mac: `/Users/isaque/Downloads/Godot.app/Contents/MacOS/Godot`
Godot no Windows: `C:/Users/souzi/Downloads/Godot_v4.7.2-stable_win64_console.exe`

- Checar erros de script (rápido): `Godot --headless --path . --import 2>&1 | grep -iE "error|parse"`
- Robô de playtest (joga sozinho e imprime relatório por dia): `DIAS=15 Godot --headless --fixed-fps 60 --path . -s tools/playtest_bot.gd`. Ele guarda e devolve o save do jogador; por isso **nunca rode duas cópias ao mesmo tempo** (dividem o save). `SEMENTE=n` repete uma partida. Mecânica nova de economia: ensine o robô a usá-la e confira o relatório antes de dar por pronta.
- Telas e desenhos não dá para ver headless: peça ao usuário para conferir no editor.

## Arquitetura

- Cena principal: `scenes/ui/title_screen.tscn` (continuar/novo jogo) → `scenes/main.tscn` (o mundo; `main.gd` liga o relógio do `Status`, que fica parado fora dele). Esc no mundo abre `PauseMenu`. Preferências do jogador no autoload `Config` (`globals/config.gd`).
- `globals/status.gd` (autoload `Status`) é o centro: necessidades, relógio, dinheiro, recursos, combate, lápides, catálogos (`CONHECIMENTOS`, `CONSTRUCOES`, `FERRAMENTAS`, `PRECOS_VENDA`, `NOMES_RECURSOS`) e save. Sistemas maiores têm autoload próprio: `Servicos` (quadro, `SERVICOS`), `Moradia` (aluguel, casa) e `Empresas` (catálogo `EMPRESAS`: empresa nova é uma entrada de dados, com melhorias cujo efeito também é dado). Cada um tem `novo_dia()`, `reiniciar()`, `salvar_em(dados)` e `carregar_de(dados)`, que o `Status` chama; eles vêm antes do `Status` na lista de autoloads. Regra de jogo nova entra no `Status` ou no módulo do assunto; cenas só chamam.
- Save em `user://save.json` (`salvar`/`carregar`), feito ao dormir, gravado num `.tmp` e trocado no fim para não corromper. Campo novo: ler com `dados.get(chave, padrão)` para saves antigos continuarem funcionando, e zerar em `reiniciar()`. Mudou o formato de uma chave: subir `SAVE_VERSAO` e converter em `_migrar_save`.
- Novo dia passa por `dormir()` e `renascer()`; o cochilo (`cochilar()`) pula horas de uma vez, então lógica que depende do relógio precisa funcionar com saltos.
- Objetos interagíveis: grupo `interactables` com `can_interact()` e `interact()`; o player interage com F.
- Menus: `CanvasLayer` com `process_mode = 3`, pausam a árvore ao abrir, Esc fecha. Copie o padrão de `scenes/ui/craft_menu.*`.
- Construções do modo B: entrada em `Status.CONSTRUCOES` (id igual ao do conhecimento) + cena em `scenes/world/`.
- Arte: indo de desenho em código (`_draw()`) para sprites; o que já virou sprite está marcado em `art/ARTE.md`. Imagem nova do ChatGPT entra por `tools/processar_arte.gd` (tira fundo e reduz). Personagens em 2×, mundo e chefe em 3× como o tileset do Kenney (`art/tiles/`). Filtro nearest é o padrão do projeto. Ícones do inventário ainda em `scenes/ui/item_slot.gd`.

## Convenções

- Nomes de variáveis, funções e comentários em português, ids sem acento (`tabua`, `minerio`); o nome com acento fica em `NOMES_RECURSOS`.
- Comentários explicam o porquê e o número escolhido (balanceamento).
- Uma versão do roadmap por vez; ideia nova vai para "Ideias para depois". Ao terminar algo, marcar no `ROADMAP.md`.
- Commit por coisa que funciona, mensagem em português no formato `vX.Y: o que mudou`. Inclua os `.uid` que o Godot gerar.
