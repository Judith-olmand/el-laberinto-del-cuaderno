class_name Juego
extends Node

enum Estado { MENU, JUGANDO, PUZLE, TERMINADO }

const NIVELES: Array[String] = [
	"res://scenes/niveles/nivel_1.tscn",
]
const ESCENA_MENU_PRINCIPAL := preload("res://scenes/ui/menu_principal.tscn")
const ESCENA_PANTALLA_FINAL := preload("res://scenes/ui/pantalla_final.tscn")
const ESCENA_PANTALLA_MUERTE := preload("res://scenes/ui/pantalla_muerte.tscn")
const SONIDOS: Array[String] = [
	"llave_recogida", "dano", "pieza_encajada", "nivel_completado",
]

@export var corazonesIniciales := 3

var corazonesRestantes := 3
var indiceNivel := 0
var nivelActual: Nivel
var estado := Estado.JUGANDO
var sonidos := {}
var capaPuzle: CanvasLayer
var pantallaFinal: Control
var menuPrincipal: MenuPrincipal
var pantallaMuerte: PantallaMuerte

@onready var contenedorNivel := $ContenedorNivel as Node2D
@onready var hud := $CanvasLayer/Hud as Hud
@onready var pausa_menu := $CanvasLayer/MenuPausa as MenuPausa


func _ready() -> void:
	for nombre in SONIDOS:
		sonidos[nombre] = load("res://assets/audio/%s.wav" % nombre)
	pausa_menu.reiniciar_pedido.connect(_al_reiniciar_desde_pausa)
	mostrarMenuPrincipal()


func mostrarMenuPrincipal() -> void:
	limpiarPantallas()
	if nivelActual != null:
		nivelActual.queue_free()
		nivelActual = null
	estado = Estado.MENU
	hud.visible = false
	capaPuzle = CanvasLayer.new()
	capaPuzle.layer = 10
	add_child(capaPuzle)
	menuPrincipal = ESCENA_MENU_PRINCIPAL.instantiate() as MenuPrincipal
	menuPrincipal.nueva_partida_pedida.connect(reiniciarPartida)
	capaPuzle.add_child(menuPrincipal)


# Elimina cualquier pantalla superpuesta (menú, puzle, muerte, victoria).
func limpiarPantallas() -> void:
	if capaPuzle != null:
		capaPuzle.queue_free()
		capaPuzle = null
	menuPrincipal = null
	pantallaMuerte = null


func _al_reiniciar_desde_pausa() -> void:
	get_tree().paused = false
	pausa_menu.hide()
	reiniciarPartida()


func reiniciarPartida() -> void:
	limpiarPantallas()
	hud.visible = true
	corazonesRestantes = corazonesIniciales
	indiceNivel = 0
	cargarNivel(indiceNivel)


func cargarNivel(indice: int) -> void:
	if nivelActual != null:
		nivelActual.queue_free()
		nivelActual = null

	var escena := load(NIVELES[indice]) as PackedScene
	nivelActual = escena.instantiate() as Nivel
	nivelActual.llave_recogida.connect(_al_recoger_llave)
	nivelActual.caballero_golpeado.connect(_al_ser_golpeado)
	nivelActual.puerta_alcanzada.connect(iniciarPuzle)
	nivelActual.mensaje.connect(func(texto: String) -> void: hud.mostrarMensaje(texto))
	contenedorNivel.add_child(nivelActual)

	hud.actualizarLlaves(0, nivelActual.llavesTotales)
	hud.actualizarCorazones(corazonesRestantes)
	pausa_menu.contador_llave.establecer(0, nivelActual.llavesTotales)
	estado = Estado.JUGANDO


func reproducirSonido(nombre: String) -> void:
	var flujo := sonidos.get(nombre) as AudioStream
	if flujo == null:
		return
	var reproductor := AudioStreamPlayer.new()
	reproductor.stream = flujo
	add_child(reproductor)
	reproductor.finished.connect(reproductor.queue_free)
	reproductor.play()


# ---------- Eventos del nivel ----------

func _al_recoger_llave() -> void:
	reproducirSonido("llave_recogida")
	hud.actualizarLlaves(nivelActual.llavesRecogidas, nivelActual.llavesTotales)
	pausa_menu.contador_llave.establecer(nivelActual.llavesRecogidas, nivelActual.llavesTotales)



func _al_ser_golpeado() -> void:
	if estado != Estado.JUGANDO:
		return
	corazonesRestantes -= 1
	reproducirSonido("dano")
	hud.actualizarCorazones(corazonesRestantes)
	if corazonesRestantes <= 0:
		perderPartida()


func perderPartida() -> void:
	estado = Estado.TERMINADO
	nivelActual.caballero.puedeMoverse = false
	nivelActual.process_mode = Node.PROCESS_MODE_DISABLED
	capaPuzle = CanvasLayer.new()
	capaPuzle.layer = 5
	add_child(capaPuzle)
	pantallaMuerte = ESCENA_PANTALLA_MUERTE.instantiate() as PantallaMuerte
	pantallaMuerte.nueva_partida_pedida.connect(reiniciarPartida)
	pantallaMuerte.menu_principal_pedido.connect(mostrarMenuPrincipal)
	capaPuzle.add_child(pantallaMuerte)



# ---------- Mini-puzle de la llave ----------

func iniciarPuzle() -> void:
	if estado != Estado.JUGANDO:
		return
	estado = Estado.PUZLE
	nivelActual.process_mode = Node.PROCESS_MODE_DISABLED
	capaPuzle = CanvasLayer.new()
	capaPuzle.layer = 5
	add_child(capaPuzle)
	var puzle := PuzleLlave.new()
	capaPuzle.add_child(puzle)
	puzle.iniciar(nivelActual.llavesTotales)
	puzle.pieza_encajada.connect(func() -> void: reproducirSonido("pieza_encajada"))
	puzle.completado.connect(_al_completar_puzle)


func _al_completar_puzle() -> void:
	capaPuzle.queue_free()
	capaPuzle = null
	reproducirSonido("nivel_completado")
	if indiceNivel + 1 < NIVELES.size():
		indiceNivel += 1
		cargarNivel(indiceNivel)
	else:
		mostrarVictoria()


func mostrarVictoria() -> void:
	estado = Estado.TERMINADO
	capaPuzle = CanvasLayer.new()
	capaPuzle.layer = 5
	add_child(capaPuzle)
	pantallaFinal = ESCENA_PANTALLA_FINAL.instantiate() as PantallaFinal
	capaPuzle.add_child(pantallaFinal)
	pantallaFinal.aceptado.connect(_al_aceptar_final)


func _al_aceptar_final() -> void:
	mostrarMenuPrincipal()


# ---------- Entrada ----------

func _unhandled_input(input_event: InputEvent) -> void:
	if input_event.is_action_pressed(&"pantalla_completa"):
		var mode := DisplayServer.window_get_mode()
		if mode == DisplayServer.WINDOW_MODE_FULLSCREEN or \
				mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		get_tree().root.set_input_as_handled()


	elif input_event.is_action_pressed(&"pausa"):
		if estado != Estado.JUGANDO:
			return
		var tree := get_tree()
		tree.paused = not tree.paused
		if tree.paused:
			pausa_menu.abrir()
		else:
			pausa_menu.cerrar()
		get_tree().root.set_input_as_handled()
