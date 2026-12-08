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
#   SEMENTE=123  repete uma partida exata (sem ela, cada rodada é diferente)
#
# Não rode duas cópias ao mesmo tempo: elas dividem o mesmo arquivo de save.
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
# Combate: enquanto espera/anda, ataca slime que chegar perto. Com a espada,
# aceita limpar praga e caça slimes. Se morrer, vai buscar a lápide.
# Chefe: com a espada e vida cheia, enfrenta a Raiz Antiga (desvia das raízes
# e da varrida trocando de lugar). Antes dela, não minera nas colinas.
# Depois, com a fornalha, funde minério em barras antes de vender.
# Serraria: com o funcionário, deixa a madeira no estoque em vez de vender
# e recolhe o caixa sempre que passa para vender.
# Moradia: paga dívida de aluguel quando tem dinheiro; despejado, espera
# desmaiar. No fim compra a casa e constrói.

const VELOCIDADE = 200.0
const RESERVA_COMIDA = 20  # dinheiro que ele não gasta em conhecimento
const OBJETIVOS = ["mesa_trabalho", "build_mesa", "machado_pedra", "craft_machado", "picareta", "craft_picareta", "espada_pedra", "craft_espada", "raiz", "foice", "craft_foice", "carroca", "craft_carroca", "fornalha", "build_fornalha", "serraria", "build_serraria", "contratar", "comprar_casa", "build_casa", "fornecedor", "galpao", "contratar2", "segunda_serra", "bau", "build_bau", "cama_boa", "juntar_dinheiro"]

var s  # Status (autoload)
var sv  # Servicos (autoload)
var mo  # Moradia (autoload)
var em  # Empresas (autoload)
var main
var player
var bed
var shop_menu
var school_menu
var build
var actors
var mesa = null
var fornalha = null
var serraria = null
var raiz = null
var tentativas_raiz: int = 0
var quadro_menu
var imobiliaria_menu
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
var mortes: int = 0
var golpes_levados: int = 0
var slimes_mortos: int = 0

# Por dia
var fome_min_dia: float = 100.0
var ganho_dia: int = 0
var gasto_comida_dia: int = 0
var cochilos_dia: int = 0
var servicos_dia: int = 0  # dinheiro ganho com serviços no dia
var serraria_dia: int = 0  # caixa da serraria recolhido no dia
var salarios: int = 0
var gasto_melhorias: int = 0
var mochila_cheia: int = 0  # vezes que parou de coletar por falta de espaço

func _initialize():
	var escala = OS.get_environment("ESCALA")
	Engine.time_scale = float(escala) if escala != "" else 20.0
	var d = OS.get_environment("DIAS")
	max_dias = int(d) if d != "" else 15
	var semente = OS.get_environment("SEMENTE")
	seed(int(semente) if semente != "" else int(Time.get_unix_time_from_system() * 1000) % 1000000)

	s = root.get_node("Status")
	sv = root.get_node("Servicos")
	mo = root.get_node("Moradia")
	em = root.get_node("Empresas")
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
	imobiliaria_menu = actors.get_node("Realty/RealtyMenu")
	lote = main.get_node("World/Lote")
	raiz = actors.get_node("RaizAntiga")
	s.aviso.connect(func(t):
		if "luguel" in t or "Despej" in t or "Casa" in t:
			evento(t))
	s.morreu.connect(func():
		mortes += 1
		evento("MORREU (%s)" % ("fome" if s.fome <= 0 else "slime")))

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
	log_linhas.append("[%s] %s  (vida %d, fome %d, energia %d, $%d, mad %d, ped %d, min %d)" % [
		hora(), t, s.vida, s.fome, s.energia, s.dinheiro, s.recursos.madeira, s.recursos.pedra, s.recursos.minerio])

# Espera o tempo passar, se defendendo de slimes que chegarem perto
func esperar(seg: float):
	var timer = create_timer(seg)
	var vida_antes = s.vida
	while timer.time_left > 0.0:
		await physics_frame
		if not paused:
			defender()
	while paused:  # menu, sono, desmaio ou morte
		await process_frame
	if s.vida < vida_antes - 5:
		golpes_levados += 1

