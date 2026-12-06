class_name Creditos
extends ColorRect

signal cerrado

@onready var botonCerrar := $CenterContainer/PanelContainer/VBoxContainer/BotonCerrar as Button


func abrir() -> void:
	show()
	botonCerrar.grab_focus()


func _on_boton_cerrar_pressed() -> void:
	hide()
	cerrado.emit()
