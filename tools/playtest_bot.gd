extends SceneTree

# Robô de playtest: joga sozinho usando os nós e funções reais do jogo, com
# o tempo acelerado, e imprime um relatório (eventos, resumo por dia, marcos).
#
# Como rodar (na pasta do projeto, ajuste o caminho do Godot):
#   Godot_v4.7.2-stable_win64_console.exe --headless --fixed-fps 60 --path . -s tools/playtest_bot.gd
#
# Opções por variável de ambiente:
#   DIAS=15      quantos dias jogar (padrão 15)
#   ESCALA=20    aceleração do tempo (padrão 20)
#
# O save do jogador é guardado antes e devolvido no fim: o robô não estraga
# a sua partida.
#
# Simplificações: andar é simulado esperando distância / velocidade e depois
# reposicionando o player (não desvia de obstáculos). O robô segue sempre a
# mesma estratégia: mesa -> machado -> picareta -> foice -> carroça -> juntar dinheiro.
# Serviços do quadro: entrega encomendas antes de vender na loja e, com a
# foice, aceita e faz o capinar lote sempre que aparece; com a carroça,
# faz as entregas (sobe na carroça, vai até a caixa, desce ao voltar).

const VELOCIDADE = 200.0
const RESERVA_COMIDA = 20  # dinheiro que ele não gasta em conhecimento
const OBJETIVOS = ["mesa_trabalho", "build_mesa", "machado_pedra", "craft_machado", "picareta", "craft_picareta", "foice", "craft_foice", "carroca", "craft_carroca", "juntar_dinheiro"]

var s  # Status (autoload)
var main
var player
var bed
var shop_menu
var school_menu
var build
var actors
var mesa = null
var quadro_menu
var lote

var max_dias: int = 15
var save_original = null  # conteúdo do save do jogador, para devolver no fim

var log_linhas: Array = []
var dias: Array = []
var etapa: int = 0
var marcos: Dictionary = {}
var coletas: Dictionary = {}
var esperas: float = 0.0
var servicos_feitos: Dictionary = {}  # id -> quantas vezes

# Por dia
var fome_min_dia: float = 100.0
var ganho_dia: int = 0
var gasto_comida_dia: int = 0
var cochilos_dia: int = 0
var servicos_dia: int = 0  # dinheiro ganho com serviços no dia

func _initialize():
	var escala = OS.get_environment("ESCALA")
	Engine.time_scale = float(escala) if escala != "" else 20.0
	var d = OS.get_environment("DIAS")
	max_dias = int(d) if d != "" else 15

	s = root.get_node("Status")
	await process_frame  # deixa o Status terminar o _ready (que carrega o save)
	_guardar_save()
	s.reiniciar()

	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	actors = main.get_node("World/Actors")
	player = actors.get_node("Player")
	bed = actors.get_node("Bed")
	shop_menu = actors.get_node("Shop/ShopMenu")
	school_menu = actors.get_node("School/SchoolMenu")
	build = main.get_node("World/BuildMode")
	quadro_menu = actors.get_node("JobBoard/JobBoardMenu")
	lote = main.get_node("World/Lote")
	s.morreu.connect(func(): evento("MORREU de fome"))

	evento("Começo")
	while s.dia <= max_dias and not s.morto:
		await jogar_dia()
	relatorio()
	_devolver_save()
	quit()

# ---------- save do jogador ----------

func _guardar_save():
	if FileAccess.file_exists(s.SAVE_PATH):
		save_original = FileAccess.get_file_as_string(s.SAVE_PATH)
	s.apagar_save()

func _devolver_save():
	s.apagar_save()
	if save_original != null:
		FileAccess.open(s.SAVE_PATH, FileAccess.WRITE).store_string(save_original)

# ---------- utilidades ----------

func hora() -> String:
	return "D%d %s" % [s.dia, s.hora_texto()]

func evento(t: String):
	log_linhas.append("[%s] %s  (fome %d, energia %d, $%d, mad %d, ped %d, min %d)" % [
		hora(), t, s.fome, s.energia, s.dinheiro, s.recursos.madeira, s.recursos.pedra, s.recursos.minerio])

func esperar(seg: float):
	await create_timer(seg).timeout
	while paused and not s.morto:  # menu, sono ou desmaio
		await process_frame

func andar(pos: Vector2):
	var v = VELOCIDADE * (s.VELOCIDADE_CARROCA if s.montado else 1.0)
	var dist = player.global_position.distance_to(pos)
	await esperar(dist / v)
	s.puxar_carroca(dist)
	player.global_position = pos

func perto_de(n: Node2D) -> Vector2:
	return n.global_position + Vector2(0, 30)

func usar_cama():
	await andar(perto_de(bed))
	bed.interact()
	await process_frame
	while bed.get_node("SleepScreen").sleeping:
		await process_frame
	await process_frame

# ---------- objetivos ----------

func alvo() -> String:
	return OBJETIVOS[etapa]

