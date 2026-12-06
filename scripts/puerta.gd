class_name Puerta
extends Area2D

signal alcanzada


func _ready() -> void:
	body_entered.connect(_al_entrar_cuerpo)


func _al_entrar_cuerpo(cuerpo: Node2D) -> void:
	if cuerpo.is_in_group("caballero"):
		alcanzada.emit()
