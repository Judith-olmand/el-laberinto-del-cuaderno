class_name Contador_Llaves
extends Panel

var llaves_consguidas: int = 0

@onready var llaves_label := $Label as Label


func _ready() -> void:
	llaves_label.set_text(str(llaves_consguidas))


func conseguir_llaves() -> void:
	llaves_consguidas += 1
	llaves_label.set_text(str(llaves_consguidas))


# Muestra el progreso en formato X/Y (se usa en el menú de pausa).
func establecer(recogidas: int, totales: int) -> void:
	llaves_label.set_text("%d/%d" % [recogidas, totales])