func avancar(nome: String):
	marcos[nome] = hora()
	evento("MARCO: " + nome)
	etapa += 1

# Recursos que o objetivo atual precisa guardar (não vende)
func reserva() -> Dictionary:
	match alvo():
		"build_mesa": return s.CONSTRUCOES.mesa_trabalho.custo
		"craft_machado": return s.FERRAMENTAS.machado_pedra.custo
		"craft_picareta": return s.FERRAMENTAS.picareta.custo
		"craft_foice": return s.FERRAMENTAS.foice.custo
		"craft_carroca": return s.FERRAMENTAS.carroca.custo
	return {}

func tentar_objetivo():
	match alvo():
		"mesa_trabalho", "machado_pedra", "picareta", "foice", "carroca":
			if s.dinheiro >= s.CONHECIMENTOS[alvo()].preco + RESERVA_COMIDA:
				await andar(perto_de(school_menu.get_parent()))
				school_menu.comprar(alvo())
				if s.sabe(alvo()):
					avancar("aprendeu " + alvo())
		"build_mesa":
			if s.tem_recursos(s.CONSTRUCOES.mesa_trabalho.custo):
				var pos = Vector2(264, 528)
				await andar(pos + Vector2(0, -60))
				build._entrar()
				build.set_process(false)  # a fantasma não segue o mouse
				build._fantasma.global_position = pos
				await physics_frame
				build._motivo = build._checar_lugar()
				var antes = actors.get_child_count()
				build._colocar()
				build._sair()
				build.set_process(true)
				if actors.get_child_count() > antes:
					mesa = actors.get_child(actors.get_child_count() - 1)
					avancar("construiu mesa")
				else:
					evento("Falhou ao construir: " + build._motivo)
		"craft_machado", "craft_picareta", "craft_foice", "craft_carroca":
			var id = {"craft_machado": "machado_pedra", "craft_picareta": "picareta",
				"craft_foice": "foice", "craft_carroca": "carroca"}[alvo()]
			if s.tem_recursos(s.FERRAMENTAS[id].custo):
				await andar(perto_de(mesa))
				mesa.get_node("CraftMenu").fabricar(id)
				if s.tem_ferramenta(id):
					avancar("fabricou " + id)

# ---------- coleta ----------

func com_bonus(n) -> bool:
	return n.ferramenta != "" and s.tem_ferramenta(n.ferramenta) and not n.exige_ferramenta

func custo_energia(n) -> float:
	return n.energy_cost / 2.0 if com_bonus(n) else n.energy_cost

func pode_coletar(n) -> bool:
	return n.available and not (n.exige_ferramenta and not s.tem_ferramenta(n.ferramenta))

# Prioridade: o que a reserva precisa; senão o que rende mais dinheiro por energia
func escolher_no():
	var precisa = []
	for t in reserva():
		if s.recursos[t] < reserva()[t]:
			precisa.append(t)
	var melhor = null
	var melhor_nota = -INF
	for n in actors.get_children():
		if n.get("resource_type") == null or not pode_coletar(n):
			continue
		var valor = s.PRECOS_VENDA[n.resource_type] * n.amount * (2 if com_bonus(n) else 1)
		var nota = valor / custo_energia(n)
		if n.resource_type in precisa:
			nota += 100
		nota -= player.global_position.distance_to(n.global_position) / 2000.0
		if nota > melhor_nota:
			melhor_nota = nota
			melhor = n
	return melhor

func coletar(n):
	await andar(perto_de(n))
	var antes = s.recursos[n.resource_type]
	n.interact()
	coletas[n.resource_type] = coletas.get(n.resource_type, 0) + s.recursos[n.resource_type] - antes

# ---------- serviços ----------

func registrar_servico(id: String, antes: int):
	if s.dinheiro > antes:
		servicos_feitos[id] = servicos_feitos.get(id, 0) + 1
		servicos_dia += s.dinheiro - antes
		evento("Serviço: " + id)

# Entrega as encomendas do dia que dá para pagar sem mexer na reserva
func entregar_encomendas():
	for id in s.servicos_do_dia.duplicate():
		var info = s.SERVICOS[id]
		if info.tipo != "encomenda":
			continue
		var pode = true
		for t in info.pede:
			if s.recursos[t] - reserva().get(t, 0) < info.pede[t]:
				pode = false
		if pode:
			await andar(perto_de(quadro_menu.get_parent()))
			var antes = s.dinheiro
			quadro_menu.entregar(id)
			registrar_servico(id, antes)

# Com a foice: aceita o capinar se estiver no quadro e corta o que der
func capinar():
	if not s.tem_ferramenta("foice"):
		return
	if s.servico_ativo == "" and "capinar_lote" in s.servicos_do_dia:
		await andar(perto_de(quadro_menu.get_parent()))
		quadro_menu.aceitar("capinar_lote")
		evento("Aceitou capinar lote")
	if s.servico_ativo != "capinar_lote":
		return
	for tufo in lote.get_children():
		if not tufo.visible or s.energia < s.MATO_ENERGIA + 2:
			continue
		await andar(tufo.global_position + Vector2(0, 20))
		var antes = s.dinheiro
		tufo.interact()
		registrar_servico("capinar_lote", antes)

