# Nombre archivo: muro_fase
# Descripción: Muro de ancho completo que solo se puede atravesar con su fase
# Autor: Aideé Vanessa Casillas Tapia

extends StaticBody3D

## 2 = verde/STDIN, 3 = magenta/STDOUT, 4 = naranja/STDERR
@export_range(2, 4) var capa: int = 2

func _ready() -> void:
	add_to_group("muros_fase")
	for i in range(1, 5):
		set_collision_layer_value(i, i == capa)
