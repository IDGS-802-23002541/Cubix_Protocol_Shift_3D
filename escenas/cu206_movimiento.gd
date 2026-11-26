# Nombre archivo: cu206_movimiento
# Versión: v3.0
# Descripción: Movimiento, fases dimensionales, boost, EMP y daño de CU-206
# Autor: Aideé Vanessa Casillas Tapia

extends CharacterBody3D

signal score_changed(total: int)
signal health_changed(vidas: int, maximo: int)
signal emp_changed(energia: float, maximo: float)
signal boost_changed(energia: float, maximo: float)
signal phase_changed(nombre: String, color: Color)
signal phase_timer_changed(restante: float, total: float, en_recarga: bool)
signal aviso(texto: String)
signal died()

@export_group("Movimiento y Velocidad")
@export var forward_speed: float = 12.0
@export var boost_speed: float = 22.0
@export var lane_distance: float = 4.5
@export var lane_change_speed: float = 15.0
@export var jump_velocity: float = 8.0

@export_group("Sistema de Juego")
@export var max_health: int = 3
@export var max_emp_energy: float = 100.0
@export var emp_por_bit: float = 10.0
@export var max_boost: float = 100.0
@export var boost_drenaje: float = 45.0
@export var boost_recarga: float = 22.0
@export var invulnerabilidad: float = 1.2

@export_group("Materiales de Fases")
@export var mat_normal: Material
@export var mat_stdin: Material
@export var mat_stdout: Material
@export var mat_stderr: Material

@export_group("Efectos")
@export var emp_radio: float = 28.0

enum Phase { NORMAL, STDIN, STDOUT, STDERR }

var current_phase: Phase = Phase.NORMAL
var fases_activas: int = 4
var duracion_fase: float = 5.0
var recarga_fase: float = 1.0
var phase_time_left: float = 0.0
var phase_cooldown: float = 0.0
var _gracia_fase: float = 0.0

var score: int = 0
var current_health: int = 3
var emp_energy: float = 0.0
var boost_energy: float = 100.0

var current_speed: float = 12.0
var current_lane: int = 0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

var invulnerable: bool = false
var _congelado: bool = false
var _en_secuencia_purga: bool = false
var _boost_previo: float = -1.0
var _cooldown_aviso: float = 0.0
var _camera_base: Vector3

@onready var mesh_node: MeshInstance3D = $MeshInstance3D
@onready var camara: Camera3D = $Camera3D
@onready var hud: CanvasLayer = $HUD

func _ready() -> void:
	add_to_group("player")
	current_health = max_health
	boost_energy = max_boost
	current_speed = forward_speed
	_camera_base = camara.position if camara else Vector3.ZERO
	set_phase(Phase.NORMAL, true)
	health_changed.emit(current_health, max_health)
	score_changed.emit(score)
	emp_changed.emit(emp_energy, max_emp_energy)
	boost_changed.emit(boost_energy, max_boost)

func _physics_process(delta: float) -> void:
	if _congelado:
		return

	_procesar_boost(delta)
	_procesar_carriles(delta)
	_procesar_salto()
	_procesar_fases()
	_procesar_temporizador_fase(delta)
	_avisar_muro_cercano(delta)

	if Input.is_action_just_pressed("emp") and emp_energy >= max_emp_energy:
		liberar_pulso_emp()

	# Avance constante hacia -Z
	velocity.z = -current_speed

	# Gravedad (STDOUT reduce la gravedad y limita la caída: planeo)
	if not is_on_floor():
		var g := gravity
		if current_phase == Phase.STDOUT:
			g *= 0.35
			velocity.y = maxf(velocity.y - g * delta, -6.0)
		else:
			velocity.y -= g * delta

	if mesh_node:
		mesh_node.rotate_x(-current_speed * delta * 0.2)

	move_and_slide()
	_actualizar_camara(delta)

