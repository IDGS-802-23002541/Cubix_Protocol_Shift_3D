# Nombre archivo: track_manager
# Versión: v4.0
# Descripción: Pista finita por nivel, generada por patrones y con meta final
# Autor: Aideé Vanessa Casillas Tapia

extends Node3D

signal nivel_terminado()

@export var block_scene: PackedScene
@export var meta_scene: PackedScene
@export var player: Node3D
@export var block_length: float = 25.0
@export var spawn_distance_ahead: float = 220.0
@export var max_blocks: int = 28

var data: LevelData
var active_blocks: Array[Node3D] = []

var _generados: int = 0
var _objetivo: int = 0
var _ultimo_muro: int = -99
var _meta: Node3D
var _activo: bool = false
var _faltantes: Array[String] = []
var _proximo_obligatorio: int = 3

func _ready() -> void:
	_resolve_player()

func _resolve_player() -> void:
	if is_instance_valid(player):
		return
	player = get_tree().get_first_node_in_group("player") as Node3D
	if not is_instance_valid(player):
		player = get_node_or_null("../CU206/CharacterBody3D") as Node3D
	if not is_instance_valid(player):
		push_warning("TrackManager: no se encontró el jugador.")

func setup(level: LevelData) -> void:
	data = level
	_objetivo = int(ceil(data.longitud_m / block_length)) + 1
	_generados = 0
	_ultimo_muro = -99
	_activo = true
	_preparar_muros_obligatorios()
	_resolver_bloques_iniciales()
	_rellenar()
	_crear_meta_si_corresponde()

func _preparar_muros_obligatorios() -> void:
	_faltantes.clear()
	if data.fases_activas >= 2:
		_faltantes.append("muro_verde")
		_faltantes.append("muro_verde")
	if data.fases_activas >= 3:
		_faltantes.append("muro_magenta")
	if data.fases_activas >= 4:
		_faltantes.append("muro_naranja")
	_proximo_obligatorio = 3

func _physics_process(_delta: float) -> void:
	if not _activo or not is_instance_valid(player):
		return
	_rellenar()
	_limpiar()

func _resolver_bloques_iniciales() -> void:
	for hijo in get_children():
		if hijo is Node3D and hijo.name.begins_with("Bloque"):
			active_blocks.append(hijo)

func _rellenar() -> void:
	if not _activo or not is_instance_valid(player):
		return

	var furthest := _bloque_mas_lejano()
	while _generados < _objetivo:
		var distancia := 0.0
		if furthest != null:
			distancia = player.global_position.z - furthest.global_position.z
		if _generados > 0 and distancia >= spawn_distance_ahead:
			break
		_crear_bloque(_generados)
		_generados += 1
		furthest = _bloque_mas_lejano()

	_crear_meta_si_corresponde()

func _crear_bloque(indice: int) -> void:
	if block_scene == null:
		return
	var bloque := block_scene.instantiate() as Node3D
	if bloque == null:
		return
	var piezas := _elegir_piezas(indice)
	if bloque.has_method("configurar"):
		bloque.configurar(piezas)
	add_child(bloque)
	bloque.global_position = Vector3(0.0, 0.0, -indice * block_length)
	active_blocks.append(bloque)

func _elegir_piezas(indice: int) -> Array:
	if data == null:
		return Patrones.descanso()
	if indice < 2:
		return Patrones.descanso()

	# Muros didácticos garantizados: cada nivel muestra al menos una vez
	# cada tipo de muro que necesita, aunque el azar no lo genere.
	if indice == _proximo_obligatorio and not _faltantes.is_empty():
		var id: String = _faltantes.pop_front()
		_proximo_obligatorio += 3
		_ultimo_muro = indice
		var obligatorio := Patrones.buscar(id)
		if not obligatorio.is_empty():
			return obligatorio.piezas

	if randf() > data.densidad:
		return Patrones.descanso()

	var candidatos: Array = []
	for patron in Patrones.pool(data.fases_activas):
		if Patrones.es_muro(patron) and indice - _ultimo_muro < 2:
			continue
		candidatos.append(patron)

	if candidatos.is_empty():
		return Patrones.descanso()

	var total := 0.0
	for patron in candidatos:
		total += float(patron.peso)

	var tiro := randf() * total
	var elegido: Dictionary = candidatos[0]
	for patron in candidatos:
		tiro -= float(patron.peso)
		if tiro <= 0.0:
			elegido = patron
			break

	if Patrones.es_muro(elegido):
		_ultimo_muro = indice
	return elegido.piezas

func _crear_meta_si_corresponde() -> void:
	if _meta != null or _generados < _objetivo or meta_scene == null:
		return
	_meta = meta_scene.instantiate() as Node3D
	if _meta == null:
		return
	add_child(_meta)
	_meta.global_position = Vector3(0.0, 0.0, -data.longitud_m)
	if _meta.has_signal("alcanzada"):
		_meta.alcanzada.connect(_on_meta_alcanzada)

func _on_meta_alcanzada() -> void:
	if not _activo:
		return
	_activo = false
	nivel_terminado.emit()

func _bloque_mas_lejano() -> Node3D:
	var furthest: Node3D = null
	for bloque in active_blocks:
		if not is_instance_valid(bloque):
			continue
		if furthest == null or bloque.global_position.z < furthest.global_position.z:
			furthest = bloque
	return furthest

func _limpiar() -> void:
	for i in range(active_blocks.size() - 1, -1, -1):
		if not is_instance_valid(active_blocks[i]):
			active_blocks.remove_at(i)
	while active_blocks.size() > max_blocks:
		var viejo: Node3D = active_blocks.pop_front()
		if is_instance_valid(viejo):
			viejo.queue_free()

func detener() -> void:
	_activo = false
