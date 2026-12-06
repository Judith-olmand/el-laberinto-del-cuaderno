class_name PuzleLlave
extends Control

# Mini-puzle: se arrastran las piezas para reconstruir la llave.

signal pieza_encajada
signal completado

const HOJA_LLAVE := preload("res://assets/sprites/llave/spritesheet.png")
const REGION_LLAVE := Rect2(366, 0, 183, 436)
const ESCALA := 1.5
const DISTANCIA_ENCAJE := 70.0
const FUENTE := preload("res://assets/fonts/ArchitectsDaughter.ttf")

var piezas: Array[TextureRect] = []
var posicionesCorrectas: Array[Vector2] = []
var piezaArrastrada: TextureRect
var desplazamiento := Vector2.ZERO
var piezasEncajadas := 0
var terminado := false


func iniciar(numeroPiezas: int) -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	var fondo := ColorRect.new()
	fondo.color = Color(1, 0.97, 0.85, 0.97)
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)

	var titulo := Label.new()
	titulo.text = "¡Encaja las piezas de la llave!"
	titulo.add_theme_font_override("font", FUENTE)
	titulo.add_theme_font_size_override("font_size", 64)
	titulo.add_theme_color_override("font_color", Color(0.1, 0.1, 0.1))
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.position = Vector2(0, 70)
	titulo.size = Vector2(1300, 90)
	add_child(titulo)

	var anchoLlave := REGION_LLAVE.size.x * ESCALA
	var origenLlave := Vector2((1300.0 - anchoLlave) / 2.0, 200.0)

	# Primero las siluetas (huecos), después las piezas encima.
	for i in numeroPiezas:
		var region := regionDePieza(i, numeroPiezas)
		var posicion := origenLlave + Vector2(0.0, (region.position.y - REGION_LLAVE.position.y) * ESCALA)
		posicionesCorrectas.append(posicion)
		var hueco := crearTextura(region)
		hueco.position = posicion
		hueco.modulate = Color(0.1, 0.1, 0.1, 0.3)
		hueco.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(hueco)

	var posicionesBandeja: Array[Vector2] = []
	for i in numeroPiezas:
		posicionesBandeja.append(Vector2(110 + (i % 3) * 400 + randf_range(-20, 20), 950 + (i / 3) * 240 + randf_range(-10, 10)))
	posicionesBandeja.shuffle()
	for i in numeroPiezas:
		var pieza := crearTextura(regionDePieza(i, numeroPiezas))
		pieza.position = posicionesBandeja[i]
		pieza.set_meta("indice", i)
		pieza.set_meta("encajada", false)
		pieza.gui_input.connect(_al_recibir_entrada.bind(pieza))
		add_child(pieza)
		piezas.append(pieza)


func regionDePieza(indice: int, total: int) -> Rect2:
	var arriba := roundf(indice * REGION_LLAVE.size.y / total)
	var abajo := roundf((indice + 1) * REGION_LLAVE.size.y / total)
	return Rect2(REGION_LLAVE.position.x, REGION_LLAVE.position.y + arriba, REGION_LLAVE.size.x, abajo - arriba)


func crearTextura(region: Rect2) -> TextureRect:
	var fotograma := AtlasTexture.new()
	fotograma.atlas = HOJA_LLAVE
	fotograma.region = region
	var rect := TextureRect.new()
	rect.texture = fotograma
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.size = region.size * ESCALA
	return rect


func _al_recibir_entrada(evento: InputEvent, pieza: TextureRect) -> void:
	if terminado or pieza.get_meta("encajada"):
		return
	var boton := evento as InputEventMouseButton
	if boton != null and boton.button_index == MOUSE_BUTTON_LEFT and boton.pressed:
		piezaArrastrada = pieza
		desplazamiento = get_local_mouse_position() - pieza.position
		pieza.move_to_front()


# Captura global del arrastre para que la pieza siga al cursor aunque salga de su rectángulo.
func _input(evento: InputEvent) -> void:
	if piezaArrastrada == null:
		return
	if evento is InputEventMouseMotion:
		piezaArrastrada.position = get_local_mouse_position() - desplazamiento
	elif evento is InputEventMouseButton:
		var boton := evento as InputEventMouseButton
		if boton.button_index == MOUSE_BUTTON_LEFT and not boton.pressed:
			var pieza := piezaArrastrada
			piezaArrastrada = null
			intentarEncajar(pieza)


func intentarEncajar(pieza: TextureRect) -> void:
	var destino := posicionesCorrectas[pieza.get_meta("indice")]
	if pieza.position.distance_to(destino) > DISTANCIA_ENCAJE:
		return
	pieza.position = destino
	pieza.set_meta("encajada", true)
	pieza.mouse_filter = Control.MOUSE_FILTER_IGNORE
	piezasEncajadas += 1
	pieza_encajada.emit()
	if piezasEncajadas >= piezas.size():
		terminado = true
		await get_tree().create_timer(1.0).timeout
		completado.emit()