func slime_mais_perto(raio: float):
	var melhor = null
	for sl in get_nodes_in_group("inimigos"):
		if sl.is_queued_for_deletion():
			continue
		var d = player.global_position.distance_to(sl.global_position)
		if d < raio:
			raio = d
			melhor = sl
	return melhor

func defender():
	var sl = slime_mais_perto(player.ATAQUE_ALCANCE - 4)
	if sl:
		player.olhando = player.global_position.direction_to(sl.global_position)
		player.atacar()
		if sl.is_queued_for_deletion():
			slimes_mortos += 1

func andar(pos: Vector2):
	var v = VELOCIDADE * (s.VELOCIDADE_CARROCA if s.montado else 1.0)
	var dist = player.global_position.distance_to(pos)
	await esperar(dist / v)
	s.puxar_carroca(dist)
	player.global_position = pos

func perto_de(n: Node2D) -> Vector2:
	return n.global_position + Vector2(0, 30)

# Quita a dívida do aluguel se der, sem passar fome
func pagar_aluguel():
	if mo.divida == 0 or s.dinheiro < mo.divida + RESERVA_COMIDA:
		return
	await andar(perto_de(imobiliaria_menu.get_parent()))
	imobiliaria_menu.pagar()
	if mo.divida == 0:
		evento("Pagou a dívida do aluguel")

func usar_cama():
	await pagar_aluguel()
	if mo.despejado:
		return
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
		"craft_espada": return s.FERRAMENTAS.espada_pedra.custo
		"build_fornalha": return s.CONSTRUCOES.fornalha.custo
		"build_serraria": return s.CONSTRUCOES.serraria.custo
		"build_casa": return s.CONSTRUCOES.casa.custo
		"build_bau": return s.CONSTRUCOES.bau.custo
	return {}

func tentar_objetivo():
	match alvo():
		"mesa_trabalho", "machado_pedra", "picareta", "espada_pedra", "foice", "carroca", "fornalha", "serraria":
			if s.dinheiro >= s.CONHECIMENTOS[alvo()].preco + RESERVA_COMIDA:
				await andar(perto_de(school_menu.get_parent()))
				school_menu.comprar(alvo())
				if s.sabe(alvo()):
					avancar("aprendeu " + alvo())
		"build_mesa":
			if s.tem_recursos(s.CONSTRUCOES.mesa_trabalho.custo):
				mesa = await construir("mesa_trabalho", Vector2(264, 528))
				if mesa:
					avancar("construiu mesa")
		"build_fornalha":
			if s.tem_recursos(s.CONSTRUCOES.fornalha.custo):
				fornalha = await construir("fornalha", Vector2(168, 480))
				if fornalha:
					avancar("construiu fornalha")
		"build_serraria":
			if s.tem_recursos(s.CONSTRUCOES.serraria.custo):
				serraria = await construir("serraria", Vector2(360, 576))
				if serraria:
					avancar("construiu serraria")
		"contratar":
			await contratar("contratou funcionário")
		"contratar2":
			await contratar("contratou o segundo funcionário")
		"fornecedor", "galpao", "segunda_serra":
			var preco = em.info("serraria").melhorias[alvo()].preco
			if s.dinheiro >= preco + reserva_dinheiro():
				await andar(perto_de(serraria))
				serraria.get_node("SawmillMenu").comprar_melhoria(alvo())
				if em.tem_melhoria("serraria", alvo()):
					gasto_melhorias += preco
					avancar("comprou " + alvo())
		"comprar_casa":
			if s.dinheiro >= mo.CASA_PRECO + mo.aluguel_valor + RESERVA_COMIDA and mo.divida == 0:
				await andar(perto_de(imobiliaria_menu.get_parent()))
				imobiliaria_menu.comprar()
				if mo.casa_comprada:
					avancar("comprou a casa")
		"build_casa":
			if s.tem_recursos(s.CONSTRUCOES.casa.custo):
				if await construir("casa", Vector2(72, 720)):
					avancar("construiu a casa")
		"bau", "cama_boa":
			var preco = mo.MELHORIAS_CASA[alvo()].preco
			if s.dinheiro >= preco + reserva_dinheiro():
				await andar(perto_de(imobiliaria_menu.get_parent()))
				imobiliaria_menu.comprar_melhoria(alvo())
				if mo.tem_melhoria(alvo()):
					gasto_melhorias += preco
					avancar("comprou " + alvo())
		"build_bau":
			if s.tem_recursos(s.CONSTRUCOES.bau.custo):
				if await construir("bau", Vector2(200, 720)):
					avancar("construiu o baú")
		"raiz":
			await lutar_raiz()
		"craft_machado", "craft_picareta", "craft_foice", "craft_carroca", "craft_espada":
			var id = {"craft_machado": "machado_pedra", "craft_picareta": "picareta",
				"craft_foice": "foice", "craft_carroca": "carroca", "craft_espada": "espada_pedra"}[alvo()]
			if s.tem_recursos(s.FERRAMENTAS[id].custo):
				await andar(perto_de(mesa))
				mesa.get_node("CraftMenu").fabricar(id)
				if s.tem_ferramenta(id):
					avancar("fabricou " + id)

