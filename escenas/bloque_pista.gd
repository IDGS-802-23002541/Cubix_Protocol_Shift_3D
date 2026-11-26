# Nombre archivo: bloque_pista
# Versión: v2.0
# Descripción: Construye un bloque de pista a partir de un patrón de obstáculos
# Autor: Aideé Vanessa Casillas Tapia

extends Node3D

@export var pared_verde_scene: PackedScene
@export var pared_magenta_scene: PackedScene
@export var pared_naranja_scene: PackedScene
@export var piramide_scene: PackedScene
@export var databit_scene: PackedScene

const CARRIL_X := 4.5

var _piezas: Array = []

## Debe llamarse ANTES de add_child() para que _ready construya el patrón correcto.
func configurar(piezas: Array) -> void:
	_piezas = piezas

func _ready() -> void:
	_construir()

func _construir() -> void:
	for pieza in _piezas:
		if not (pieza is Dictionary):
			continue
		var tipo := String(pieza.get("tipo", ""))
		var carril := int(pieza.get("carril", 1))
		var z := float(pieza.get("z", -12.0))
		if carril == Patrones.CARRIL_ALEATORIO:
			carril = randi() % 3
		var x := (carril - 1) * CARRIL_X

		match tipo:
			"piramide":
				_instanciar(piramide_scene, Vector3(x, 1.0, z))
			"moneda":
				_instanciar(databit_scene, Vector3(x, 1.25, z))
			"muro_verde":
				_instanciar(pared_verde_scene, Vector3(0.0, 3.5, z))
			"muro_magenta":
				_instanciar(pared_magenta_scene, Vector3(0.0, 3.5, z))
			"muro_naranja":
				_instanciar(pared_naranja_scene, Vector3(0.0, 3.5, z))

func _instanciar(escena: PackedScene, posicion: Vector3) -> void:
	if escena == null:
		return
	var nodo := escena.instantiate() as Node3D
	if nodo == null:
		return
	nodo.position = posicion
	add_child(nodo)
