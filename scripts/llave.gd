class_name TrozoLlave
extends Area2D

signal recogida

var yaRecogida := false


func _ready() -> void:
	add_to_group("llaves")
	body_entered.connect(_al_entrar_cuerpo)
	$AnimatedSprite2D.play("gira")


func _al_entrar_cuerpo(cuerpo: Node2D) -> void:
	if yaRecogida or not cuerpo.is_in_group("caballero"):
		return
	yaRecogida = true
	recogida.emit()
	queue_free()