# Melhoria só com o que sobra além de comida, 2 dias de salário e o próximo aluguel
func reserva_dinheiro() -> int:
	return RESERVA_COMIDA + em.salarios("serraria") * 2 + (0 if mo.casa_construida else mo.aluguel_valor)

func contratar(marco: String):
	var est = em.estado("serraria")
	var salario = em.info("serraria").salario
	if s.dinheiro >= salario * (est.funcionarios + 2) + RESERVA_COMIDA:
		var antes = est.funcionarios
		await andar(perto_de(serraria))
		serraria.get_node("SawmillMenu").contratar()
		if est.funcionarios > antes:
			salarios += salario
			avancar(marco)

func construir(id: String, pos: Vector2):
	await andar(pos + Vector2(0, -60))
	build._entrar()
	build._escolha = build._opcoes.find(id)
	build._trocar(0)
	build.set_process(false)  # a fantasma não segue o mouse
	build._fantasma.global_position = pos
	await physics_frame
	build._motivo = build._checar_lugar()
	var antes = actors.get_child_count()
	build._colocar()
	build._sair()
	build.set_process(true)
	if actors.get_child_count() > antes:
		return actors.get_child(actors.get_child_count() - 1)
	evento("Falhou ao construir %s: %s" % [id, build._motivo])
	return null

# ---------- chefe ----------

# Luta com a Raiz Antiga. Fica a leste dela, alternando entre dois lugares ao
# alcance da espada; quando uma raiz marca o chão perto, troca de lugar; na
# varrida, se afasta e volta. Com pouca vida, foge (ela se recupera).
func lutar_raiz():
	if s.raiz_derrotada:
		avancar("derrotou a Raiz Antiga")
		return
	if s.vida < 90 or s.energia < 20 or s.hora > s.HORA_PODE_DORMIR - 180:
		return
	tentativas_raiz += 1
	evento("Enfrentando a Raiz Antiga (tentativa %d)" % tentativas_raiz)
	var centro = raiz.global_position
	var lugares = [centro + Vector2(55, -30), centro + Vector2(55, 35)]
	var longe = centro + Vector2(130, 0)
	var i = 0
	await andar(lugares[0])
	var limite = create_timer(60.0)
	while is_instance_valid(raiz) and not raiz.is_queued_for_deletion() and not s.morto and limite.time_left > 0.0:
		if s.vida < 30:
			evento("Fugiu da Raiz Antiga (vida %d)" % s.vida)
			await andar(centro + Vector2(700, 0))
			return
		if raiz._varrida_aviso > 0.0:
			player.global_position = longe
		else:
			var ameaca = false
			for r in raiz._raizes:
				if r.t > 0.0 and r.pos.distance_to(player.global_position) < raiz.RAIZ_RAIO + 14:
					ameaca = true
			if ameaca or player.global_position == longe:
				if ameaca:
					i = 1 - i
				player.global_position = lugares[i]
			player.olhando = player.global_position.direction_to(centro)
			player.atacar()
		await physics_frame
	while paused:
		await process_frame
	if s.raiz_derrotada:
		avancar("derrotou a Raiz Antiga")

# ---------- coleta ----------

func com_bonus(n) -> bool:
	return n.ferramenta != "" and s.tem_ferramenta(n.ferramenta) and not n.exige_ferramenta

