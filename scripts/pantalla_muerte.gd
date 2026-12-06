class_name PantallaMuerte
extends Control

# Aparece al perder los 3 corazones.

signal nueva_partida_pedida
signal menu_principal_pedido

@onready var botonNuevaPartida := $CenterContainer/VBoxContainer/BotonNuevaPartida as Button


func _ready() -> void:
	botonNuevaPartida.grab_focus()


func _on_boton_nueva_partida_pressed() -> void:
	nueva_partida_pedida.emit()


func _on_boton_menu_principal_pressed() -> void:
	menu_principal_pedido.emit()
