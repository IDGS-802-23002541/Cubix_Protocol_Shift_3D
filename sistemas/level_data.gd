# Nombre archivo: level_data
# Descripción: Configuración data-driven de cada sector (nivel)
# Autor: Aideé Vanessa Casillas Tapia

class_name LevelData
extends Resource

@export var id: int = 1
@export var nombre: String = "SECTOR"
@export var subtitulo: String = ""
@export_multiline var tutorial: String = ""

@export_group("Dificultad")
@export var longitud_m: float = 350.0
@export var velocidad_base: float = 12.0
@export var boost_speed: float = 22.0
## 2 = NORMAL + STDIN, 3 = + STDOUT, 4 = + STDERR
@export_range(2, 4) var fases_activas: int = 2
## Probabilidad de que un bloque contenga obstáculos (0 = solo monedas)
@export_range(0.0, 1.0) var densidad: float = 0.35

@export_group("Fases dimensionales")
## Segundos que dura una fase antes de volver a NORMAL
@export var duracion_fase: float = 5.0
## Segundos de recarga tras una expiración automática
@export var recarga_fase: float = 1.0

@export_group("Persecución")
@export var usa_purga: bool = false
## Metros por segundo que el Muro de Purga supera a la velocidad base del jugador
@export var purga_ventaja: float = 2.5

@export_group("Ambiente")
@export var color_fondo: Color = Color(0.012, 0.02, 0.05, 1.0)
@export var color_niebla: Color = Color(0.02, 0.07, 0.14, 1.0)
@export var energia_luz: float = 1.1