func _procesar_boost(delta: float) -> void:
	var quiere := Input.is_action_pressed("boost")
	if quiere and boost_energy > 0.0:
		current_speed = boost_speed
		boost_energy = maxf(boost_energy - boost_drenaje * delta, 0.0)
	else:
		current_speed = forward_speed
		boost_energy = minf(boost_energy + boost_recarga * delta, max_boost)

	if absf(boost_energy - _boost_previo) > 0.5:
		_boost_previo = boost_energy
		boost_changed.emit(boost_energy, max_boost)

func _procesar_carriles(delta: float) -> void:
	if Input.is_action_just_pressed("move_left") and current_lane > -1:
		current_lane -= 1
	elif Input.is_action_just_pressed("move_right") and current_lane < 1:
		current_lane += 1

	var objetivo := current_lane * lane_distance
	global_position.x = move_toward(global_position.x, objetivo, lane_change_speed * delta)

func _procesar_salto() -> void:
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
		AudioManager.reproducir("salto", 0.05)

func _procesar_fases() -> void:
	for i in 4:
		if Input.is_action_just_pressed("phase_%d" % (i + 1)):
			intentar_fase(i)

func _avisar_muro_cercano(delta: float) -> void:
	_cooldown_aviso = maxf(_cooldown_aviso - delta, 0.0)
	if _cooldown_aviso > 0.0:
		return

	for muro in get_tree().get_nodes_in_group("muros_fase"):
		if not is_instance_valid(muro):
			continue
		var distancia: float = global_position.z - muro.global_position.z
		if distancia <= 0.0 or distancia > 26.0:
			continue
		var capa: int = int(muro.capa)
		if not get_collision_mask_value(capa):
			continue
		var fase_necesaria := 1
		var nombre := "STDIN"
		var tecla := "2"
		if capa == 3:
			fase_necesaria = 2
			nombre = "STDOUT"
			tecla = "3"
		elif capa == 4:
			fase_necesaria = 3
			nombre = "STDERR"
			tecla = "4"
		if fase_necesaria >= fases_activas:
			continue
		_cooldown_aviso = 2.5
		aviso.emit("MURO %s · PULSA %s" % [nombre, tecla])
		return

func _actualizar_camara(delta: float) -> void:
	if camara == null:
		return
	var fov_objetivo := 76.0 if current_speed <= forward_speed + 0.5 else 84.0
	if current_phase == Phase.STDOUT:
		fov_objetivo += 3.0
	camara.fov = lerpf(camara.fov, fov_objetivo, delta * 4.0)

	var objetivo := _camera_base
	objetivo.x = -clampf(global_position.x, -lane_distance, lane_distance) * 0.3
	camara.position = camara.position.lerp(objetivo, delta * 6.0)

# --- PUNTAJE Y ENERGÍA ------------------------------------------------------
func add_score(amount: int, emp_charge: float = -1.0) -> void:
	var carga := emp_por_bit if emp_charge < 0.0 else emp_charge
	score += amount
	emp_energy = minf(emp_energy + carga, max_emp_energy)
	score_changed.emit(score)
	emp_changed.emit(emp_energy, max_emp_energy)
	AudioManager.reproducir("moneda", 0.06)

func set_health(valor: int) -> void:
	current_health = clampi(valor, 1, max_health)
	health_changed.emit(current_health, max_health)

func liberar_pulso_emp() -> void:
	emp_energy = 0.0
	emp_changed.emit(emp_energy, max_emp_energy)
	AudioManager.reproducir("emp")
	aviso.emit("PULSO EMP LIBERADO")
	_efecto_onda_emp()
	_shake(0.35)

	for glitch in get_tree().get_nodes_in_group("glitch_obstacles"):
		if is_instance_valid(glitch) and global_position.distance_to(glitch.global_position) < emp_radio:
			glitch.queue_free()

func _efecto_onda_emp() -> void:
	var onda := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.9
	torus.outer_radius = 1.0
	torus.rings = 40
	torus.ring_segments = 8
	onda.mesh = torus

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.0, 1.0, 1.0, 0.75)
	mat.emission_enabled = true
	mat.emission = Color(0.0, 2.0, 2.5)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	onda.material_override = mat

	var escena := get_tree().current_scene
	if escena == null:
		return
	escena.add_child(onda)
	onda.global_position = global_position

	var tween := create_tween().set_parallel(true)
	tween.tween_property(onda, "scale", Vector3(emp_radio, emp_radio, emp_radio), 0.45)
	tween.tween_property(mat, "albedo_color:a", 0.0, 0.45)
	tween.chain().tween_callback(onda.queue_free)

