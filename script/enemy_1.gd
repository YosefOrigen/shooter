extends CharacterBody2D
@export var active: bool = false
@export var speed: float = 50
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

func _ready() -> void:
	vida = 100
	animation_tree.set("parameters/conditions/is_atack", false)
	animation_tree.set("parameters/conditions/is_run", true)
	
func _process(_delta: float) -> void:
	vida_progres.value = vida
	if visible == true:
		process_mode = Node.PROCESS_MODE_INHERIT

		

func _physics_process(_delta: float) -> void:
	if active :
		if player == null:
			player = get_tree().get_first_node_in_group("player")
		if player:
			#if process_mode == Node.PROCESS_MODE_DISABLED:
			var direction = (player.global_position - global_position).normalized()
			velocity = direction * speed
			if atack and puede_atack:
				velocity = direction * 75
				
		move_and_slide()

func desactivar():
	var punto = GamePool.get_puntos()
	if punto:
		punto.global_position = global_position
		punto.visible = true
		punto.active = true
	visible = false
	active = false
	vida = 100
func cooldown_atack():
	puede_atack = false
	atack = false
	animation_tree.set("parameters/conditions/is_atack", false)
	animation_tree.set("parameters/conditions/is_run", true)
	timer.start()

func _on_timer_timeout() -> void:
	puede_atack = true

func _on_area_2d_2_body_entered(body):
	if atack and body.is_in_group("player"):
		body.resta_vida_player(daño)
func _on_detectar_player_body_entered(body):
	if puede_atack:
		if body.is_in_group("player"):
			animation_tree.set("parameters/conditions/is_atack", true)
			animation_tree.set("parameters/conditions/is_run", false)
			atack = true
