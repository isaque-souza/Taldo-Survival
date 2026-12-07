extends Node

# Quadro de serviços (autoload Servicos): o que o quadro oferece no dia,
# o serviço aceito e o progresso dele. Dinheiro, recursos e relógio ficam no Status.

# Os serviços do quadro mudaram (aceitou, concluiu, novo dia...)
signal servicos_mudaram

# Cada dia o quadro sorteia SERVICOS_POR_DIA deles,
# só entre os que o jogador já pode fazer (conhecimento em "exige").
# tipo "encomenda": entrega os recursos de "pede" no quadro e recebe na hora.
# tipo "capinar": aceita no quadro, corta todo o mato do lote e recebe ao terminar.
# tipo "entrega": aceita no quadro, leva o pacote até a caixa de correio
# "destino" até as 18:00 e recebe lá. Passou do prazo, o serviço falha.
# tipo "praga": aceita no quadro, derrota PRAGA_SLIMES slimes e recebe ao terminar.
# "exige" com id de ferramenta pede a ferramenta pronta; senão, o conhecimento.
# "colinas": true só aparece depois de derrotar a Raiz Antiga.
# O pagamento de encomenda fica acima do que a loja paga pelos mesmos recursos.
const SERVICOS_POR_DIA = 3
const SERVICOS = {
	"encomenda_madeira": {
		"nome": "Encomenda: 10 madeiras", "tipo": "encomenda", "exige": "",
		"pede": {"madeira": 10}, "pagamento": 55,  # loja: $40
	},
	"encomenda_pedra": {
		"nome": "Encomenda: 8 pedras", "tipo": "encomenda", "exige": "",
		"pede": {"pedra": 8}, "pagamento": 65,  # loja: $48
	},
	"encomenda_minerio": {
		"nome": "Encomenda: 3 minérios", "tipo": "encomenda", "exige": "picareta",
		"pede": {"minerio": 3}, "pagamento": 120,  # loja: $90
		"colinas": true,  # o minério só existe depois da Raiz Antiga
	},
	"capinar_lote": {
		"nome": "Capinar o lote", "tipo": "capinar", "exige": "foice",
		"pagamento": 70,
	},
	"entrega_leste": {
		"nome": "Entrega: sítio do leste", "tipo": "entrega", "exige": "carroca",
		"destino": "leste", "pagamento": 25,
	},
	"entrega_sul": {
		"nome": "Entrega: casa do sul", "tipo": "entrega", "exige": "carroca",
		"destino": "sul", "pagamento": 30,
	},
	"entrega_norte": {
		"nome": "Entrega: vila do norte", "tipo": "entrega", "exige": "carroca",
		"destino": "norte", "pagamento": 40,
	},
	"limpar_praga": {
		"nome": "Limpar a praga de slimes", "tipo": "praga", "exige": "espada_pedra",
		"pagamento": 90,
	},
}
const NOMES_DESTINOS = {"leste": "Sítio do leste", "sul": "Casa do sul", "norte": "Vila do norte"}
# Tufos de mato no lote e energia por tufo (8 × 3 = 24 de energia por serviço)
const MATO_TUFOS = 8
const MATO_ENERGIA = 3.0
const PRAGA_SLIMES = 4

# Ids dos serviços oferecidos hoje no quadro (os concluídos saem da lista)
var servicos_do_dia: Array = []
# Serviço aceito e ainda não terminado ("" = nenhum). Encomenda não precisa aceitar.
var servico_ativo: String = ""
# Tufos de mato que faltam cortar no lote (0 = lote limpo)
var mato_restante: int = 0
# Slimes que faltam no serviço de limpar praga
var slimes_restantes: int = 0

func pode_fazer_servico(id: String) -> bool:
	if SERVICOS[id].get("colinas", false) and not Status.raiz_derrotada:
		return false
	var exige = SERVICOS[id].exige
	if exige == "":
		return true
	return Status.tem_ferramenta(exige) if Status.FERRAMENTAS.has(exige) else Status.sabe(exige)

# Novo dia: sorteia os serviços entre os liberados. O ativo continua na lista.
func sortear_servicos():
	var livres = []
	for id in SERVICOS:
		if pode_fazer_servico(id) and id != servico_ativo:
			livres.append(id)
	livres.shuffle()
	servicos_do_dia.clear()
	if servico_ativo != "":
		servicos_do_dia.append(servico_ativo)
	for id in livres:
		if servicos_do_dia.size() >= SERVICOS_POR_DIA:
			break
		servicos_do_dia.append(id)
	servicos_mudaram.emit()

