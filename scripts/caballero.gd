class_name Caballero
extends CharacterBody2D

signal golpeado

@export var velocidad := 200.0
@export var duracionInvulnerabilidad := 1.5

# Última dirección en la que se movió (para lanzar la poción).
var direccionMirada := Vector2.DOWN
var invulnerableRestante := 0.0
var puedeMoverse := true
# Orden de pulsación: la última flecha pulsada manda (movimiento en 4 direcciones).
var accionesPulsadas: Array[StringName] = []

const ACCIONES := {
	&"mov_derecha": Vector2.RIGHT,
	&"mov_izquierda": Vector2.LEFT,
	&"mov_abajo": Vector2.DOWN,
	&"mov_arriba": Vector2.UP,
}


func _ready() -> void:
	add_to_group("caballero")


func _physics_process(delta: float) -> void:
	actualizarInvulnerabilidad(delta)

	var direccion := Vector2.ZERO
	if puedeMoverse:
		direccion = leerDireccion()
	# La velocidad se ajusta a la escala del nivel para que todos se jueguen igual.
	var escalaNivel := 1.0
	var padre := get_parent() as Node2D
	if padre != null:
		escalaNivel = padre.scale.x
	velocity = direccion * velocidad * escalaNivel
	move_and_slide()
	animarCaballero(direccion)


func leerDireccion() -> Vector2:
	for accion in ACCIONES:
		if Input.is_action_just_pressed(accion):
			accionesPulsadas.erase(accion)
			accionesPulsadas.append(accion)
		elif not Input.is_action_pressed(accion):
			accionesPulsadas.erase(accion)
	if accionesPulsadas.is_empty():
		return Vector2.ZERO
	var direccion: Vector2 = ACCIONES[accionesPulsadas.back()]
	direccionMirada = direccion
	return direccion


func animarCaballero(direccion: Vector2) -> void:
	var sprite := $AnimatedSprite2D as AnimatedSprite2D
	if direccion == Vector2.ZERO:
		sprite.play("quieto")
	elif direccion.x > 0.0 or direccion.y < 0.0:
		sprite.play("correrDerecha")
	else:
		sprite.play("correrIzquierda")


# Posición (en coordenadas del nivel) de los pies del caballero: donde está su colisión.
func posicionPies() -> Vector2:
	return position + ($CollisionShape2D as CollisionShape2D).position * scale


# Devuelve true si el golpe se ha aplicado (no estaba en periodo de invulnerabilidad).
func recibirGolpe() -> bool:
	if invulnerableRestante > 0.0:
		return false
	invulnerableRestante = duracionInvulnerabilidad
	golpeado.emit()
	return true


func actualizarInvulnerabilidad(delta: float) -> void:
	if invulnerableRestante > 0.0:
		invulnerableRestante -= delta
		# Parpadeo mientras es invulnerable.
		modulate.a = 0.35 if int(invulnerableRestante * 10.0) % 2 == 0 else 1.0
		if invulnerableRestante <= 0.0:
			modulate.a = 1.0
