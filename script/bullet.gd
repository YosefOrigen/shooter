extends CharacterBody2D

var active: bool = false
var speed = 300
@export var lifetime: float = 3.0
@onready var timer: Timer = $Timer
@onready var area_2d: Area2D = $Area2D


func _ready() -> void:
	area_2d.monitoring = false


func _physics_process(_delta: float) -> void:
	if active:
		if area_2d.monitoring == false:
			area_2d.monitoring = true
		move_and_slide()

func desactivate():
	area_2d.call_deferred("set", "monitoring", false)
	visible = false
	active = false
	
	
func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	desactivate()
	
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy_1"):
		body.vida -= 30
		desactivate()
		if body.vida <= 0:
			body.desactivar()
	
func _on_timer_timeout() -> void:
	desactivate()
