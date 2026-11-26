# Nombre archivo: muro_purga
# Versión: v2.0
# Descripción: Persecución del Virus T con ajuste de velocidad (rubber banding)
# Autor: Aideé Vanessa Casillas Tapia

extends Area3D

@export var player: Node3D
@export var ventaja: float = 2.5
@export var separacion_inicial: float = 12.0
@export var separacion_max: float = 26.0
@export var velocidad_max: float = 34.0

var activo: bool = false
var _disparada: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func setup(jugador: Node3D, ventaja_metros: float) -> void:
	player = jugador
	ventaja = ventaja_metros
	if is_instance_valid(player):
		global_position = Vector3(0.0, 0.0, player.global_position.z + separacion_inicial)
	visible = true
	activo = true
	_disparada = false

func _physics_process(delta: float) -> void:
	if not activo or not is_instance_valid(player):
		return

	var separacion := global_position.z - player.global_position.z
	var velocidad: float = player.forward_speed + ventaja
	if separacion > separacion_max:
		velocidad = velocidad_max

	global_position.z -= velocidad * delta

	# Nunca debe quedar demasiado cerca por delante del jugador
	if separacion < -2.0:
		global_position.z = player.global_position.z - 2.0

func _on_body_entered(body: Node3D) -> void:
	if not activo or _disparada:
		return
	if not body.has_method("recibir_purga"):
		return
	_disparada = true
	activo = false
	body.recibir_purga()
