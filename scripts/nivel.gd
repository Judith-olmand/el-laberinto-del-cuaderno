class_name Nivel
extends Node2D

signal llave_recogida
signal caballero_golpeado
signal puerta_alcanzada
signal mensaje(texto: String)

# Tamaño de cada celda de la cuadrícula de búsqueda de caminos (unidades del nivel).
const TAMANO_CELDA := 24.0

@export var tamanoMapa := Vector2(1064, 1064)
# Radio con el que se comprueba si una celda toca una pared.
@export var radioCelda := 8.0

var caballero: Caballero
var llaves: Array[TrozoLlave] = []
var llavesTotales := 0
var llavesRecogidas := 0
var listo := false
var cuadricula: AStarGrid2D
var columnas := 0
var filas := 0
var enfriamientoMensaje := 0.0


func _ready() -> void:
	caballero = $Caballero as Caballero
	caballero.golpeado.connect(func() -> void: caballero_golpeado.emit())

	for hijo in get_children():
		if hijo is TrozoLlave:
			llaves.append(hijo)
			hijo.recogida.connect(_al_recoger_llave)
		elif hijo is Puerta:
			hijo.alcanzada.connect(_al_alcanzar_puerta)
	llavesTotales = llaves.size()

	# Esperamos a que el motor de físicas conozca las paredes antes de analizar el mapa.
	await get_tree().physics_frame
	await get_tree().physics_frame
	construirCuadricula()
	for hijo in get_children():
		if hijo is TrozoLlave:
			hijo.position = ajustarALibre(hijo.position)
	for hijo in get_children():
		if hijo is Lobo:
			hijo.iniciar(self)
	listo = true


func _process(delta: float) -> void:
	enfriamientoMensaje -= delta


func _al_recoger_llave() -> void:
	llavesRecogidas += 1
	llave_recogida.emit()



func _al_alcanzar_puerta() -> void:
	if llavesRecogidas >= llavesTotales:
		puerta_alcanzada.emit()
	elif enfriamientoMensaje <= 0.0:
		enfriamientoMensaje = 2.0
		mensaje.emit("¡Te faltan trozos de llave!")


func llaveMasCercana(punto: Vector2) -> Node2D:
	var mejor: Node2D = null
	var mejorDistancia := INF
	for llave in llaves:
		if is_instance_valid(llave):
			var distancia := llave.position.distance_to(punto)
			if distancia < mejorDistancia:
				mejorDistancia = distancia
				mejor = llave
	return mejor


# ---------- Mapa y búsqueda de caminos ----------

func construirCuadricula() -> void:
	columnas = int(ceilf(tamanoMapa.x / TAMANO_CELDA))
	filas = int(ceilf(tamanoMapa.y / TAMANO_CELDA))
	cuadricula = AStarGrid2D.new()
	cuadricula.region = Rect2i(0, 0, columnas, filas)
	cuadricula.cell_size = Vector2(TAMANO_CELDA, TAMANO_CELDA)
	cuadricula.offset = Vector2(TAMANO_CELDA, TAMANO_CELDA) / 2.0
	cuadricula.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	cuadricula.update()

	# Rasteriza las formas estáticas de las paredes directamente en la cuadrícula.
	# Evita una consulta al motor de físicas por cada celda (miles de consultas por nivel).
	for nodo in find_children("*", "CollisionPolygon2D", true, false):
		var poligono := nodo as CollisionPolygon2D
		var cuerpo := poligono.get_parent() as StaticBody2D
		if cuerpo == null or not cuerpo.get_collision_layer_value(1) or poligono.disabled:
			continue
		marcarPoligonoEnCuadricula(puntosEnNivel(poligono, poligono.polygon))

	for nodo in find_children("*", "CollisionShape2D", true, false):
		var colision := nodo as CollisionShape2D
		var cuerpo := colision.get_parent() as StaticBody2D
		if cuerpo == null or not cuerpo.get_collision_layer_value(1) or colision.disabled:
			continue
		var forma := colision.shape as RectangleShape2D
		if forma == null:
			continue
		var mitad := forma.size / 2.0
		var esquinas := PackedVector2Array([
			Vector2(-mitad.x, -mitad.y), Vector2(mitad.x, -mitad.y),
			Vector2(mitad.x, mitad.y), Vector2(-mitad.x, mitad.y),
		])
		marcarPoligonoEnCuadricula(puntosEnNivel(colision, esquinas))


