# Nombre archivo: glitch_pyramid
# Versión: v2.0
# Descripción: Obstáculo de malware; se destruye con STDERR
# Autor: Aideé Vanessa Casillas Tapia

extends Area3D

func _ready() -> void:
	add_to_group("glitch_obstacles")
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	rotate_y(delta * 1.2)

func _on_body_entered(body: Node3D) -> void:
	if not body.has_method("take_damage"):
		return
	if body.current_phase == body.Phase.STDERR:
		queue_free()
	else:
		body.take_damage()
		queue_free()
