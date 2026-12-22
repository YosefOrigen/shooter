extends Control

@onready var base = $base
@onready var stick = $stick

var radius := 50.0
var dragging := false
var direction := Vector2.ZERO
var touch_position := Vector2.ZERO
## Dedo que controla este joystick (-1 = ninguno). Evita que un segundo
## dedo sobre la misma zona le robe el control al primero.
var touch_index := -1

func _ready():
	# Verificar que los nodos existen
	if base == null:
		push_error("Base node not found! Check if node exists and name is 'base'")
	if stick == null:
		push_error("Stick node not found! Check if node exists and name is 'stick'")
	
	base.visible = false
	stick.visible = false
	# Configurar para capturar eventos de entrada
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
		# Calcular offset desde la posición inicial del toque
		var offset = event.position - touch_position
		
		# Limitar el movimiento del stick al radio máximo
		if offset.length() > radius:
			offset = offset.normalized() * radius
		
		# Posicionar el stick relativo a la posición inicial
		stick.position = touch_position + offset - stick.size / 2
		direction = offset / radius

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
	direction = Vector2.ZERO
	touch_position = Vector2.ZERO

# Función para verificar si un punto está dentro del área del Control
func is_point_in_control_area(point: Vector2) -> bool:
	var global_rect = get_global_rect()
	return global_rect.has_point(point)

func get_direction() -> Vector2:
	return direction

func is_active() -> bool:
	return dragging
