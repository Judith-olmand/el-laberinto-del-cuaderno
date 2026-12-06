class_name Lobo
extends Area2D

# Velocidad en unidades del nivel por segundo (el caballero va a 200).
@export var velocidad := 125.0
@export var retardoInicial := 1.5
@export var segundosRecalculo := 0.35
@export var segundosAturdido := 1.5

var nivel: Nivel
var ruta := PackedVector2Array()
var indiceRuta := 0
var temporizadorRecalculo := 0.0
var aturdidoRestante := 0.0


func _ready() -> void:
	add_to_group("enemigos")


func iniciar(nivelActual: Nivel) -> void:
	nivel = nivelActual


# Posición (en coordenadas del nivel) del centro de su colisión.
func centro() -> Vector2:
	return position + ($CollisionShape2D as CollisionShape2D).position * scale


func _physics_process(delta: float) -> void:
	if nivel == null or not nivel.listo or nivel.caballero == null:
		return
	if retardoInicial > 0.0:
		retardoInicial -= delta
		return
	comprobarContacto()
	if aturdidoRestante > 0.0:
		aturdidoRestante -= delta
		return
	temporizadorRecalculo -= delta
	if temporizadorRecalculo <= 0.0:
		temporizadorRecalculo = segundosRecalculo
		perseguirCaballero()
	moverPorRuta(delta)


func perseguirCaballero() -> void:
	ruta = nivel.obtenerRuta(centro(), nivel.caballero.posicionPies())
	indiceRuta = 1


func moverPorRuta(delta: float) -> void:
	if indiceRuta >= ruta.size():
		return
	var diferencia := ruta[indiceRuta] - centro()
	var paso := velocidad * delta
	if diferencia.length() <= paso:
		position += diferencia
		indiceRuta += 1
	else:
		position += diferencia.normalized() * paso
	if absf(diferencia.x) > 0.01:
		($AnimatedSprite2D as AnimatedSprite2D).play("correrDerecha" if diferencia.x > 0.0 else "correrIzquierda")


func comprobarContacto() -> void:
	for cuerpo in get_overlapping_bodies():
		var caballeroTocado := cuerpo as Caballero
		if caballeroTocado != null and caballeroTocado.recibirGolpe():
			aturdidoRestante = segundosAturdido