func custo_energia(n) -> float:
	return n.energy_cost * n.BONUS_ENERGIA if com_bonus(n) else n.energy_cost

func pode_coletar(n) -> bool:
	return n.available and s.espaco(n.resource_type) > 0 		and not (n.exige_ferramenta and not s.tem_ferramenta(n.ferramenta))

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
		if n.global_position.x < -400 and not s.raiz_derrotada:
			continue  # colinas fechadas
		var valor = s.PRECOS_VENDA[n.resource_type] * n.amount * (n.BONUS_QUANTIDADE if com_bonus(n) else 1)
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
	for id in sv.servicos_do_dia.duplicate():
		var info = sv.SERVICOS[id]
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
	if sv.servico_ativo == "" and "capinar_lote" in sv.servicos_do_dia:
		await andar(perto_de(quadro_menu.get_parent()))
		quadro_menu.aceitar("capinar_lote")
		evento("Aceitou capinar lote")
	if sv.servico_ativo != "capinar_lote":
		return
	for tufo in lote.get_children():
		if not tufo.visible or s.energia < sv.MATO_ENERGIA + 2:
			continue
		await andar(tufo.global_position + Vector2(0, 20))
		var antes = s.dinheiro
		tufo.interact()
		registrar_servico("capinar_lote", antes)

# Com a carroça: pega uma entrega do quadro, vai até a caixa e volta a pé
func entregar_pacotes():
	if not s.tem_ferramenta("carroca") or sv.servico_ativo != "" or s.energia < 25:
		return
	for id in sv.servicos_do_dia.duplicate():
		if sv.SERVICOS[id].tipo != "entrega" or s.hora > s.HORA_PODE_DORMIR - 120:
			continue
		await andar(perto_de(quadro_menu.get_parent()))
		quadro_menu.aceitar(id)
		if sv.servico_ativo != id:
			continue
		s.montado = true
		var inicio = s.hora
		for caixa in get_nodes_in_group("caixas_correio"):
			if caixa.destino == sv.SERVICOS[id].destino:
				await andar(perto_de(caixa))
				var antes = s.dinheiro
				caixa.interact()
				registrar_servico(id, antes)
		await andar(perto_de(quadro_menu.get_parent()))
		s.montado = false
		evento("Entrega ida e volta: %d min de jogo" % int(s.hora - inicio))
		return

# Morreu: vai até cada lápide e pega tudo de volta
func recuperar_lapides():
	for n in main.get_node("World/Lapides")._nos.duplicate():
		if is_instance_valid(n) and not n.is_queued_for_deletion():
			await andar(n.global_position + Vector2(0, 20))
			if is_instance_valid(n) and not n.is_queued_for_deletion():
				n.interact()
				evento("Recuperou a lápide")

# Com a espada: aceita limpar praga e vai atrás dos slimes até acabar
func cacar_slimes():
	if not s.tem_ferramenta("espada_pedra") or s.vida < 50:
		return
	if sv.servico_ativo == "" and "limpar_praga" in sv.servicos_do_dia:
		await andar(perto_de(quadro_menu.get_parent()))
		quadro_menu.aceitar("limpar_praga")
		evento("Aceitou limpar praga")
	if sv.servico_ativo != "limpar_praga":
		return
	var tentativas = 0
	while sv.servico_ativo == "limpar_praga" and s.vida >= 35 and tentativas < 20 and not s.morto:
		tentativas += 1
		var sl = slime_mais_perto(INF)
		if sl == null:
			await esperar(5.0)
			continue
		await andar(sl.global_position + Vector2(-30, 0))
		await esperar(1.5)  # luta (defender() ataca o que estiver perto)
	if sv.servico_ativo == "" and not "limpar_praga" in sv.servicos_do_dia:
		servicos_feitos["limpar_praga"] = servicos_feitos.get("limpar_praga", 0) + 1
		servicos_dia += sv.SERVICOS.limpar_praga.pagamento
		evento("Serviço: limpar_praga")

# ---------- loja ----------

