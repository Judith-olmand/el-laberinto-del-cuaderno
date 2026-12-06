class_name PantallaFinal
extends Control

# Pantalla de victoria: princesa rescatada.

signal aceptado

@onready var botonMenuPrincipal := $CenterContainer/VBoxContainer/BotonMenuPrincipal as Button


func _ready() -> void:
	botonMenuPrincipal.grab_focus()


func _on_boton_menu_principal_pressed() -> void:
	aceptado.emit()