# Com a carroça: pega uma entrega do quadro, vai até a caixa e volta a pé
func entregar_pacotes():
	if not s.tem_ferramenta("carroca") or s.servico_ativo != "" or s.energia < 25:
		return
	for id in s.servicos_do_dia.duplicate():
		if s.SERVICOS[id].tipo != "entrega" or s.hora > s.HORA_PODE_DORMIR - 120:
			continue
		await andar(perto_de(quadro_menu.get_parent()))
		quadro_menu.aceitar(id)
		if s.servico_ativo != id:
			continue
		s.montado = true
		var inicio = s.hora
		for caixa in get_nodes_in_group("caixas_correio"):
			if caixa.destino == s.SERVICOS[id].destino:
				await andar(perto_de(caixa))
				var antes = s.dinheiro
				caixa.interact()
				registrar_servico(id, antes)
		await andar(perto_de(quadro_menu.get_parent()))
		s.montado = false
		evento("Entrega ida e volta: %d min de jogo" % int(s.hora - inicio))
		return

# ---------- loja ----------

func vender_sobras():
	await entregar_encomendas()
	await andar(perto_de(shop_menu.get_parent()))
	for t in s.recursos:
		var sobra = s.recursos[t] - reserva().get(t, 0)
		if sobra > 0:
			var antes = s.dinheiro
			shop_menu.vender(t, sobra)
			ganho_dia += s.dinheiro - antes

# Come até a fome passar de `meta`, se o dinheiro deixar (já na loja)
func comer_ate(meta: float):
	while s.fome < meta:
		var comida = shop_menu.COMIDAS[1] if meta - s.fome >= 35 else shop_menu.COMIDAS[0]
		if s.dinheiro < comida.preco:
			comida = shop_menu.COMIDAS[0]
		if s.dinheiro < comida.preco:
			evento("Sem dinheiro para comer")
			return
		shop_menu.comprar(comida)
		gasto_comida_dia += comida.preco

func cuidar_da_fome():
	if s.fome < 25:
		await vender_sobras()
		comer_ate(50)

# ---------- um dia ----------

func jogar_dia():
	var dia = s.dia
	fome_min_dia = s.fome
	ganho_dia = 0
	gasto_comida_dia = 0
	cochilos_dia = 0
	servicos_dia = 0
	var esperas_antes = esperas

	while s.hora < s.HORA_PODE_DORMIR and not s.morto and s.dia == dia:
		fome_min_dia = min(fome_min_dia, s.fome)
		await cuidar_da_fome()
		await tentar_objetivo()
		await capinar()
		await entregar_pacotes()
		var n = escolher_no()
		if n == null:
			esperas += 5.0
			await esperar(5.0)
			continue
		if s.energia < custo_energia(n) + 2:
			# Sem energia: vende, come se precisar e cochila
			await vender_sobras()
			await tentar_objetivo()
			if s.fome < 50:
				comer_ate(60)
			if s.pode_cochilar():
				evento("Cochilou")
				cochilos_dia += 1
				await usar_cama()
			else:
				await esperar(5.0)
			continue
		await coletar(n)

	if not s.morto and s.dia == dia:
		# Fim do dia: vende, come para aguentar a noite e dorme
		await vender_sobras()
		await tentar_objetivo()
		await andar(perto_de(shop_menu.get_parent()))
		comer_ate(45)  # dormir tira 20 de fome
		fome_min_dia = min(fome_min_dia, s.fome)

	dias.append({
		"dia": dia, "dinheiro": s.dinheiro, "fome_min": fome_min_dia, "ganho": ganho_dia,
		"comida": gasto_comida_dia, "cochilos": cochilos_dia, "espera": esperas - esperas_antes,
		"objetivo": alvo(), "servicos": servicos_dia,
	})
	if not s.morto and s.dia == dia:
		await usar_cama()

func relatorio():
	print("===== EVENTOS =====")
	for l in log_linhas:
		print(l)
	print("===== DIAS =====")
	print("dia | $ no fim | vendeu | serviços | comida | fome mín | cochilos | parado(s) | próximo objetivo")
	for d in dias:
		print("%3d | %8d | %6d | %8d | %6d | %8d | %8d | %9d | %s" % [
			d.dia, d.dinheiro, d.ganho, d.servicos, d.comida, d.fome_min, d.cochilos, d.espera, d.objetivo])
	print("===== MARCOS =====")
	for m in marcos:
		print(m, ": ", marcos[m])
	print("serviços: ", servicos_feitos)
	print("coletas: ", coletas, "  morreu: ", s.morto, "  dia final: ", s.dia)