func puntosEnNivel(origen: Node2D, puntosLocales: PackedVector2Array) -> PackedVector2Array:
	var resultado := PackedVector2Array()
	for punto in puntosLocales:
		resultado.append(to_local(origen.to_global(punto)))
	return resultado


func marcarPoligonoEnCuadricula(puntos: PackedVector2Array) -> void:
	if puntos.size() < 3:
		return
	var minimo := puntos[0]
	var maximo := puntos[0]
	for punto in puntos:
		minimo = minimo.min(punto)
		maximo = maximo.max(punto)
	var margen := radioCelda
	var inicioX := clampi(int(floorf((minimo.x - margen) / TAMANO_CELDA)), 0, columnas - 1)
	var finX := clampi(int(ceilf((maximo.x + margen) / TAMANO_CELDA)), 0, columnas - 1)
	var inicioY := clampi(int(floorf((minimo.y - margen) / TAMANO_CELDA)), 0, filas - 1)
	var finY := clampi(int(ceilf((maximo.y + margen) / TAMANO_CELDA)), 0, filas - 1)
	for x in range(inicioX, finX + 1):
		for y in range(inicioY, finY + 1):
			var centro := (Vector2(x, y) + Vector2(0.5, 0.5)) * TAMANO_CELDA
			if Geometry2D.is_point_in_polygon(centro, puntos) or distanciaAlContorno(centro, puntos) <= margen:
				cuadricula.set_point_solid(Vector2i(x, y), true)


func distanciaAlContorno(punto: Vector2, poligono: PackedVector2Array) -> float:
	var distanciaMinima := INF
	for i in poligono.size():
		var inicio := poligono[i]
		var fin := poligono[(i + 1) % poligono.size()]
		var segmento := fin - inicio
		var proporcion := 0.0
		if segmento.length_squared() > 0.0:
			proporcion = clampf((punto - inicio).dot(segmento) / segmento.length_squared(), 0.0, 1.0)
		distanciaMinima = minf(distanciaMinima, punto.distance_to(inicio + segmento * proporcion))
	return distanciaMinima


func celdaDe(punto: Vector2) -> Vector2i:
	return Vector2i(
		clampi(int(punto.x / TAMANO_CELDA), 0, columnas - 1),
		clampi(int(punto.y / TAMANO_CELDA), 0, filas - 1))


func esCeldaLibre(punto: Vector2) -> bool:
	if cuadricula == null:
		return true
	return not cuadricula.is_point_solid(celdaDe(punto))


# Celda libre más cercana a un punto (busca en anillos crecientes).
func celdaLibreCercana(punto: Vector2) -> Vector2i:
	var celda := celdaDe(punto)
	if not cuadricula.is_point_solid(celda):
		return celda
	for radio in range(1, 9):
		for dx in range(-radio, radio + 1):
			for dy in range(-radio, radio + 1):
				if maxi(absi(dx), absi(dy)) != radio:
					continue
				var candidata := celda + Vector2i(dx, dy)
				if cuadricula.is_in_boundsv(candidata) and not cuadricula.is_point_solid(candidata):
					return candidata
	return celda


func ajustarALibre(punto: Vector2) -> Vector2:
	if esCeldaLibre(punto):
		return punto
	var celda := celdaLibreCercana(punto)
	return (Vector2(celda) + Vector2(0.5, 0.5)) * TAMANO_CELDA


# Camino (puntos en coordenadas del nivel) entre dos puntos, rodeando las paredes.
func obtenerRuta(desde: Vector2, hasta: Vector2) -> PackedVector2Array:
	if cuadricula == null:
		return PackedVector2Array()
	return cuadricula.get_point_path(celdaLibreCercana(desde), celdaLibreCercana(hasta))
