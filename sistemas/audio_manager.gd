# Nombre archivo: audio_manager
# Descripción: SFX y ambiente generados por síntesis (sin archivos externos)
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

	_sonidos["salto"] = _barrido(0.20, 280.0, 640.0, 0.45, 0)
	_sonidos["moneda"] = _dos_notas(880.0, 1320.0, 0.10, 0.40)
	_sonidos["dano"] = _barrido(0.35, 320.0, 70.0, 0.55, 2)
	_sonidos["emp"] = _barrido(0.55, 900.0, 90.0, 0.55, 3)
	_sonidos["fase"] = _dos_notas(520.0, 780.0, 0.07, 0.32)
	_sonidos["bloqueada"] = _dos_notas(180.0, 120.0, 0.10, 0.35)
	_sonidos["completo"] = _arpegio([523.25, 659.25, 783.99, 1046.5], 0.13, 0.40)
	_sonidos["gameover"] = _arpegio([440.0, 349.23, 261.63, 174.61], 0.20, 0.45)
	_sonidos["meta"] = _arpegio([659.25, 880.0, 1318.5], 0.10, 0.40)

	_musica = AudioStreamPlayer.new()
	_musica.stream = _ambiente()
	_musica.volume_db = -26.0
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

func _dos_notas(f0: float, f1: float, duracion: float, volumen: float) -> AudioStreamWAV:
	var n := int(RATE * duracion)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t := float(i) / float(n)
		var frecuencia := f0 if t < 0.5 else f1
		var v := sin(TAU * frecuencia * float(i) / float(RATE))
		var env := minf(t / 0.02, 1.0) * pow(1.0 - t, 1.2)
		_escribir(data, i, v * env * volumen)
	return _wav(data)

func _arpegio(notas: Array, duracion_nota: float, volumen: float) -> AudioStreamWAV:
	var por_nota := int(RATE * duracion_nota)
	var n := por_nota * notas.size()
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var indice_nota := int(i / por_nota)
		var frecuencia: float = notas[clampi(indice_nota, 0, notas.size() - 1)]
		var t_local := float(i % por_nota) / float(por_nota)
		var v := sin(TAU * frecuencia * float(i) / float(RATE))
		v += 0.3 * sin(TAU * frecuencia * 2.0 * float(i) / float(RATE))
		var env := minf(t_local / 0.02, 1.0) * pow(1.0 - t_local, 1.4)
		_escribir(data, i, v * env * volumen)
	return _wav(data)

func _ambiente() -> AudioStreamWAV:
	var duracion := 8.0
	var n := int(RATE * duracion)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t := float(i) / float(RATE)
		var lfo := 0.55 + 0.45 * sin(TAU * 0.125 * t)
		var v := 0.55 * sin(TAU * 55.0 * t)
		v += 0.25 * sin(TAU * 82.5 * t + 0.7)
		v += 0.12 * sin(TAU * 110.0 * t + 1.9)
		_escribir(data, i, v * lfo * 0.32)
	var w := _wav(data)
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = n
	return w
