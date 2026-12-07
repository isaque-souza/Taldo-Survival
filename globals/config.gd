extends Node

# Configurações do jogador (autoload "Config"): tela cheia, VSync e volume.
# Ficam em user://config.cfg, separadas do save da partida, e valem para
# todas as partidas.

const PATH = "user://config.cfg"

var tela_cheia: bool = false
var vsync: bool = true
var volume: int = 80  # 0 a 100 (ainda não há sons, mas o controle já fica pronto)

func _ready():
	var cfg = ConfigFile.new()
	if cfg.load(PATH) == OK:
		tela_cheia = cfg.get_value("video", "tela_cheia", tela_cheia)
		vsync = cfg.get_value("video", "vsync", vsync)
		volume = cfg.get_value("audio", "volume", volume)
	aplicar()

func aplicar():
	if DisplayServer.get_name() == "headless":
		return  # robô de playtest: sem janela
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if tela_cheia else DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
	AudioServer.set_bus_volume_db(0, linear_to_db(volume / 100.0))
	AudioServer.set_bus_mute(0, volume == 0)

func salvar():
	var cfg = ConfigFile.new()
	cfg.set_value("video", "tela_cheia", tela_cheia)
	cfg.set_value("video", "vsync", vsync)
	cfg.set_value("audio", "volume", volume)
	cfg.save(PATH)
