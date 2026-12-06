class_name Hud
extends Control

const TEXTURA_CORAZON_LLENO := preload("res://assets/sprites/corazon/corazon.png")
const TEXTURA_CORAZON_VACIO := preload("res://assets/sprites/corazon/corazon_vacio.png")
const TEXTURA_POCION_LLENA := preload("res://assets/sprites/pocion/pocion.png")
const TEXTURA_POCION_VACIA := preload("res://assets/sprites/pocion/pocion_vacia.png")
const HOJA_LLAVE := preload("res://assets/sprites/llave/spritesheet.png")

@onready var iconoLlave := $Marco/Barra/Llaves/IconoLlave as TextureRect
@onready var etiquetaLlaves := $Marco/Barra/Llaves/EtiquetaLlaves as Label
@onready var corazones: Array[TextureRect] = [
	$Marco/Barra/Corazones/Corazon1 as TextureRect,
	$Marco/Barra/Corazones/Corazon2 as TextureRect,
	$Marco/Barra/Corazones/Corazon3 as TextureRect,
]
@onready var pociones: Array[TextureRect] = [
	$Marco/Barra/Pociones/Pocion1 as TextureRect,
	$Marco/Barra/Pociones/Pocion2 as TextureRect,
	$Marco/Barra/Pociones/Pocion3 as TextureRect,
]
@onready var etiquetaMensaje := $Mensaje as Label

var temporizadorMensaje: Tween


func _ready() -> void:
	var fotograma := AtlasTexture.new()
	fotograma.atlas = HOJA_LLAVE
	fotograma.region = Rect2(366, 0, 183, 436)
	iconoLlave.texture = fotograma
	etiquetaMensaje.modulate.a = 0.0
	actualizarLlaves(0, 0)
	actualizarCorazones(corazones.size())
	actualizarPociones(0)


# Contador de llaves en formato X/Y (por ejemplo 1/5).
func actualizarLlaves(recogidas: int, totales: int) -> void:
	etiquetaLlaves.text = "%d/%d" % [recogidas, totales]


# Corazones con color = vidas activas; sin color = vidas perdidas.
func actualizarCorazones(corazonesRestantes: int) -> void:
	for i in corazones.size():
		corazones[i].texture = TEXTURA_CORAZON_LLENO if i < corazonesRestantes else TEXTURA_CORAZON_VACIO


# Tres huecos de poción: en gris los vacíos y en color los que se llevan en el inventario.
func actualizarPociones(pocionesGuardadas: int) -> void:
	for i in pociones.size():
		pociones[i].texture = TEXTURA_POCION_LLENA if i < pocionesGuardadas else TEXTURA_POCION_VACIA


func mostrarMensaje(texto: String, segundos := 2.0) -> void:
	etiquetaMensaje.text = texto
	if temporizadorMensaje != null:
		temporizadorMensaje.kill()
	etiquetaMensaje.modulate.a = 1.0
	temporizadorMensaje = create_tween()
	temporizadorMensaje.tween_interval(segundos)
	temporizadorMensaje.tween_property(etiquetaMensaje, "modulate:a", 0.0, 0.5)
