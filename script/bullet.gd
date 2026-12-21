extends CharacterBody2D

var active: bool = false
var speed = 300
@export var daño: int = 30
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

## Saca la bala del pool y la dispara desde pos en la dirección dir.
func activar(pos: Vector2, dir: Vector2):
	global_position = pos
	rotation = dir.angle()
	velocity = dir * speed
	visible = true
	active = true
	timer.start()

func desactivate():
	area_2d.call_deferred("set", "monitoring", false)
	visible = false
	active = false
	velocity = Vector2.ZERO
	timer.stop()

## Devuelve la bala al pool en estado limpio.
func reiniciar():
	desactivate()

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	desactivate()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if not active:
		return
	if body.is_in_group("enemy_1") and body.active:
		desactivate()
		body.recibir_daño(daño)

func _on_timer_timeout() -> void:
	desactivate()
