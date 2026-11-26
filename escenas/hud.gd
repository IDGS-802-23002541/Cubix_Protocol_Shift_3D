# Nombre archivo: hud
# Versión: v2.0
# Descripción: Interfaz de CU-206 construida por código y anclada a la pantalla
# Autor: Aideé Vanessa Casillas Tapia

extends CanvasLayer

var _lbl_nivel: Label
var _lbl_vidas: Label
var _lbl_puntaje: Label
var _lbl_fase: Label
var _lbl_purga: Label
var _lbl_aviso: Label
var _barra_emp: ProgressBar
var _barra_boost: ProgressBar
var _barra_fase: ProgressBar
var _estilo_fase: StyleBoxFlat
var _color_fase: Color = Color(0.0, 1.0, 1.0)
var _vineta: TextureRect
var _tween_aviso: Tween

func _ready() -> void:
	layer = 10
	_construir()
	_conectar_jugador()

func _construir() -> void:
	var raiz := Control.new()
	raiz.name = "UIBase"
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_vineta = _crear_vineta(raiz)
	raiz.move_child(_vineta, 0)

	_lbl_nivel = _crear_label(raiz, "SECTOR 1", 20, Color(0.55, 0.85, 1.0))
	_lbl_nivel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_anclar(_lbl_nivel, 0.5, 0.0, 0.5, 0.0, -340, 14, 340, 42)

	_lbl_vidas = _crear_label(raiz, "INTEGRIDAD: 3/3", 22, Color(0.6, 1.0, 0.9))
	_anclar(_lbl_vidas, 0.0, 0.0, 0.0, 0.0, 24, 16, 364, 44)

	_lbl_puntaje = _crear_label(raiz, "PUNTOS: 0", 24, Color(1.0, 0.95, 0.6))
	_lbl_puntaje.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_anclar(_lbl_puntaje, 1.0, 0.0, 1.0, 0.0, -384, 16, -24, 46)

	_lbl_fase = _crear_label(raiz, "FASE: NORMAL [AZUL]", 24, Color(0.0, 1.0, 1.0))
	_anclar(_lbl_fase, 0.0, 1.0, 0.0, 1.0, 24, -64, 464, -26)
	_barra_fase = _crear_barra_fase(raiz)

	_lbl_purga = _crear_label(raiz, "", 24, Color(1.0, 1.0, 0.92))
	_lbl_purga.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_lbl_purga.visible = false
	_anclar(_lbl_purga, 1.0, 1.0, 1.0, 1.0, -360, -64, -24, -26)

	_lbl_aviso = _crear_label(raiz, "", 30, Color(1.0, 0.9, 0.3))
	_lbl_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_aviso.visible = false
	_anclar(_lbl_aviso, 0.5, 0.5, 0.5, 0.5, -360, -70, 360, -30)

	var panel := VBoxContainer.new()
	panel.add_theme_constant_override("separation", 6)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(panel)
	_anclar(panel, 0.5, 0.0, 0.5, 0.0, -220, 50, 220, 120)

	_barra_boost = _crear_barra(panel, "OVERCLOCK", Color(1.0, 0.55, 0.15), 0.0, 100.0)
	_barra_emp = _crear_barra(panel, "PULSO EMP", Color(0.1, 0.95, 1.0), 0.0, 100.0)

func _crear_vineta(padre: Node) -> TextureRect:
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 0.06, 0.05, 0.0))
	grad.set_color(1, Color(1.0, 0.06, 0.05, 0.5))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 256
	tex.height = 256

	var vineta := TextureRect.new()
	vineta.texture = tex
	vineta.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vineta.stretch_mode = TextureRect.STRETCH_SCALE
	vineta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vineta.modulate = Color(1, 1, 1, 0)
	padre.add_child(vineta)
	vineta.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return vineta

func _crear_label(padre: Node, texto: String, tamano: int, color: Color) -> Label:
	var lbl := Label.new()
	lbl.text = texto
	lbl.add_theme_font_size_override("font_size", tamano)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.75))
	lbl.add_theme_constant_override("shadow_offset_x", 2)
	lbl.add_theme_constant_override("shadow_offset_y", 2)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(lbl)
	return lbl

func _crear_barra_fase(padre: Node) -> ProgressBar:
	var barra := ProgressBar.new()
	barra.show_percentage = false
	barra.min_value = 0.0
	barra.max_value = 5.0
	barra.value = 5.0
	barra.visible = false
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var fondo := StyleBoxFlat.new()
	fondo.bg_color = Color(0.02, 0.05, 0.09, 0.8)
	fondo.set_corner_radius_all(2)
	barra.add_theme_stylebox_override("background", fondo)

	_estilo_fase = StyleBoxFlat.new()
	_estilo_fase.bg_color = Color(0.0, 1.0, 1.0, 1.0)
	_estilo_fase.set_corner_radius_all(2)
	barra.add_theme_stylebox_override("fill", _estilo_fase)

	padre.add_child(barra)
	_anclar(barra, 0.0, 1.0, 0.0, 1.0, 24, -90, 300, -80)
	return barra