# Encomenda: entrega os recursos e recebe na hora
func entregar_encomenda(id: String) -> bool:
	if not id in servicos_do_dia or not Status.gastar_recursos(SERVICOS[id].pede):
		return false
	_concluir(id)
	return true

# Capinar, entrega e praga: aceita no quadro. Um serviço aceito por vez.
# Entrega só antes das 18:00, que é o prazo.
func aceitar_servico(id: String) -> bool:
	if servico_ativo != "" or not id in servicos_do_dia or not pode_fazer_servico(id):
		return false
	var tipo = SERVICOS[id].tipo
	if tipo == "entrega" and Status.hora >= Status.HORA_PODE_DORMIR:
		return false
	servico_ativo = id
	if tipo == "capinar":
		mato_restante = MATO_TUFOS
	elif tipo == "praga":
		slimes_restantes = PRAGA_SLIMES
	servicos_mudaram.emit()
	return true

# Um tufo cortado. O último conclui o serviço e paga.
func cortar_mato():
	if servico_ativo != "capinar_lote" or mato_restante <= 0:
		return
	mato_restante -= 1
	if mato_restante == 0:
		_concluir(servico_ativo)
	else:
		servicos_mudaram.emit()

# Chegou na caixa de correio: se é o destino da entrega ativa, conclui
func entregar_pacote(destino: String) -> bool:
	if servico_ativo == "" or SERVICOS[servico_ativo].get("destino", "") != destino:
		return false
	_concluir(servico_ativo)
	return true

# Um slime derrotado conta para o serviço de praga, se estiver ativo
func matou_slime():
	if servico_ativo != "limpar_praga" or slimes_restantes <= 0:
		return
	slimes_restantes -= 1
	if slimes_restantes == 0:
		_concluir(servico_ativo)
	else:
		Status.avisar("Praga: faltam %d slimes" % slimes_restantes)
		servicos_mudaram.emit()

func tem_entrega_ativa() -> bool:
	return servico_ativo != "" and SERVICOS[servico_ativo].tipo == "entrega"

# O relógio passou das 18:00 com uma entrega aceita: ela falha
func checar_prazo():
	if tem_entrega_ativa() and Status.hora >= Status.HORA_PODE_DORMIR:
		Status.avisar("Entrega atrasada: o serviço foi cancelado")
		_cancelar_ativo()

# Serviço com prazo ou que exige ferramenta não sobrevive à morte
func ao_morrer():
	if servico_ativo != "" and SERVICOS[servico_ativo].tipo in ["entrega", "praga"]:
		_cancelar_ativo()

func _cancelar_ativo():
	servicos_do_dia.erase(servico_ativo)
	servico_ativo = ""
	servicos_mudaram.emit()

func _concluir(id: String):
	var pagamento = SERVICOS[id].pagamento
	Status.dinheiro += pagamento
	servicos_do_dia.erase(id)
	if servico_ativo == id:
		servico_ativo = ""
	Status.avisar("Serviço concluído: +$%d" % pagamento)
	servicos_mudaram.emit()

# --- Ciclo do jogo (quem chama é o Status) ---

func novo_dia():
	sortear_servicos()

func reiniciar():
	servico_ativo = ""
	mato_restante = 0
	slimes_restantes = 0
	sortear_servicos()

func salvar_em(dados: Dictionary):
	dados.servicos_do_dia = servicos_do_dia
	dados.servico_ativo = servico_ativo
	dados.mato_restante = mato_restante
	dados.slimes_restantes = slimes_restantes

func carregar_de(dados: Dictionary):
	servicos_do_dia.clear()
	for id in dados.get("servicos_do_dia", []):
		if SERVICOS.has(id):
			servicos_do_dia.append(id)
	servico_ativo = dados.get("servico_ativo", "")
	if not SERVICOS.has(servico_ativo):
		servico_ativo = ""
	if tem_entrega_ativa():
		servico_ativo = ""  # o save é feito ao dormir, depois do prazo: entrega não sobrevive
	mato_restante = int(dados.get("mato_restante", 0)) if servico_ativo == "capinar_lote" else 0
	slimes_restantes = int(dados.get("slimes_restantes", 0)) if servico_ativo == "limpar_praga" else 0

# Partida sem save, ou save sem quadro: sorteia o quadro de hoje
func garantir_quadro():
	if servicos_do_dia.is_empty() and servico_ativo == "":
		sortear_servicos()
