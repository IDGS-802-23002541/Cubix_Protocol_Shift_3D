# Nombre archivo: overlay_ui
# Descripción: Pantallas de inicio, pausa, fin de sector, derrota y victoria
# Autor: Aideé Vanessa Casillas Tapia

extends CanvasLayer

signal iniciar
signal reintentar
signal siguiente
signal nueva_partida
signal menu
signal reanudar

@onready var _dim: ColorRect = $Dim
@onready var _centro: CenterContainer = $Centro
@onready var _titulo: Label = $Centro/Panel/Margen/VBox/Titulo
@onready var _subtitulo: Label = $Centro/Panel/Margen/VBox/Subtitulo
@onready var _mensaje: Label = $Centro/Panel/Margen/VBox/Mensaje
@onready var _btn_principal: Button = $Centro/Panel/Margen/VBox/Botones/Principal
@onready var _btn_secundario: Button = $Centro/Panel/Margen/VBox/Botones/Secundario

var _modo: String = ""
var _juego_activo: bool = false

func _ready() -> void:
	_btn_principal.pressed.connect(_on_principal)
	_btn_secundario.pressed.connect(_on_secundario)
	_ocultar_sin_despausar()

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	if _modo == "pausa":
		_on_principal()
		get_viewport().set_input_as_handled()
	elif _modo == "" and _juego_activo:
		mostrar_pausa()
		get_viewport().set_input_as_handled()

# --- PANTALLAS --------------------------------------------------------------
func mostrar_inicio(data: LevelData) -> void:
	_juego_activo = false
	_titulo.text = "SECTOR %d · %s" % [data.id, data.nombre]
	_subtitulo.text = data.subtitulo
	var controles := "CONTROLES:  A/D carriles  ·  ESPACIO saltar  ·  SHIFT overclock  ·  1-4 fases (5 s)  ·  E EMP  ·  ESC pausa"
	_mensaje.text = data.tutorial + "\n\n" + controles
	_btn_principal.text = "INICIAR SECTOR"
	_btn_secundario.text = "MENÚ"
	_modo = "inicio"
	_mostrar()

func mostrar_pausa() -> void:
	_titulo.text = "SISTEMA EN PAUSA"
	_subtitulo.text = "CU-206 en espera"
	_mensaje.text = "La memoria del sector permanece estable.\n\nESC para reanudar."
	_btn_principal.text = "REANUDAR"
	_btn_secundario.text = "MENÚ"
	_modo = "pausa"
	_mostrar()

func mostrar_game_over(puntos: int) -> void:
	_juego_activo = false
	_titulo.text = "FALLO CRÍTICO"
	_subtitulo.text = "El Virus T consumió este sector"
	_mensaje.text = "Integridad del sistema agotada.\nPuntos del sector: %d" % puntos
	_btn_principal.text = "REINTENTAR"
	_btn_secundario.text = "MENÚ"
	_modo = "gameover"
	_mostrar()

func mostrar_nivel_completado(puntos: int, acumulado: int, vidas: int) -> void:
	_juego_activo = false
	_titulo.text = "SECTOR RESTAURADO"
	_subtitulo.text = "Líneas de código reconectadas"
	_mensaje.text = "Puntos del sector: %d\nAcumulado de la partida: %d\nIntegridad para el siguiente sector: %d/3" % [puntos, acumulado, vidas]
	_btn_principal.text = "SIGUIENTE SECTOR"
	_btn_secundario.text = "MENÚ"
	_modo = "completado"
	_mostrar()

func mostrar_victoria(total: int, record: int) -> void:
	_juego_activo = false
	_titulo.text = "NÚCLEO RESTAURADO"
	_subtitulo.text = "Protocolo de purga neutralizado"
	_mensaje.text = "CU-206 reconectó todas las dimensiones de procesamiento.\n\nPuntuación final: %d\nRécord: %d" % [total, record]
	_btn_principal.text = "VOLVER AL MENÚ"
	_btn_secundario.text = "JUGAR DE NUEVO"
	_modo = "victoria"
	_mostrar()

func ocultar() -> void:
	_ocultar_sin_despausar()
	_juego_activo = true
	get_tree().paused = false

# --- INTERNOS ---------------------------------------------------------------
func _mostrar() -> void:
	visible = true
	_btn_principal.grab_focus()
	get_tree().paused = true

func _ocultar_sin_despausar() -> void:
	visible = false
	_modo = ""

func _on_principal() -> void:
	var modo := _modo
	get_tree().paused = false
	_ocultar_sin_despausar()
	match modo:
		"inicio":
			_juego_activo = true
			iniciar.emit()
		"pausa":
			_juego_activo = true
			reanudar.emit()
		"completado":
			siguiente.emit()
		"gameover":
			reintentar.emit()
		"victoria":
			menu.emit()

func _on_secundario() -> void:
	var modo := _modo
	get_tree().paused = false
	_ocultar_sin_despausar()
	match modo:
		"victoria":
			nueva_partida.emit()
		_:
			menu.emit()
