# Nombre archivo: nivel
# Descripción: Ensambla un sector a partir de su LevelData
# Autor: Aideé Vanessa Casillas Tapia

extends Node3D

@onready var player: CharacterBody3D = get_node_or_null("CU206/CharacterBody3D")
@onready var track: Node3D = $TrackManager
@onready var overlay: CanvasLayer = $OverlayUI
@onready var purga: Area3D = $MuroPurga
@onready var world_env: WorldEnvironment = $WorldEnvironment
@onready var luz: DirectionalLight3D = $DirectionalLight3D

var data: LevelData
var _terminado: bool = false
var _hud: CanvasLayer

func _ready() -> void:
	data = GameManager.get_level_data(GameManager.current_level)
	_aplicar_entorno()

	if player:
		player.apply_level_data(data)
		player.set_health(GameManager.vidas_sesion)
		var hud := player.get_node_or_null("HUD")
		if hud and hud.has_method("set_nivel"):
			hud.set_nivel(data.nombre, data.id)
		if hud:
			_hud = hud
		if player.has_signal("died"):
			player.died.connect(_on_player_died)

	track.setup(data)
	track.nivel_terminado.connect(_on_nivel_terminado)

	_configurar_purga()

	overlay.reintentar.connect(_on_reintentar)
	overlay.siguiente.connect(_on_siguiente)
	overlay.nueva_partida.connect(_on_nueva_partida)
	overlay.menu.connect(_on_menu)
	overlay.mostrar_inicio(data)

func _process(_delta: float) -> void:
	if data == null or not data.usa_purga:
		return
	if _hud == null or not is_instance_valid(purga) or not is_instance_valid(player):
		return
	if not purga.activo:
		return
	var separacion: float = purga.global_position.z - player.global_position.z
	var intensidad := clampf(1.0 - (separacion - 2.0) / 18.0, 0.0, 1.0)
	_hud.set_purga_alerta(intensidad, maxf(separacion, 0.0))

func _aplicar_entorno() -> void:
	if world_env and world_env.environment:
		var env := world_env.environment
		env.background_color = data.color_fondo
		env.fog_light_color = data.color_niebla
		env.ambient_light_color = data.color_fondo.lightened(0.35)
		env.ambient_light_energy = 0.6
		var cielo := env.sky
		if cielo and cielo.sky_material is ShaderMaterial:
			var mat_cielo := cielo.sky_material as ShaderMaterial
			mat_cielo.set_shader_parameter("color_cenit", data.color_fondo.darkened(0.5))
			mat_cielo.set_shader_parameter("color_horizonte", data.color_niebla.darkened(0.55))
			mat_cielo.set_shader_parameter("color_bruma", data.color_niebla.lightened(0.15))
			mat_cielo.set_shader_parameter("intensidad", 0.95)
	if luz:
		luz.light_energy = data.energia_luz

func _configurar_purga() -> void:
	purga.visible = false
	purga.activo = false
	if data.usa_purga and player:
		purga.setup(player, data.purga_ventaja)

func _on_nivel_terminado() -> void:
	if _terminado:
		return
	_terminado = true
	track.detener()
	if player:
		player.congelar()

	AudioManager.reproducir("completo")
	var puntos: int = player.score if player else 0
	var vidas: int = player.current_health if player else 3
	GameManager.registrar_nivel(puntos, vidas)

	if GameManager.current_level >= GameManager.TOTAL_NIVELES:
		overlay.mostrar_victoria(GameManager.puntaje_sesion, GameManager.best_score)
	else:
		overlay.mostrar_nivel_completado(puntos, GameManager.puntaje_sesion, vidas)

func _on_player_died() -> void:
	if _terminado:
		return
	_terminado = true
	track.detener()
	GameManager.registrar_derrota()
	overlay.mostrar_game_over(player.score if player else 0)

func _on_reintentar() -> void:
	GameManager.reintentar_nivel()

func _on_siguiente() -> void:
	GameManager.siguiente_nivel()

func _on_nueva_partida() -> void:
	GameManager.jugar_desde(1)

func _on_menu() -> void:
	GameManager.ir_al_menu()
