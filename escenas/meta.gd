# Nombre archivo: meta
# Descripción: Núcleo del Sistema al final de cada sector
# Autor: Aideé Vanessa Casillas Tapia

extends Area3D

signal alcanzada()

var _disparada := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if _disparada:
		return
	if not body.has_method("add_score"):
		return
	_disparada = true
	alcanzada.emit()
