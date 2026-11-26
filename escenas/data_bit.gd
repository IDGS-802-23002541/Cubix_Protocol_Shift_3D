# Nombre archivo: data_bit
# Versión: v2.0
# Descripción: RAM Bit recolectable; suma puntos y carga el pulso EMP
# Autor: Aideé Vanessa Casillas Tapia

extends Area3D

@export var score_value: int = 10
@export var emp_charge_value: float = 10.0

var _base_y: float = 0.0
var _tiempo: float = 0.0

func _ready() -> void:
	_base_y = global_position.y
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	_tiempo += delta
	rotate_y(delta * 2.5)
	global_position.y = _base_y + sin(_tiempo * 2.0) * 0.18

func _on_body_entered(body: Node3D) -> void:
	if body.has_method("add_score"):
		body.add_score(score_value, emp_charge_value)
		queue_free()
