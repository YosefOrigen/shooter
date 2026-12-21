extends CharacterBody2D
@export var active: bool = false
@export var speed: float = 50
@export var vida_max: int = 100
@export var vida: int
var player
@onready var detectar_player: Area2D = $detectar_player
@onready var daño_player: Area2D = $daño_player
@onready var vida_progres: TextureProgressBar = $vida
@export var daño:int
@onready var animation_tree: AnimationTree = $AnimationTree
var atack: bool = false
var puede_atack: bool = true
@onready var timer: Timer = $Timer
var _capa_original: int
var _mascara_original: int

func _ready() -> void:
	_capa_original = collision_layer
	_mascara_original = collision_mask
	vida = vida_max
	vida_progres.value = vida
	_animacion_correr()

func _physics_process(_delta: float) -> void:
	if active :
		if player == null:
			player = get_tree().get_first_node_in_group("player")
		if player:
			var direction = (player.global_position - global_position).normalized()
			velocity = direction * speed
			if atack and puede_atack:
				velocity = direction * 75

		move_and_slide()

## Saca al enemigo del pool en pos con todo su estado restablecido.
func activar(pos: Vector2):
	global_position = pos
	vida = vida_max
	vida_progres.value = vida
	velocity = Vector2.ZERO
	atack = false
	puede_atack = true
	timer.stop()
	_animacion_correr()
	collision_layer = _capa_original
	collision_mask = _mascara_original
	detectar_player.set_deferred("monitoring", true)
	daño_player.set_deferred("monitoring", true)
	process_mode = Node.PROCESS_MODE_INHERIT
	visible = true
	active = true

func recibir_daño(cant: int):
	if not active:
		return
	vida -= cant
	vida_progres.value = vida
	if vida <= 0:
		morir()

## Muere en combate: suelta un punto y vuelve al pool.
func morir():
	if not active:
		return
	var punto = GamePool.get_puntos()
	if punto:
		punto.activar(global_position)
	desactivar()

## Vuelve al pool sin soltar nada: invisible, sin colisión y sin procesar.
func desactivar():
	visible = false
	active = false
	atack = false
	velocity = Vector2.ZERO
	timer.stop()
	collision_layer = 0
	collision_mask = 0
	detectar_player.set_deferred("monitoring", false)
	daño_player.set_deferred("monitoring", false)
	set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)

func reiniciar():
	desactivar()

func _animacion_correr():
	animation_tree.set("parameters/conditions/is_atack", false)
	animation_tree.set("parameters/conditions/is_run", true)

func cooldown_atack():
	puede_atack = false
	atack = false
	_animacion_correr()
	timer.start()

func _on_timer_timeout() -> void:
	puede_atack = true

func _on_area_2d_2_body_entered(body):
	if active and atack and body.is_in_group("player"):
		body.resta_vida_player(daño)
func _on_detectar_player_body_entered(body):
	if active and puede_atack:
		if body.is_in_group("player"):
			animation_tree.set("parameters/conditions/is_atack", true)
			animation_tree.set("parameters/conditions/is_run", false)
			atack = true
