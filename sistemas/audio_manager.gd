# Nombre archivo: audio_manager
# Descripción: SFX chiptune y música retro sintetizados (sin archivos externos)
# Autor: Aideé Vanessa Casillas Tapia

extends Node

const RATE := 22050
const VOCES := 12

var _voces: Array[AudioStreamPlayer] = []
var _indice := 0
var _sonidos := {}
var _musica: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	for i in VOCES:
		var p := AudioStreamPlayer.new()
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		p.volume_db = -4.0
		add_child(p)
		_voces.append(p)

	# --- SFX retro ---
	_sonidos["salto"] = _pulso(0.18, 300.0, 760.0, 0.32, 0.25, 6)
	_sonidos["moneda"] = _chiptune([987.77, 1318.51], 0.075, 0.30, 0.25, 6)
	_sonidos["dano"] = _dano_retro()
	_sonidos["emp"] = _barrido(0.55, 900.0, 90.0, 0.55, 3)  # intocable
	_sonidos["fase_stdin"] = _chiptune([523.25, 659.25, 783.99], 0.05, 0.30, 0.25, 6)
	_sonidos["fase_stdout"] = _chiptune([587.33, 739.99, 880.0], 0.05, 0.30, 0.25, 6)
	_sonidos["fase_stderr"] = _chiptune([659.25, 783.99, 987.77], 0.05, 0.30, 0.25, 6)
	_sonidos["fase_normal"] = _chiptune([392.0, 261.63], 0.06, 0.24, 0.5, 5)
	_sonidos["fase_fin"] = _chiptune([392.0, 329.63, 261.63, 196.0], 0.065, 0.28, 0.5, 5)
	_sonidos["fase"] = _chiptune([523.25, 659.25, 783.99], 0.05, 0.30, 0.25, 6)
	_sonidos["bloqueada"] = _chiptune([110.0, 98.0, 110.0], 0.06, 0.30, 0.5, 4)
	_sonidos["completo"] = _chiptune([523.25, 659.25, 783.99, 1046.5, 783.99], 0.11, 0.30, 0.25, 6)
	_sonidos["gameover"] = _chiptune([440.0, 415.3, 392.0, 349.23, 261.63], 0.17, 0.32, 0.5, 5)
	_sonidos["meta"] = _chiptune([659.25, 880.0, 1318.51], 0.08, 0.30, 0.25, 6)

	_musica = AudioStreamPlayer.new()
	_musica.stream = _musica_retro()
	_musica.volume_db = -22.0
	_musica.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_musica)
	_musica.play()

func _exit_tree() -> void:
	if _musica:
		_musica.stop()
		_musica.stream = null
	for p in _voces:
		p.stop()
		p.stream = null

func reproducir(nombre: String, variacion: float = 0.0) -> void:
	if not _sonidos.has(nombre):
		return
	var p := _voces[_indice]
	_indice = (_indice + 1) % _voces.size()
	p.stream = _sonidos[nombre]
	p.pitch_scale = 1.0 + randf_range(-variacion, variacion)
	p.play()

# --- SÍNTESIS ---------------------------------------------------------------
func _wav(data: PackedByteArray) -> AudioStreamWAV:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	return w

func _escribir(data: PackedByteArray, i: int, muestra: float) -> void:
	data.encode_s16(i * 2, int(clampf(muestra, -1.0, 1.0) * 32767.0))

func _cuantizar(v: float, bits: int) -> float:
	var pasos := pow(2.0, float(bits - 1))
	return round(v * pasos) / pasos

## Onda de pulso con barrido de frecuencia, env y sample-and-hold (sabor 8-bit).
func _pulso(duracion: float, f0: float, f1: float, volumen: float, duty: float, bits: int) -> AudioStreamWAV:
	var n := int(RATE * duracion)
	var data := PackedByteArray()
	data.resize(n * 2)
	var fase := 0.0
	var ultima := 0.0
	for i in n:
		var t := float(i) / float(n)
		var frecuencia := lerpf(f0, f1, t)
		fase += TAU * frecuencia / float(RATE)
		var ciclo := fposmod(fase / TAU, 1.0)
		var v := 1.0 if ciclo < duty else -1.0
		v = _cuantizar(v, bits)
		var env := minf(t / 0.012, 1.0) * pow(1.0 - t, 1.3)
		if i % 2 == 0:
			ultima = v * env * volumen
		_escribir(data, i, ultima)
	return _wav(data)

