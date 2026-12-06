class_name MenuPrincipal
extends Control

# Menú principal: nueva partida, créditos y salir.

signal nueva_partida_pedida

@onready var botonNuevaPartida := $CenterContainer/VBoxContainer/BotonNuevaPartida as Button
@onready var creditos := $Creditos as Creditos


func _ready() -> void:
	creditos.cerrado.connect(botonNuevaPartida.grab_focus)
	botonNuevaPartida.grab_focus()


func _on_boton_nueva_partida_pressed() -> void:
	nueva_partida_pedida.emit()


func _on_boton_creditos_pressed() -> void:
	creditos.abrir()


func _on_boton_salir_pressed() -> void:
	get_tree().quit()
