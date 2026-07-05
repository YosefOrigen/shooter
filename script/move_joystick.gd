extends Control

@onready var base = $base
@onready var stick = $stick

var radius := 50.0
var dragging := false
var direction := Vector2.ZERO
var touch_position := Vector2.ZERO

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
			# Verificar que el toque está dentro del área del control
			if not is_point_in_control_area(event.position):
				return
				
			# Guardar posición global del toque
			touch_position = event.position
			# Posicionar base y stick en coordenadas globales
			base.global_position = touch_position - base.size / 2
			stick.global_position = touch_position - stick.size / 2
			base.visible = true
			stick.visible = true
			dragging = true
		elif not event.pressed and dragging:
			_reset_joystick()

	elif event is InputEventScreenDrag and dragging:
		# Calcular offset desde la posición inicial del toque
		var offset = event.position - touch_position
		
		# Limitar el movimiento del stick al radio máximo
		if offset.length() > radius:
			offset = offset.normalized() * radius
		
		# Posicionar el stick relativo a la posición inicial
		stick.global_position = touch_position + offset - stick.size / 2
		direction = offset / radius

func _reset_joystick():
	base.visible = false
	stick.visible = false
	dragging = false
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
