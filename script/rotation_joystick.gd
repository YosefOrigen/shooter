extends Control

@onready var base = $base
@onready var stick = $stick

var radius := 50.0
var dragging := false
var rotation_vector := Vector2.ZERO
var touch_position := Vector2.ZERO
## Dedo que controla este joystick (-1 = ninguno). Evita que un segundo
## dedo sobre la misma zona le robe el control al primero.
var touch_index := -1

func _ready():
	if base == null:
		push_error("Base node not found!")
	if stick == null:
		push_error("Stick node not found!")
	
	base.visible = false
	stick.visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	

func _gui_input(event):
	if event is InputEventScreenTouch:
		if event.pressed and not dragging:
			_empezar(event.index, event.position)
		elif not event.pressed and dragging and event.index == touch_index:
			_reset_joystick()
			
	elif event is InputEventScreenDrag and not dragging:
		# Un dedo que siguió apoyado durante la pausa: se retoma desde aquí.
		_empezar(event.index, event.position)
	elif event is InputEventScreenDrag and dragging and event.index == touch_index:
		var offset = event.position - touch_position
		
		if offset.length() > radius:
			offset = offset.normalized() * radius
		
		stick.position = touch_position + offset - stick.size / 2
		rotation_vector = offset / radius

## Empieza a seguir el dedo index desde pos (coordenadas locales de este Control).
func _empezar(index: int, pos: Vector2):
	touch_index = index
	touch_position = pos
	base.position = touch_position - base.size / 2
	stick.position = touch_position - stick.size / 2
	base.visible = true
	stick.visible = true
	dragging = true

## Al pausar (p. ej. al elegir una mejora) este Control deja de recibir
## eventos y se pierde el soltar del dedo; por eso se reinicia al pausar
## y al reanudar, para no quedar bloqueado con un toque antiguo.
func _notification(what):
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_UNPAUSED:
		_reset_joystick()

func _reset_joystick():
	base.visible = false
	stick.visible = false
	dragging = false
	touch_index = -1
	rotation_vector = Vector2.ZERO
	touch_position = Vector2.ZERO

func get_rotation_vector() -> Vector2:
	return rotation_vector

func is_active() -> bool:
	return dragging

func get_rotation_angle() -> float:
	return rotation_vector.angle()