# Fornalha: funde o minério que sobra da reserva em barras (valem mais)
func fundir():
	if fornalha == null:
		return
	var custo = s.FUNDIR_CUSTO
	if s.recursos.minerio - reserva().get("minerio", 0) < custo.minerio or s.recursos.madeira < custo.madeira:
		return
	await andar(perto_de(fornalha))
	while s.recursos.minerio - reserva().get("minerio", 0) >= custo.minerio and s.recursos.madeira >= custo.madeira:
		if not s.fundir():
			return
		coletas["barra_ferro"] = coletas.get("barra_ferro", 0) + 1

# Com funcionário: madeira vai para o estoque; recolhe o caixa
func cuidar_serraria():
	if serraria == null or em.estado("serraria").funcionarios == 0:
		return
	await andar(perto_de(serraria))
	if reserva().get("madeira", 0) == 0:
		em.depositar("serraria")
	var caixa = em.recolher_caixa("serraria")
	serraria_dia += caixa
	ganho_dia += caixa

func vender_sobras():
	await entregar_encomendas()
	await fundir()
	await cuidar_serraria()
	await andar(perto_de(shop_menu.get_parent()))
	for t in s.recursos:
		var sobra = s.recursos[t] - reserva().get(t, 0)
		if sobra > 0:
			var antes = s.dinheiro
			shop_menu.vender(t, sobra)
			ganho_dia += s.dinheiro - antes
	await pagar_aluguel()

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
	serraria_dia = 0
	var esperas_antes = esperas

	while s.hora < s.HORA_PODE_DORMIR and not s.morto and s.dia == dia:
		fome_min_dia = min(fome_min_dia, s.fome)
		await cuidar_da_fome()
		await recuperar_lapides()
		await tentar_objetivo()
		await cacar_slimes()
		await capinar()
		await entregar_pacotes()
		var n = escolher_no()
		if n == null and s.recursos.values().any(func(q): return q >= s.LIMITE_CARREGAR):
			mochila_cheia += 1
			await vender_sobras()  # mochila cheia: vende o que não está reservado
			n = escolher_no()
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
		"objetivo": alvo(), "servicos": servicos_dia, "serraria": serraria_dia,
		"estoque": em.estado("serraria").estoque,
	})
	if not s.morto and s.dia == dia:
		var tinha = em.estado("serraria").funcionarios
		var a_pagar = em.salarios("serraria")
		await usar_cama()
		if mo.despejado and s.dia == dia:
			evento("Despejado: sem cama, espera desmaiar")
			while s.dia == dia:
				await esperar(5.0)
		if tinha > 0 and em.estado("serraria").funcionarios == tinha:
			salarios += a_pagar
		elif tinha > 0:
			evento("Funcionário foi embora (sem salário)")

func relatorio():
	print("semente: ", OS.get_environment("SEMENTE") if OS.get_environment("SEMENTE") != "" else "aleatória")
	print("===== EVENTOS =====")
	for l in log_linhas:
		print(l)
	print("===== DIAS =====")
	print("dia | $ no fim | vendeu | serraria (líquido) | estoque | serviços | comida | fome mín | cochilos | parado(s) | próximo objetivo")
	for d in dias:
		print("%3d | %8d | %6d | %18d | %7d | %8d | %6d | %8d | %8d | %9d | %s" % [
			d.dia, d.dinheiro, d.ganho, d.serraria, d.estoque, d.servicos, d.comida, d.fome_min, d.cochilos, d.espera, d.objetivo])
	print("===== MARCOS =====")
	for m in marcos:
		print(m, ": ", marcos[m])
	print("serviços: ", servicos_feitos)
	print("coletas: ", coletas, "  dia final: ", s.dia)
	print("Raiz Antiga: %s em %d tentativa(s)" % ["derrotada" if s.raiz_derrotada else "viva", tentativas_raiz])
	print("moradia: %s, dívida $%d" % [mo.moradia_texto(), mo.divida])
	var est = em.estado("serraria")
	print("serraria: salários pagos $%d, funcionários %d, melhorias %s ($%d)" % [salarios, est.funcionarios, est.melhorias, gasto_melhorias])
	print("casa: melhorias %s, baú %s; mochila cheia %d vezes" % [mo.melhorias, mo.bau, mochila_cheia])
	print("combate: mortes %d, vezes que apanhou %d, slimes derrotados %d" % [mortes, golpes_levados, slimes_mortos])