# --- DAÑO Y MUERTE ----------------------------------------------------------
func take_damage() -> void:
	if invulnerable or current_health <= 0 or _congelado or _en_secuencia_purga:
		return
	current_health -= 1
	health_changed.emit(current_health, max_health)
	AudioManager.reproducir("dano")
	_shake(0.5)

	if current_health <= 0:
		_morir()
		return

	invulnerable = true
	_parpadear()
	aviso.emit("INTEGRIDAD COMPROMETIDA")
	await get_tree().create_timer(invulnerabilidad).timeout
	if is_inside_tree():
		invulnerable = false

func recibir_purga() -> void:
	if _congelado or _en_secuencia_purga:
		return

	# La purga consume toda la integridad restante, mostrando la pérdida vida a vida.
	_en_secuencia_purga = true
	set_physics_process(false)
	velocity = Vector3.ZERO
	aviso.emit("PURGA DETECTADA · INTEGRIDAD CRÍTICA")

	var vidas := current_health
	for i in vidas:
		if not is_inside_tree():
			return
		current_health = maxi(current_health - 1, 0)
		health_changed.emit(current_health, max_health)
		AudioManager.reproducir("dano")
		_shake(0.6)
		await get_tree().create_timer(0.3).timeout

	if is_inside_tree():
		_morir()

func _morir() -> void:
	if _congelado:
		return
	_congelado = true
	set_physics_process(false)
	AudioManager.reproducir("gameover")
	died.emit()

func congelar() -> void:
	_congelado = true
	set_physics_process(false)
	if mesh_node:
		mesh_node.rotation = Vector3.ZERO

func _parpadear() -> void:
	if mesh_node == null:
		return
	var tween := create_tween()
	for i in 6:
		tween.tween_property(mesh_node, "visible", false, 0.07)
		tween.tween_property(mesh_node, "visible", true, 0.07)
	tween.tween_callback(_restaurar_visibilidad)

func _restaurar_visibilidad() -> void:
	if mesh_node:
		mesh_node.visible = true

func _shake(intensidad: float) -> void:
	if camara == null:
		return
	var tween := create_tween()
	for i in 5:
		var offset := Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), 0.0) * intensidad
		tween.tween_property(camara, "position", _camera_base + offset, 0.04)
	tween.tween_property(camara, "position", _camera_base, 0.06)

# --- FASES DIMENSIONALES ----------------------------------------------------
func intentar_fase(indice: int) -> void:
	if indice >= fases_activas:
		AudioManager.reproducir("bloqueada")
		aviso.emit("FASE BLOQUEADA EN ESTE SECTOR")
		return

	if indice == Phase.NORMAL:
		if current_phase != Phase.NORMAL:
			set_phase(Phase.NORMAL)
		return

	if phase_cooldown > 0.0:
		AudioManager.reproducir("bloqueada")
		aviso.emit("RECALIBRANDO · %.1f s" % phase_cooldown)
		return

	if indice == int(current_phase):
		# Volver a pulsar la misma fase refresca el tiempo
		phase_time_left = duracion_fase
		_gracia_fase = 0.0
		phase_timer_changed.emit(phase_time_left, duracion_fase, false)
		return

	set_phase(indice)

