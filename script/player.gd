extends CharacterBody2D

var vida_player: int = 100
@export var speed: float = 80   # Velocidad de movimiento
@onready var sprite_player: Sprite2D = $Sprite2D
@onready var vida_bar: TextureProgressBar = $CanvasLayer/perfil/vida
@onready var escudo: TextureProgressBar = $CanvasLayer/perfil/escudo
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var label_vida: Label = $CanvasLayer/perfil/Label

@onready var guns: Sprite2D = $guns
@onready var bullet_position: Marker2D = $guns/bullet_position
@onready var cooldown_disparo: Timer = $cooldown_disparo
var puede_disparar: bool = true

@onready var move_joystick: Control = $CanvasLayer/move_joystick
@onready var rotation_joystick: Control = $CanvasLayer/rotation_joystick
var input_vector = Vector2.ZERO

@onready var _configuracion_nivel: configuracion_nivel = $"../configuracion_nivel"



func _ready() -> void:
	vida_bar.value = vida_player
	escudo.value = vida_player

func _process(_delta):
	joystick_conf()
	animacion()

func _physics_process(_delta: float) -> void:
	
	# Reiniciar input_vector cada frame
	input_vector = Vector2.ZERO
	
	# Combinar con joystick de movimiento
	if move_joystick.is_active():
		var dir = move_joystick.get_direction()
		input_vector += dir
	else:
		# Asegurarse de que input_vector sea cero cuando no hay joystick
		input_vector = Vector2.ZERO
	
	# Normalizar para que la diagonal no sea más rápida
	input_vector = input_vector.normalized()
	velocity = input_vector * speed
	
	move_and_slide()

# confiiguracion del joystick
func joystick_conf():
		# Verificar que los joysticks existan
	if rotation_joystick == null or move_joystick == null:
		return
	# Si el joystick de movimiento NO está activo, asegurar dirección cero
	if not move_joystick.is_active():
		input_vector = Vector2.ZERO
	# Si el joystick de rotación está activo → usarlo
	if rotation_joystick.is_active():
		var rotation_angle = rotation_joystick.get_rotation_angle()
		var rotation_vector = rotation_joystick.get_rotation_vector()
		guns.rotation = rotation_angle
		# Disparar automáticamente con el joystick
		if rotation_vector.length() > 0.3 and puede_disparar:  # Umbral ajustado
			puede_disparar = false
			cooldown_disparo.start()
			var shoot_dir = Vector2.RIGHT.rotated(guns.rotation)
			disparar(shoot_dir)
		
		# Determinar flip basado en la dirección
		if cos(rotation_angle) > 0:
			guns.flip_h = false
			sprite_player.flip_h = false
		else:
			guns.flip_v = true
			sprite_player.flip_h = true

# disparar bala
func disparar(dir):
	var bullet = GamePool.get_bullet()
	if bullet:
		bullet.global_position = bullet_position.global_position
		bullet.rotation = dir.angle()
		bullet.velocity = dir * bullet.speed
		bullet.visible = true
		bullet.set("active", true)
		bullet.timer.start()
func _on_cooldown_disparo_timeout() -> void:
	puede_disparar = true

###### funcion para llamar de cualquier objeto que haga daño ######
func resta_vida_player(daño:int):
	label_vida.text = str(vida_player) 
	vida_bar.value = vida_player
	escudo.value = vida_player
	vida_player -= daño
	if vida_player < -1:
		_configuracion_nivel.activar_ventana_game_over()

func sumar_vida_player(cant):
	vida_player += cant
func animacion():
	animation_tree.set("parameters/conditions/is_run", velocity != Vector2(0,0))
	animation_tree.set("parameters/conditions/is_idle", velocity == Vector2(0,0))


func _on_cooldown_habilidad_timeout() -> void:
	pass # Replace with function body.
