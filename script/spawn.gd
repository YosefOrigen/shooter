extends Node2D

@onready var label_timer: Label = $CanvasLayer/Label
var tiempo_actual: float = 0.0
@onready var player: CharacterBody2D = get_tree().get_first_node_in_group("player")
@onready var area_2d: Area2D = $Area2D

@onready var cooldown_enemy: Timer = $cooldown_enemy
@export var distance: int = 500
var enemy_active: bool = false

@onready var cooldown_puntos: Timer = $cooldown_puntos
var punto_active: bool = false

@onready var cooldown_vida: Timer = $cooldown_vida
var vida_active: bool = false

## Segundos entre apariciones (valores de balance, ajustables).
@export var intervalo_enemigo: float = 1.0
@export var intervalo_puntos: float = 2.0
@export var intervalo_vida: float = 10.0

func _ready() -> void:
	cooldown_enemy.wait_time = intervalo_enemigo
	cooldown_puntos.wait_time = intervalo_puntos
	cooldown_vida.wait_time = intervalo_vida

func _process(delta: float) -> void:
		## instanciar vida ##
	if vida_active == false:
		vida_active = true
		@warning_ignore("unused_variable")
		var vida = GamePool.spawn_vida_in_area(area_2d)
		cooldown_vida.start()
	
		## instanciar puntos  ##
	if punto_active  == false:
		punto_active = true
		@warning_ignore("unused_variable")
		var puntos = GamePool.spawn_puntos_in_area(area_2d)
		cooldown_puntos.start()
		
		## instanciar enemigo ##
	if enemy_active == false :
		cooldown_enemy.start()
		if !enemy_active:
			spawn_enemy()
			enemy_active = true
			
		## reloj game ##
	cronometro(delta)
	
func spawn_enemy():
	var enemy_1 = GamePool.get_enemy()
	if enemy_1:
		var angle = randf() * TAU
		var spawn_position = player.global_position + Vector2.RIGHT.rotated(angle) * distance
		enemy_1.activar(spawn_position)


	## tiempo transcurrido ##
func cronometro(_delta):
	tiempo_actual += _delta
	@warning_ignore("integer_division")
	var minutos = int(tiempo_actual) / 60
	var segundos = int(tiempo_actual) % 60
	label_timer.text = str(minutos).lpad(2, "0") + ":" + str(segundos).lpad(2, "0")
	
func _on_timer_timeout() -> void:
	enemy_active = false

func _on_cooldown_puntos_timeout() -> void:
	punto_active = false

func _on_cooldown_vida_timeout() -> void:
	vida_active = false