## Arpegio de notas cuadradas, una por tiempo fijo.
func _chiptune(notas: Array, duracion_nota: float, volumen: float, duty: float, bits: int) -> AudioStreamWAV:
	var por_nota := int(RATE * duracion_nota)
	var n := por_nota * notas.size()
	var data := PackedByteArray()
	data.resize(n * 2)
	var ultima := 0.0
	for i in n:
		var indice_nota := int(i / por_nota)
		var frecuencia: float = notas[clampi(indice_nota, 0, notas.size() - 1)]
		var t_local := float(i % por_nota) / float(por_nota)
		var fase := fposmod(frecuencia * float(i % por_nota) / float(RATE), 1.0)
		var v := 1.0 if fase < duty else -1.0
		v = _cuantizar(v, bits)
		var env := minf(t_local / 0.015, 1.0) * pow(1.0 - t_local, 1.5)
		if i % 2 == 0:
			ultima = v * env * volumen
		_escribir(data, i, ultima)
	return _wav(data)

func _dano_retro() -> AudioStreamWAV:
	var duracion := 0.30
	var n := int(RATE * duracion)
	var data := PackedByteArray()
	data.resize(n * 2)
	var fase := 0.0
	var ultima := 0.0
	for i in n:
		var t := float(i) / float(n)
		fase += TAU * lerpf(300.0, 80.0, t) / float(RATE)
		var cuadrada := 1.0 if fposmod(fase / TAU, 1.0) < 0.5 else -1.0
		var ruido := randf_range(-1.0, 1.0)
		var v := lerpf(cuadrada, ruido, 0.35) * pow(1.0 - t, 1.4) * 0.45
		if i % 2 == 0:
			ultima = _cuantizar(v, 5)
		_escribir(data, i, ultima)
	return _wav(data)

# --- MÚSICA ---------------------------------------------------------------
func _musica_retro() -> AudioStreamWAV:
	var bpm := 112.0
	var negra := 60.0 / bpm
	var compases := 4
	var duracion := negra * 4.0 * float(compases)
	var n := int(RATE * duracion)
	var data := PackedByteArray()
	data.resize(n * 2)

	# Progresión menor: Am - C - G - F
	var bajos := [110.0, 130.81, 98.0, 87.31]
	var pads := [220.0, 261.63, 196.0, 174.61]
	var duracion_compas := negra * 4.0

	for i in n:
		var t := float(i) / float(RATE)
		var compas := int(t / duracion_compas) % compases
		var sub := int(t / negra) % 4

		var f_bajo: float = bajos[compas] * (2.0 if sub % 2 == 1 else 1.0)
		var fase_bajo := fposmod(t * f_bajo, 1.0)
		var v_bajo := 1.0 if fase_bajo < 0.5 else -1.0
		var env := pow(1.0 - fposmod(t / negra, 1.0), 0.55)
		v_bajo = _cuantizar(v_bajo * env * 0.13, 6)

		var f_pad: float = pads[compas]
		var fase_pad: float = fposmod(t * f_pad, 1.0)
		var tri: float = 2.0 * abs(2.0 * fase_pad - 1.0) - 1.0
		var lfo := 0.55 + 0.45 * sin(TAU * 0.125 * t)
		var v_pad: float = tri * 0.045 * lfo

		var t_local := fposmod(t, negra)
		var v_tick := 0.0
		if t_local < 0.022:
			v_tick = randf_range(-1.0, 1.0) * (1.0 - t_local / 0.022) * 0.035

		_escribir(data, i, v_bajo + v_pad + v_tick)

	var w := _wav(data)
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = n
	return w

# --- PULSO EMP (sin cambios) ------------------------------------------------
func _barrido(duracion: float, f0: float, f1: float, volumen: float, forma: int) -> AudioStreamWAV:
	var n := int(RATE * duracion)
	var data := PackedByteArray()
	data.resize(n * 2)
	var fase := 0.0
	for i in n:
		var t := float(i) / float(n)
		var frecuencia := lerpf(f0, f1, t)
		fase += TAU * frecuencia / float(RATE)
		var v := sin(fase)
		if forma == 1:
			v = signf(v)
		elif forma == 2:
			v = 2.0 * fposmod(fase / TAU, 1.0) - 1.0
		elif forma == 3:
			v = randf_range(-1.0, 1.0) * 0.8 + sin(fase) * 0.2
		var env := minf(t / 0.03, 1.0) * pow(1.0 - t, 1.6)
		_escribir(data, i, v * env * volumen)
	return _wav(data)
