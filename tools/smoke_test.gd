extends SceneTree

var _fallos: Array[String] = []
var _total: int = 0
var _gm

func _init() -> void:
	_ejecutar.call_deferred()

func _ok(condicion: bool, descripcion: String) -> void:
	_total += 1
	if condicion:
		print("  OK    ", descripcion)
	else:
		_fallos.append(descripcion)
		print("  FALLO ", descripcion)

func _esperar(n: int) -> void:
	for i in n:
		await process_frame

func _probar_input() -> void:
	root.gui_release_focus()
	var casos := [
		{"accion": "move_left", "tecla": KEY_A},
		{"accion": "move_right", "tecla": KEY_D},
		{"accion": "jump", "tecla": KEY_SPACE},
		{"accion": "boost", "tecla": KEY_SHIFT},
		{"accion": "emp", "tecla": KEY_E},
		{"accion": "phase_1", "tecla": KEY_1},
		{"accion": "phase_2", "tecla": KEY_2},
		{"accion": "phase_3", "tecla": KEY_3},
		{"accion": "phase_4", "tecla": KEY_4},
		{"accion": "pause", "tecla": KEY_ESCAPE},
	]
	for caso in casos:
		var abajo := InputEventKey.new()
		abajo.physical_keycode = caso.tecla
		abajo.pressed = true
		Input.parse_input_event(abajo)
		await process_frame
		_ok(Input.is_action_pressed(caso.accion), "La acción %s responde al teclado" % caso.accion)
		var arriba := InputEventKey.new()
		arriba.physical_keycode = caso.tecla
		arriba.pressed = false
		Input.parse_input_event(arriba)
		await process_frame