func _procesar_temporizador_fase(delta: float) -> void:
	if phase_cooldown > 0.0:
		phase_cooldown = maxf(phase_cooldown - delta, 0.0)
		phase_timer_changed.emit(phase_cooldown, recarga_fase, true)
		if phase_cooldown <= 0.0:
			phase_timer_changed.emit(0.0, recarga_fase, false)
		return

	if current_phase == Phase.NORMAL:
		return

	phase_time_left = maxf(phase_time_left - delta, 0.0)
	if phase_time_left > 0.0:
		phase_timer_changed.emit(phase_time_left, duracion_fase, false)
		return

	# Se agotó el tiempo: si estamos dentro de un muro compatible,
	# mantenemos la fase hasta salir (máximo 1.5 s extra).
	if _muro_cercano_protege() and _gracia_fase < 1.5:
		_gracia_fase += delta
		phase_timer_changed.emit(0.0, duracion_fase, false)
		return

	_gracia_fase = 0.0
	set_phase(Phase.NORMAL, false, true)
	phase_cooldown = recarga_fase
	AudioManager.reproducir("fase_fin")
	aviso.emit("FASE AGOTADA · RECALIBRANDO")
	phase_timer_changed.emit(recarga_fase, recarga_fase, true)

func _muro_cercano_protege() -> bool:
	var capa := 2
	if current_phase == Phase.STDOUT:
		capa = 3
	elif current_phase == Phase.STDERR:
		capa = 4
	for muro in get_tree().get_nodes_in_group("muros_fase"):
		if not is_instance_valid(muro):
			continue
		if int(muro.capa) != capa:
			continue
		if absf(global_position.z - muro.global_position.z) < 2.2:
			return true
	return false

func set_phase(new_phase: int, forzar: bool = false, silenciar: bool = false) -> void:
	if new_phase == current_phase and not forzar:
		return
	current_phase = new_phase
	_gracia_fase = 0.0
	if new_phase == Phase.NORMAL:
		phase_time_left = 0.0
	else:
		phase_time_left = duracion_fase

	var nombre := "NORMAL"
	var color := Color(0.0, 1.0, 1.0)

	match current_phase:
		Phase.NORMAL:
			if mesh_node: mesh_node.material_override = mat_normal
			_set_capas(true, true, true, true)
			nombre = "NORMAL [AZUL]"
			color = Color(0.0, 1.0, 1.0)
		Phase.STDIN:
			if mesh_node: mesh_node.material_override = mat_stdin
			_set_capas(true, false, true, true)
			nombre = "STDIN [VERDE]"
			color = Color(0.1, 1.0, 0.35)
		Phase.STDOUT:
			if mesh_node: mesh_node.material_override = mat_stdout
			_set_capas(true, true, false, true)
			nombre = "STDOUT [MAGENTA]"
			color = Color(1.0, 0.2, 1.0)
		Phase.STDERR:
			if mesh_node: mesh_node.material_override = mat_stderr
			_set_capas(true, true, true, false)
			nombre = "STDERR [NARANJA]"
			color = Color(1.0, 0.55, 0.1)

	var sonido := "fase_stdin"
	match current_phase:
		Phase.STDIN:
			sonido = "fase_stdin"
		Phase.STDOUT:
			sonido = "fase_stdout"
		Phase.STDERR:
			sonido = "fase_stderr"
		_:
			sonido = "fase_normal"

	phase_changed.emit(nombre, color)
	if new_phase == Phase.NORMAL:
		phase_timer_changed.emit(0.0, duracion_fase, false)
	else:
		phase_timer_changed.emit(phase_time_left, duracion_fase, false)
	if not forzar and not silenciar:
		AudioManager.reproducir(sonido, 0.02)

func _set_capas(suelo: bool, verde: bool, magenta: bool, naranja: bool) -> void:
	set_collision_mask_value(1, suelo)
	set_collision_mask_value(2, verde)
	set_collision_mask_value(3, magenta)
	set_collision_mask_value(4, naranja)

# --- CONFIGURACIÓN POR NIVEL ------------------------------------------------
func apply_level_data(data: LevelData) -> void:
	forward_speed = data.velocidad_base
	boost_speed = data.boost_speed
	fases_activas = data.fases_activas
	duracion_fase = data.duracion_fase
	recarga_fase = data.recarga_fase
	phase_time_left = 0.0
	phase_cooldown = 0.0
	_gracia_fase = 0.0
	current_speed = forward_speed
	if int(current_phase) >= fases_activas:
		set_phase(Phase.NORMAL, true)
