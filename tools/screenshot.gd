extends SceneTree

func _init() -> void:
	_capturar.call_deferred()

func _capturar() -> void:
	var gm = root.get_node("GameManager")
	var dir := ProjectSettings.globalize_path("res://capturas")
	DirAccess.make_dir_recursive_absolute(dir)

	gm.current_level = 1
	change_scene_to_file("res://escenas/Nivel.tscn")
	for i in 30:
		await process_frame
	await _shot(dir, "01_tutorial.png")

	var nivel = current_scene
	var overlay = nivel.get_node("OverlayUI")
	var jugador = nivel.get_node("CU206/CharacterBody3D")
	overlay.visible = false
	paused = false
	jugador.current_lane = -1
	for i in 100:
		await process_frame
	await _shot(dir, "02_juego.png")

	jugador.global_position.z = -400.0
	jugador.global_position.y = 1.0
	for i in 20:
		await process_frame
	var muro = _buscar_muro(nivel)
	if muro != null:
		jugador.global_position = Vector3(0, 1.0, muro.global_position.z + 24.0)
		jugador.current_lane = 1
		jugador.set_phase(1)
		for i in 12:
			await process_frame
	await _shot(dir, "03_obstaculos.png")

	# Barra de fase a punto de agotarse
	jugador.set_phase(1)
	jugador.phase_time_left = 0.9
	for i in 3:
		await process_frame
	await _shot(dir, "06_fase_por_agotarse.png")

	# Barra de recarga tras expirar
	jugador.phase_time_left = 0.01
	jugador._procesar_temporizador_fase(0.1)
	for i in 2:
		await process_frame
	await _shot(dir, "07_fase_recarga.png")

	paused = false
	gm.current_level = 4
	change_scene_to_file("res://escenas/Nivel.tscn")
	for i in 20:
		await process_frame
	nivel = current_scene
	overlay = nivel.get_node("OverlayUI")
	jugador = nivel.get_node("CU206/CharacterBody3D")
	overlay.visible = false
	paused = false
	jugador.set_phase(1)
	for i in 40:
		await process_frame
	var purga = nivel.get_node("MuroPurga")
	purga.global_position.z = jugador.global_position.z + 5.0
	for i in 4:
		await process_frame
	await _shot(dir, "04_purga.png")

	paused = false
	change_scene_to_file("res://escenas/MenuPrincipal.tscn")
	for i in 20:
		await process_frame
	await _shot(dir, "05_menu.png")

	gm.borrar_progreso()
	quit()

func _buscar_muro(nivel: Node) -> Node3D:
	var track = nivel.get_node("TrackManager")
	for bloque in track.active_blocks:
		for hijo in bloque.get_children():
			if hijo is StaticBody3D and hijo.get_script() != null and hijo.get("capa") != null:
				return hijo
	return null

func _shot(dir: String, nombre: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(dir + "/" + nombre)
	print("captura: ", nombre)
