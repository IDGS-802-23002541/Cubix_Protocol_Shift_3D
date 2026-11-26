# Nombre archivo: game_manager
# Descripción: Estado global del juego, flujo de niveles y guardado de progreso
# Autor: Aideé Vanessa Casillas Tapia

extends Node

const NIVELES := [
	"res://niveles/nivel_1.tres",
	"res://niveles/nivel_2.tres",
	"res://niveles/nivel_3.tres",
	"res://niveles/nivel_4.tres",
]
const TOTAL_NIVELES := 4
const ESCENA_NIVEL := "res://escenas/Nivel.tscn"
const ESCENA_MENU := "res://escenas/MenuPrincipal.tscn"
const RUTA_GUARDADO := "user://cubix_protocol_save.cfg"

var current_level: int = 1
var unlocked_levels: int = 1
var best_score: int = 0
var puntaje_sesion: int = 0
var vidas_sesion: int = 3

func _ready() -> void:
	_cargar()

# --- DATOS DE NIVEL ---------------------------------------------------------
func get_level_data(numero: int) -> LevelData:
	var indice := clampi(numero - 1, 0, TOTAL_NIVELES - 1)
	var recurso = load(NIVELES[indice])
	if recurso is LevelData:
		return recurso
	push_warning("GameManager: no se pudo cargar el nivel %d" % numero)
	return LevelData.new()

func nombre_nivel(numero: int) -> String:
	return get_level_data(numero).nombre

# --- FLUJO DE ESCENAS -------------------------------------------------------
func jugar_desde(numero: int) -> void:
	puntaje_sesion = 0
	vidas_sesion = 3
	_cargar_nivel(numero)

func _cargar_nivel(numero: int) -> void:
	current_level = clampi(numero, 1, TOTAL_NIVELES)
	get_tree().paused = false
	get_tree().change_scene_to_file(ESCENA_NIVEL)

func reintentar_nivel() -> void:
	puntaje_sesion = 0
	vidas_sesion = 3
	_cargar_nivel(current_level)

func siguiente_nivel() -> void:
	if current_level >= TOTAL_NIVELES:
		ir_al_menu()
	else:
		_cargar_nivel(current_level + 1)

func ir_al_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(ESCENA_MENU)

# --- RESULTADOS -------------------------------------------------------------
func registrar_nivel(puntos: int, vidas_restantes: int) -> void:
	puntaje_sesion += puntos
	vidas_sesion = clampi(vidas_restantes, 1, 3)
	unlocked_levels = maxi(unlocked_levels, mini(current_level + 1, TOTAL_NIVELES))
	best_score = maxi(best_score, puntaje_sesion)
	_guardar()

func registrar_derrota() -> void:
	puntaje_sesion = 0
	vidas_sesion = 3
	_guardar()

# --- PERSISTENCIA -----------------------------------------------------------
func _guardar() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progreso", "unlocked_levels", unlocked_levels)
	cfg.set_value("progreso", "best_score", best_score)
	cfg.save(RUTA_GUARDADO)

func _cargar() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(RUTA_GUARDADO) != OK:
		return
	unlocked_levels = int(cfg.get_value("progreso", "unlocked_levels", 1))
	best_score = int(cfg.get_value("progreso", "best_score", 0))
	unlocked_levels = clampi(unlocked_levels, 1, TOTAL_NIVELES)

func borrar_progreso() -> void:
	unlocked_levels = 1
	best_score = 0
	puntaje_sesion = 0
	vidas_sesion = 3
	_guardar()
