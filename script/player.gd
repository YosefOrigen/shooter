extends CharacterBody2D

@export var vida_max: int = 100
var vida_player: int = 100
## Escudo: barra azul separada que absorbe el daño antes que la vida.
## Empieza vacía; la mejora Escudo la amplía y la rellena.
@export var escudo_max_limite: int = 100
var escudo_max: int = 0
var escudo: int = 0
var muerto: bool = false

@export var speed: float = 80   # Velocidad de movimiento
@onready var sprite_player: Sprite2D = $Sprite2D
@onready var vida_bar: TextureProgressBar = $CanvasLayer/perfil/vida
@onready var escudo_bar: TextureProgressBar = $CanvasLayer/perfil/escudo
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
	vida_player = vida_max
	actualizar_hud()

func _process(_delta):
	joystick_conf()
	animacion()

func _physics_process(_delta: float) -> void:
	input_vector = Vector2.ZERO
	if move_joystick.is_active():
		input_vector = move_joystick.get_direction()
	# Normalizar para que la diagonal no sea más rápida
	input_vector = input_vector.normalized()
	velocity = input_vector * speed
	move_and_slide()

# confiiguracion del joystick
func joystick_conf():
	if rotation_joystick == null or move_joystick == null:
		return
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
			guns.flip_v = false
			sprite_player.flip_h = false
		else:
			guns.flip_v = true
			sprite_player.flip_h = true

# disparar bala
func disparar(dir):
	var bullet = GamePool.get_bullet()
	if bullet:
		bullet.activar(bullet_position.global_position, dir)

func _on_cooldown_disparo_timeout() -> void:
	puede_disparar = true

###### funcion para llamar de cualquier objeto que haga daño ######
## Único punto de entrada del daño: primero el escudo, luego la vida.
func resta_vida_player(daño: int):
	if muerto or daño <= 0:
		return
	var absorbido = min(escudo, daño)
	escudo -= absorbido
	vida_player = clamp(vida_player - (daño - absorbido), 0, vida_max)
	actualizar_hud()
	if vida_player <= 0:
		muerto = true
		_configuracion_nivel.activar_ventana_game_over()

func sumar_vida_player(cant: int):
	if muerto:
		return
	vida_player = clamp(vida_player + cant, 0, vida_max)
	actualizar_hud()

## Mejora de escudo: amplía la barra azul y la rellena.
func mejorar_escudo(cant: int):
	escudo_max = min(escudo_max + cant, escudo_max_limite)
	escudo = escudo_max
	actualizar_hud()

func escudo_al_maximo() -> bool:
	return escudo_max >= escudo_max_limite

func actualizar_hud():
	label_vida.text = str(vida_player)
	vida_bar.max_value = vida_max
	vida_bar.value = vida_player
	escudo_bar.visible = escudo_max > 0
	escudo_bar.max_value = max(escudo_max, 1)
	escudo_bar.value = escudo

func animacion():
	animation_tree.set("parameters/conditions/is_run", velocity != Vector2(0,0))
	animation_tree.set("parameters/conditions/is_idle", velocity == Vector2(0,0))


func _on_cooldown_habilidad_timeout() -> void:
	pass # Replace with function body.