func _crear_barra(padre: Node, titulo: String, color: Color, minimo: float, maximo: float) -> ProgressBar:
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 10)
	fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(fila)

	var etiqueta := Label.new()
	etiqueta.text = titulo
	etiqueta.custom_minimum_size = Vector2(110, 0)
	etiqueta.add_theme_font_size_override("font_size", 14)
	etiqueta.add_theme_color_override("font_color", color)
	etiqueta.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	etiqueta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_child(etiqueta)

	var barra := ProgressBar.new()
	barra.min_value = minimo
	barra.max_value = maximo
	barra.value = 0
	barra.show_percentage = false
	barra.custom_minimum_size = Vector2(0, 16)
	barra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var fondo := StyleBoxFlat.new()
	fondo.bg_color = Color(0.02, 0.05, 0.09, 0.75)
	fondo.set_corner_radius_all(3)
	fondo.set_border_width_all(1)
	fondo.border_color = Color(color.r, color.g, color.b, 0.35)
	barra.add_theme_stylebox_override("background", fondo)

	var relleno := StyleBoxFlat.new()
	relleno.bg_color = color
	relleno.set_corner_radius_all(3)
	barra.add_theme_stylebox_override("fill", relleno)

	fila.add_child(barra)
	return barra

func _anclar(nodo: Control, izq: float, arriba: float, der: float, abajo: float,
		off_izq: float, off_arriba: float, off_der: float, off_abajo: float) -> void:
	nodo.anchor_left = izq
	nodo.anchor_top = arriba
	nodo.anchor_right = der
	nodo.anchor_bottom = abajo
	nodo.offset_left = off_izq
	nodo.offset_top = off_arriba
	nodo.offset_right = off_der
	nodo.offset_bottom = off_abajo

func _conectar_jugador() -> void:
	var jugador := get_parent()
	if jugador == null:
		return
	if jugador.has_signal("score_changed"):
		jugador.score_changed.connect(_on_score)
	if jugador.has_signal("health_changed"):
		jugador.health_changed.connect(_on_health)
	if jugador.has_signal("emp_changed"):
		jugador.emp_changed.connect(_on_emp)
	if jugador.has_signal("boost_changed"):
		jugador.boost_changed.connect(_on_boost)
	if jugador.has_signal("phase_changed"):
		jugador.phase_changed.connect(_on_phase)
	if jugador.has_signal("phase_timer_changed"):
		jugador.phase_timer_changed.connect(set_phase_timer)
	if jugador.has_signal("aviso"):
		jugador.aviso.connect(_on_aviso)

# --- ACTUALIZACIONES --------------------------------------------------------
func set_nivel(nombre: String, numero: int) -> void:
	_lbl_nivel.text = "SECTOR %d · %s" % [numero, nombre]

func _on_score(total: int) -> void:
	_lbl_puntaje.text = "PUNTOS: " + str(total)

func _on_health(vidas: int, maximo: int) -> void:
	_lbl_vidas.text = "INTEGRIDAD: %d/%d" % [vidas, maximo]
	var color := Color(0.6, 1.0, 0.9)
	if vidas <= 1:
		color = Color(1.0, 0.35, 0.3)
	elif vidas == 2:
		color = Color(1.0, 0.8, 0.35)
	_lbl_vidas.add_theme_color_override("font_color", color)

func _on_emp(energia: float, maximo: float) -> void:
	_barra_emp.max_value = maximo
	_barra_emp.value = energia
	_barra_emp.modulate = Color(1, 1, 1) if energia < maximo else Color(1.6, 1.6, 1.6)

func _on_boost(energia: float, maximo: float) -> void:
	_barra_boost.max_value = maximo
	_barra_boost.value = energia

func _on_phase(nombre: String, color: Color) -> void:
	_color_fase = color
	_lbl_fase.text = "FASE: " + nombre
	_lbl_fase.add_theme_color_override("font_color", color)

func set_phase_timer(restante: float, total: float, en_recarga: bool) -> void:
	if _barra_fase == null:
		return
	if total <= 0.0 or (not en_recarga and restante <= 0.0):
		_barra_fase.visible = false
		return

	_barra_fase.visible = true
	_barra_fase.max_value = total
	if en_recarga:
		_barra_fase.value = clampf(total - restante, 0.0, total)
		_estilo_fase.bg_color = Color(0.42, 0.48, 0.58, 1.0)
	else:
		_barra_fase.value = clampf(restante, 0.0, total)
		var color := _color_fase
		if restante < 1.2:
			var t := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 90.0)
			color = color.lerp(Color(1.0, 0.15, 0.1), t)
		_estilo_fase.bg_color = Color(color.r, color.g, color.b, 1.0)

func set_purga_alerta(intensidad: float, distancia: float = -1.0) -> void:
	if _vineta:
		_vineta.modulate.a = clampf(intensidad, 0.0, 1.0)
	if _lbl_purga:
		if distancia >= 0.0:
			_lbl_purga.visible = true
			_lbl_purga.text = "PURGA A %d m" % int(maxf(distancia, 0.0))
			var pulso := 0.65 + 0.35 * sin(Time.get_ticks_msec() / 120.0)
			_lbl_purga.modulate = Color(1, 1, 1, pulso)
		else:
			_lbl_purga.visible = false

func _on_aviso(texto: String) -> void:
	_lbl_aviso.text = texto
	_lbl_aviso.visible = true
	_lbl_aviso.modulate = Color(1, 1, 1, 1)
	if _tween_aviso and _tween_aviso.is_valid():
		_tween_aviso.kill()
	_tween_aviso = create_tween()
	_tween_aviso.tween_interval(0.7)
	_tween_aviso.tween_property(_lbl_aviso, "modulate:a", 0.0, 0.5)
	_tween_aviso.tween_callback(func(): _lbl_aviso.visible = false)
