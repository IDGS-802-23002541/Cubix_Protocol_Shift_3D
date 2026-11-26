# Nombre archivo: patrones
# Descripción: Biblioteca de patrones de obstáculos para generar pistas justas
# Autor: Aideé Vanessa Casillas Tapia

class_name Patrones
extends RefCounted

## El carril 3 significa "elige un carril al azar" al construir el bloque.
const CARRIL_ALEATORIO := 3

## Cada patrón indica cuántas fases debe tener desbloqueadas el nivel (2, 3 o 4)
## y las piezas que se colocan dentro del bloque de 25 metros.
const TODOS := [
	{
		"id": "descanso", "fases": 2, "peso": 4.0,
		"piezas": [{"tipo": "moneda", "carril": CARRIL_ALEATORIO, "z": -12.0}],
	},
	{
		"id": "monedas_fila", "fases": 2, "peso": 3.0,
		"piezas": [
			{"tipo": "moneda", "carril": CARRIL_ALEATORIO, "z": -4.0},
			{"tipo": "moneda", "carril": CARRIL_ALEATORIO, "z": -11.0},
			{"tipo": "moneda", "carril": CARRIL_ALEATORIO, "z": -18.0},
		],
	},
	{
		"id": "piramide_centro", "fases": 2, "peso": 3.0,
		"piezas": [
			{"tipo": "piramide", "carril": 1, "z": -12.0},
			{"tipo": "moneda", "carril": CARRIL_ALEATORIO, "z": -21.0},
		],
	},
	{
		"id": "piramide_izquierda", "fases": 2, "peso": 2.5,
		"piezas": [
			{"tipo": "piramide", "carril": 0, "z": -12.0},
			{"tipo": "moneda", "carril": 2, "z": -12.0},
		],
	},
	{
		"id": "piramide_derecha", "fases": 2, "peso": 2.5,
		"piezas": [
			{"tipo": "piramide", "carril": 2, "z": -12.0},
			{"tipo": "moneda", "carril": 0, "z": -12.0},
		],
	},
	{
		"id": "puerta_doble", "fases": 2, "peso": 2.0,
		"piezas": [
			{"tipo": "piramide", "carril": 0, "z": -12.0},
			{"tipo": "piramide", "carril": 2, "z": -12.0},
			{"tipo": "moneda", "carril": 1, "z": -12.0},
		],
	},
	{
		"id": "muro_verde", "fases": 2, "peso": 3.0,
		"piezas": [
			{"tipo": "muro_verde", "carril": 1, "z": -12.0},
			{"tipo": "moneda", "carril": CARRIL_ALEATORIO, "z": -4.0},
		],
	},
	{
		"id": "muro_magenta", "fases": 3, "peso": 3.0,
		"piezas": [
			{"tipo": "muro_magenta", "carril": 1, "z": -12.0},
			{"tipo": "moneda", "carril": CARRIL_ALEATORIO, "z": -4.0},
		],
	},
	{
		"id": "muro_naranja", "fases": 4, "peso": 3.0,
		"piezas": [
			{"tipo": "muro_naranja", "carril": 1, "z": -12.0},
			{"tipo": "moneda", "carril": CARRIL_ALEATORIO, "z": -4.0},
		],
	},
	{
		"id": "verde_y_piramide", "fases": 2, "peso": 2.0,
		"piezas": [
			{"tipo": "muro_verde", "carril": 1, "z": -6.0},
			{"tipo": "piramide", "carril": CARRIL_ALEATORIO, "z": -20.0},
		],
	},
	{
		"id": "magenta_y_piramide", "fases": 3, "peso": 2.0,
		"piezas": [
			{"tipo": "muro_magenta", "carril": 1, "z": -6.0},
			{"tipo": "piramide", "carril": CARRIL_ALEATORIO, "z": -20.0},
		],
	},
	{
		"id": "naranja_y_piramide", "fases": 4, "peso": 2.0,
		"piezas": [
			{"tipo": "muro_naranja", "carril": 1, "z": -6.0},
			{"tipo": "piramide", "carril": CARRIL_ALEATORIO, "z": -20.0},
		],
	},
	{
		"id": "doble_fase", "fases": 3, "peso": 1.5,
		"piezas": [
			{"tipo": "muro_verde", "carril": 1, "z": -5.0},
			{"tipo": "muro_magenta", "carril": 1, "z": -18.0},
		],
	},
	{
		"id": "triple_fase", "fases": 4, "peso": 1.0,
		"piezas": [
			{"tipo": "muro_verde", "carril": 1, "z": -4.0},
			{"tipo": "muro_magenta", "carril": 1, "z": -13.0},
			{"tipo": "muro_naranja", "carril": 1, "z": -22.0},
		],
	},
]

## Devuelve el patrón de descanso (solo monedas) para los primeros bloques.
static func descanso() -> Array:
	return [
		{"tipo": "moneda", "carril": CARRIL_ALEATORIO, "z": -10.0},
		{"tipo": "moneda", "carril": CARRIL_ALEATORIO, "z": -18.0},
	]

static func pool(fases_activas: int) -> Array:
	var salida: Array = []
	for patron in TODOS:
		if int(patron.fases) <= fases_activas:
			salida.append(patron)
	return salida

static func buscar(id: String) -> Dictionary:
	for patron in TODOS:
		if String(patron.id) == id:
			return patron
	return {}

## Un patrón es "muro" si contiene un muro de ancho completo.
static func es_muro(patron: Dictionary) -> bool:
	for pieza in patron.piezas:
		if String(pieza.tipo).begins_with("muro"):
			return true
	return false
