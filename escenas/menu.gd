# Nombre archivo: menu
# Descripción: Menú principal y selección de sectores desbloqueados
# Autor: Aideé Vanessa Casillas Tapia

extends Control

const NOMBRES := ["ARRANQUE", "PUENTE", "DESBALANCE", "PURGA"]

@onready var _btn_jugar: Button = $Centro/VBox/BtnJugar
@onready var _fila: HBoxContainer = $Centro/VBox/FilaNiveles
@onready var _btn_salir: Button = $Centro/VBox/BtnSalir
@onready var _lbl_record: Label = $Centro/VBox/Record

func _ready() -> void:
	_btn_jugar.pressed.connect(_on_jugar)
	_btn_salir.pressed.connect(_on_salir)

	for i in _fila.get_child_count():
		var boton := _fila.get_child(i) as Button
		if boton == null:
			continue
		var desbloqueado := (i + 1) <= GameManager.unlocked_levels
		boton.text = "%d · %s" % [i + 1, NOMBRES[i]]
		boton.disabled = not desbloqueado
		if not desbloqueado:
			boton.text = "%d · BLOQUEADO" % (i + 1)
		boton.pressed.connect(_on_nivel.bind(i + 1))

	_lbl_record.text = "RÉCORD DE PUNTUACIÓN: %d" % GameManager.best_score
	_btn_jugar.grab_focus()

func _on_jugar() -> void:
	GameManager.jugar_desde(1)

func _on_nivel(numero: int) -> void:
	GameManager.jugar_desde(numero)

func _on_salir() -> void:
	get_tree().quit()
