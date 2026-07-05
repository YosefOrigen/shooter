extends Node2D

@export var pool_size: int = 50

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
var cant_hijo_habilidad 
var configuracion_

func _ready():
	process_mode = Node.PROCESS_MODE_DISABLED
	randomize()
	# Crear todas las balas al inicio y guardarlas en el pool
	ready_bullet_pool()
	ready_enemy_1_pool()
	ready_puntos_pool()
	ready_vida_pool()

func get_bullet():
	for bullet in pool:
		if not bullet.get("active"):
			return bullet
	return null  # Si todas están ocupadas (pool insuficiente)
func get_enemy():
	for enemy_1 in pool_enemy:
		if not enemy_1.visible:
			enemy_1.process_mode = Node.PROCESS_MODE_INHERIT
			return enemy_1
	return null
func get_puntos():
	for point in pool_puntos:
		if not point.visible:
			return point
	return null
func get_vida():
	for vida in pool_vida:
		if not vida.visible:
			vida.process_mode = Node.PROCESS_MODE_DISABLED
			return vida
	return null
	
# Función SEPARADA para hacer spawn
func spawn_puntos_in_area(area: Area2D):
	var point = get_puntos()
	if !point or !area: return null
	
	var collision_shape = area.get_node("CollisionShape2D")
	if !collision_shape or !collision_shape.shape: return null
	
	var shape = collision_shape.shape
	var spawn_pos = area.global_position
	
	if shape is RectangleShape2D:
		spawn_pos += Vector2(
			randf_range(-shape.size.x / 2, shape.size.x / 2),
			randf_range(-shape.size.y / 2, shape.size.y / 2)
		)
	point.global_position = spawn_pos
	point.visible = true
	point.active = true
	return point

func spawn_vida_in_area(area: Area2D):
	var vida = get_vida()
	if !vida or !area: return null
	
	var collision_shape = area.get_node("CollisionShape2D")
	if !collision_shape or !collision_shape.shape: return null
	
	var shape = collision_shape.shape
	var spawn_pos = area.global_position
	
	if shape is RectangleShape2D:
		spawn_pos += Vector2(
			randf_range(-shape.size.x / 2, shape.size.x / 2),
			randf_range(-shape.size.y / 2, shape.size.y / 2)
		)
	vida.global_position = spawn_pos
	vida.visible = true
	#vida.active = true
	return vida
	
func ready_enemy_1_pool():
	for i in range(pool_size):
		var enemy_1 = _enemy_1.instantiate()
		enemy_1.process_mode = Node.PROCESS_MODE_DISABLED
		enemy_1.visible = false
		add_child(enemy_1)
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
		vida.process_mode = Node.PROCESS_MODE_DISABLED
		add_child(vida)
		pool_vida.append(vida)

func generar_habilidad_aleatoria():
	var barra_punto = get_node("/root/nivel/player/CanvasLayer/perfil/puntos")
	puntos_value = 0
	barra_punto.value = puntos_value
	
	if not is_inside_tree():
		call_deferred("generar_habilidad_aleatoria")
		return
	if container_habilidad == null:
		container_habilidad = get_node("/root/nivel/CanvasLayer/Control/Container_habilidad")
	
	cant_hijo_habilidad = container_habilidad.get_child_count()
	var aleatorio_habilidad = range(cant_hijo_habilidad) 
	aleatorio_habilidad.shuffle()
	var selet_habilidad = aleatorio_habilidad.slice(0, 3)
	configuracion_ = get_node("/root/nivel/configuracion_nivel")
	configuracion_.pause_ecenario()
	
	for index in selet_habilidad:
		var hijo = container_habilidad.get_child(index)
		hijo.visible = true

func desactivar_habilidad():
	for i in range(cant_hijo_habilidad):
		var hijo = container_habilidad.get_child(i)
		hijo.visible = false
	configuracion_.reanudar_ecenario()

func reiniciar_pool():
	puntos_value = 0
	for pool_node in get_children():
		pool_node.visible = false
		pool_node.active = false
		pool_node.set_deferred("monitoring", false)
		pool_node.timer.stop()