func _ejecutar() -> void:
	print("=== SMOKE TEST · FIX PROTOCOL ===")

	_gm = root.get_node_or_null("GameManager")
	if _gm == null:
		print("FALLO: GameManager no disponible")
		quit(1)
		return
	_gm.vidas_sesion = 3

	var vigilante := create_timer(40.0)
	vigilante.timeout.connect(_on_timeout)

	# --- Nivel 1 ---------------------------------------------------------
	_gm.current_level = 1
	paused = false
	change_scene_to_file("res://escenas/Nivel.tscn")
	await _esperar(4)

	var nivel = current_scene
	_ok(nivel != null, "Nivel.tscn carga")
	if nivel == null:
		_finalizar()
		return

	var jugador = nivel.get_node_or_null("CU206/CharacterBody3D")
	var track = nivel.get_node_or_null("TrackManager")
	var overlay = nivel.get_node_or_null("OverlayUI")
	var purga = nivel.get_node_or_null("MuroPurga")

	_ok(jugador != null, "CU-206 existe")
	_ok(nivel.data != null and int(nivel.data.id) == 1, "LevelData del sector 1 cargada")
	_ok(paused, "El juego arranca en pausa sobre el tutorial")
	_ok(overlay != null and overlay.visible, "Overlay de inicio visible")

	await _probar_input()

	# Restaurar el estado de tutorial tras las pulsaciones simuladas
	overlay.mostrar_inicio(nivel.data)
	paused = true

	# Flujo de inicio y pausa
	overlay._on_principal()
	_ok(not paused, "INICIAR SECTOR reanuda el árbol")
	_ok(overlay._juego_activo, "El juego queda activo para responder a ESC")
	overlay.mostrar_pausa()
	_ok(paused, "La pausa detiene el árbol")
	overlay._on_principal()
	_ok(not paused, "REANUDAR devuelve el control")
	paused = true
	_ok(track != null and track.active_blocks.size() >= 8, "Pista inicial generada (%d bloques)" % (track.active_blocks.size() if track else 0))
	_ok(int(jugador.fases_activas) == 2, "Sector 1 solo permite 2 fases")

	# Fases
	jugador.intentar_fase(2)
	_ok(int(jugador.current_phase) == 0, "STDOUT bloqueada en el sector 1")
	jugador.intentar_fase(1)
	_ok(int(jugador.current_phase) == 1, "STDIN se activa con la fase 2")
	_ok(not jugador.get_collision_mask_value(2), "STDIN desactiva la capa de muros verdes")
	_ok(jugador.get_collision_mask_value(3), "STDIN mantiene la capa magenta")
	jugador.intentar_fase(3)
	_ok(int(jugador.current_phase) == 1, "STDERR bloqueada en el sector 1")

	# Fase temporal y recarga
	_ok(is_equal_approx(jugador.phase_time_left, 5.0), "La fase arranca con 5 s de duración")
	jugador.phase_time_left = 0.05
	jugador._procesar_temporizador_fase(0.1)
	_ok(int(jugador.current_phase) == 0, "La fase expira y vuelve a NORMAL")
	_ok(jugador.phase_cooldown > 0.0, "La expiración activa la recarga")
	jugador.intentar_fase(1)
	_ok(int(jugador.current_phase) == 0, "La recarga bloquea el cambio de fase")
	jugador.phase_cooldown = 0.0
	jugador.intentar_fase(1)
	_ok(int(jugador.current_phase) == 1, "La fase vuelve a estar disponible tras la recarga")
	jugador.intentar_fase(0)
	_ok(int(jugador.current_phase) == 0, "La tecla 1 cancela la fase al instante")

	# Daño con invulnerabilidad
	jugador.set_phase(0)
	var vidas_iniciales: int = jugador.current_health
	jugador.take_damage()
	jugador.take_damage()
	jugador.take_damage()
	_ok(jugador.current_health == vidas_iniciales - 1, "La invulnerabilidad evita perder 3 vidas de golpe")

	# Puntaje y EMP
	jugador.add_score(10)
	_ok(jugador.score == 10, "add_score suma puntos")
	_ok(is_equal_approx(jugador.emp_energy, 10.0), "add_score carga 10 de energía EMP")
	jugador.emp_energy = jugador.max_emp_energy
	jugador.liberar_pulso_emp()
	_ok(is_zero_approx(jugador.emp_energy), "El pulso EMP consume toda la energía")
	await _esperar(1)
	var onda_encontrada := false
	for hijo in nivel.get_children():
		if hijo is MeshInstance3D and hijo.mesh is TorusMesh:
			onda_encontrada = true
	_ok(onda_encontrada, "El pulso EMP crea la onda expansiva")

	# Integración: colisión real contra un muro verde
	paused = false
	jugador.global_position = Vector3(0, 1.0, -400.0)
	await _esperar(12)
	var muro := _buscar_muro(track)
	_ok(muro != null, "El sector 1 siempre incluye un muro verde")
	if muro != null:
		jugador.set_phase(0)
		jugador.current_lane = 1
		jugador.global_position = Vector3(0, 1.0, muro.global_position.z + 3.0)
		for i in 30:
			await physics_frame
		_ok(jugador.global_position.z > muro.global_position.z, "El muro verde bloquea en fase NORMAL")
		jugador.set_phase(1)
		for i in 40:
			await physics_frame
		_ok(jugador.global_position.z < muro.global_position.z, "STDIN atraviesa el muro verde")

		# Gracia: la fase no expira dentro de un muro compatible
		jugador.global_position = Vector3(0, 1.0, muro.global_position.z)
		jugador.set_phase(1)
		jugador.phase_time_left = 0.01
		jugador._procesar_temporizador_fase(0.1)
		_ok(int(jugador.current_phase) == 1, "La fase no expira dentro de un muro compatible")
		jugador.global_position.z = muro.global_position.z - 6.0
		jugador._procesar_temporizador_fase(0.1)
		_ok(int(jugador.current_phase) == 0, "La fase expira al salir del muro")

	_ok(track._meta != null, "La meta del sector se genera al final de la pista")
	if track._meta != null:
		track._meta._on_body_entered(jugador)
		await _esperar(2)
		_ok(overlay.visible, "La meta muestra la pantalla de sector completado")
		_ok(_gm.unlocked_levels >= 2, "Completar el sector 1 desbloquea el 2")
		_ok(_gm.vidas_sesion == jugador.current_health, "La integridad se conserva al completar el sector")

	# --- Nivel 4 ---------------------------------------------------------
	paused = false
	_gm.current_level = 4
	change_scene_to_file("res://escenas/Nivel.tscn")
	await _esperar(4)

	nivel = current_scene
	jugador = nivel.get_node("CU206/CharacterBody3D")
	track = nivel.get_node("TrackManager")
	overlay = nivel.get_node("OverlayUI")
	purga = nivel.get_node("MuroPurga")

	_ok(int(nivel.data.id) == 4, "LevelData del sector 4 cargada")
	_ok(int(jugador.fases_activas) == 4, "Sector 4 permite las 4 fases")
	_ok(purga.visible and purga.activo, "Muro de Purga activo en el sector 4")
	_ok(jugador.current_health == _gm.vidas_sesion, "El sector 4 arranca con la integridad acumulada")

	paused = false
	overlay.visible = false
	var separacion_inicial: float = purga.global_position.z - jugador.global_position.z
	for i in 60:
		await physics_frame
	var separacion_final: float = purga.global_position.z - jugador.global_position.z
	_ok(separacion_final < separacion_inicial, "La purga recorta distancia (%.1f -> %.1f)" % [separacion_inicial, separacion_final])

	jugador.intentar_fase(3)
	_ok(int(jugador.current_phase) == 3, "STDERR disponible en el sector 4")
	_ok(not jugador.get_collision_mask_value(4), "STDERR desactiva la capa naranja")

	# Cambio directo entre fases reinicia el temporizador sin recarga
	jugador.phase_time_left = 2.0
	jugador.intentar_fase(1)
	_ok(int(jugador.current_phase) == 1, "El cambio directo STDERR → STDIN funciona")
	_ok(is_equal_approx(jugador.phase_time_left, 5.0) and is_zero_approx(jugador.phase_cooldown), "El cambio directo reinicia el temporizador")

	# Derrota por purga: colisión real del Area3D
	overlay.ocultar()
	paused = false
	purga.global_position.z = jugador.global_position.z - 1.0
	purga.activo = true
	for i in 6:
		await physics_frame
	_ok(jugador._en_secuencia_purga, "La purga detecta al jugador por colisión")
	await create_timer(1.2).timeout
	_ok(jugador.current_health == 0, "La purga consume la integridad restante")
	_ok(overlay.visible, "La purga muestra la pantalla de derrota")
	_ok(overlay._titulo.text == "FALLO CRÍTICO", "El título de derrota es correcto")

	# Victoria: recarga limpia del sector 4 y cruce del Núcleo
	paused = false
	_gm.current_level = 4
	change_scene_to_file("res://escenas/Nivel.tscn")
	await _esperar(4)
	nivel = current_scene
	overlay = nivel.get_node("OverlayUI")
	nivel._on_nivel_terminado()
	await _esperar(2)
	_ok(overlay.visible, "Completar el sector 4 muestra la pantalla de victoria")
	_ok(overlay._titulo.text == "NÚCLEO RESTAURADO", "El título de victoria es correcto")

	# --- Datos de niveles -------------------------------------------------
	_ok(int(_gm.get_level_data(2).fases_activas) == 3, "Sector 2 permite 3 fases")
	_ok(int(_gm.get_level_data(3).fases_activas) == 4, "Sector 3 permite 4 fases")
	_ok(_gm.get_level_data(3).longitud_m > _gm.get_level_data(2).longitud_m, "La longitud crece entre sectores")

	# Menú principal y arranque de partida
	paused = false
	change_scene_to_file("res://escenas/MenuPrincipal.tscn")
	await _esperar(4)
	var menu := current_scene
	_ok(menu != null and menu.name == "MenuPrincipal", "El menú principal carga")
	if menu != null:
		var fila = menu.get_node("Centro/VBox/FilaNiveles")
		_ok(not fila.get_child(3).disabled, "El sector 4 aparece desbloqueado tras la victoria")
		menu._on_jugar()
		await _esperar(4)
		_ok(current_scene != null and current_scene.name == "Nivel" and _gm.current_level == 1, "JUGAR inicia el sector 1")

	_finalizar()

func _buscar_muro(track) -> Node3D:
	for bloque in track.active_blocks:
		for hijo in bloque.get_children():
			if hijo is StaticBody3D and hijo.get_script() != null and hijo.get("capa") != null:
				return hijo
	return null

func _finalizar() -> void:
	paused = false
	_gm.borrar_progreso()
	print("")
	print("=== RESULTADO: %d/%d pruebas aprobadas ===" % [_total - _fallos.size(), _total])
	if _fallos.is_empty():
		print("TODO CORRECTO")
		quit(0)
	else:
		for fallo in _fallos:
			print("  pendiente: ", fallo)
		quit(1)

func _on_timeout() -> void:
	print("FALLO: el test excedió el tiempo máximo")
	quit(2)
