extends Node2D

@export var pool_size: int = 50
## Máximo de puntos sueltos (no soltados por enemigos) en el mapa a la vez.
@export var max_puntos_sueltos: int = 15

var bullet_scene: PackedScene = preload("res://scene/bullet/bullet.tscn")
var pool: Array = []

var _enemy_1: PackedScene = preload("res://scene/enemy/enemy_1.tscn")
var pool_enemy: Array = []

var _puntos: PackedScene = preload("res://scene/point/puntos.tscn")
var pool_puntos: Array = []
var puntos_value: int = 0

var _vida: PackedScene = preload("res://scene/personaje/vida.tscn")
var pool_vida: Array = []

var container_habilidad
var configuracion_

func _ready():
	process_mode = Node.PROCESS_MODE_DISABLED
	randomize()
	# Crear todos los objetos al inicio y guardarlos en su pool
	ready_bullet_pool()
	ready_enemy_1_pool()
	ready_puntos_pool()
	ready_vida_pool()

func get_bullet():
	for bullet in pool:
		if not bullet.active:
			return bullet
	return null  # Si todas están ocupadas (pool insuficiente)
func get_enemy():
	for enemy_1 in pool_enemy:
		if not enemy_1.active:
			return enemy_1
	return null
func get_puntos():
	# Un punto recogido sigue visible mientras vuela hacia la barra.
	for point in pool_puntos:
		if not point.active and not point.visible:
			return point
	return null
func get_vida():
	for vida in pool_vida:
		if not vida.active:
			return vida
	return null

func contar_puntos_sueltos() -> int:
	var n := 0
	for point in pool_puntos:
		if point.active and point.suelto:
			n += 1
	return n

func _posicion_en_area(area: Area2D):
	if !area: return null
	var collision_shape = area.get_node("CollisionShape2D")
	if !collision_shape or !collision_shape.shape: return null
	var shape = collision_shape.shape
	var spawn_pos = area.global_position
	if shape is RectangleShape2D:
		spawn_pos += Vector2(
			randf_range(-shape.size.x / 2, shape.size.x / 2),
			randf_range(-shape.size.y / 2, shape.size.y / 2)
		)
	return spawn_pos

# Función SEPARADA para hacer spawn
func spawn_puntos_in_area(area: Area2D):
	if contar_puntos_sueltos() >= max_puntos_sueltos:
		return null
	var point = get_puntos()
	var pos = _posicion_en_area(area)
	if !point or pos == null: return null
	point.activar(pos, true)
	return point

func spawn_vida_in_area(area: Area2D):
	var vida = get_vida()
	var pos = _posicion_en_area(area)
	if !vida or pos == null: return null
	vida.activar(pos)
	return vida

func ready_enemy_1_pool():
	for i in range(pool_size):
		var enemy_1 = _enemy_1.instantiate()
		enemy_1.process_mode = Node.PROCESS_MODE_DISABLED
		enemy_1.visible = false
		add_child(enemy_1)
		enemy_1.desactivar()
		pool_enemy.append(enemy_1)
func ready_bullet_pool():
	for i in range(pool_size):
		var bullet = bullet_scene.instantiate()
		bullet.visible = false
		bullet.set("active", false)   # variable que usará la bala
		add_child(bullet)
		pool.append(bullet)
func ready_puntos_pool():
	for i in range(100):
		var puntos = _puntos.instantiate()
		puntos.visible = false
		add_child(puntos)
		pool_puntos.append(puntos)
func ready_vida_pool():
	for i in range(10):
		var vida = _vida.instantiate()
		vida.visible = false
		add_child(vida)
		pool_vida.append(vida)

## Muestra hasta 3 mejoras al azar y pausa la partida.
## Solo se ofrecen tarjetas que siguen en la escena y tienen una acción conectada.
func generar_habilidad_aleatoria():
	var nivel = get_tree().current_scene
	var player = get_tree().get_first_node_in_group("player")
	puntos_value = 0
	if player:
		player.get_node("CanvasLayer/perfil/puntos").value = puntos_value

	container_habilidad = nivel.get_node_or_null("CanvasLayer/Control/Container_habilidad")
	configuracion_ = nivel.get_node_or_null("configuracion_nivel")
	if container_habilidad == null or configuracion_ == null:
		return

	var validas: Array = []
	for hijo in container_habilidad.get_children():
		if hijo.is_queued_for_deletion():
			continue
		var boton = hijo.get_node_or_null("fondo habilidad")
		if boton and boton.pressed.get_connections().size() > 0:
			validas.append(hijo)
	if validas.is_empty():
		return  # No queda ninguna mejora disponible: se sigue jugando.

	validas.shuffle()
	configuracion_.pause_ecenario()
	for hijo in validas.slice(0, 3):
		hijo.visible = true

func desactivar_habilidad():
	if container_habilidad:
		for hijo in container_habilidad.get_children():
			hijo.visible = false
	if configuracion_:
		configuracion_.reanudar_ecenario()

## Devuelve todos los objetos del pool a su estado inicial.
## Cada tipo se reinicia con su propio método reiniciar().
func reiniciar_pool():
	puntos_value = 0
	container_habilidad = null
	configuracion_ = null
	for pool_node in get_children():
		if pool_node.has_method("reiniciar"):
			pool_node.reiniciar()
