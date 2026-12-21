extends Node2D
## player ##
@onready var bar_cooldown: TextureProgressBar = $player/TextureProgressBar
@onready var veneno = $player/veneno
@onready var _configuracion_nivel: configuracion_nivel = $configuracion_nivel

## ventana habilidad ##
@onready var container_habilidad = $CanvasLayer/Control/Container_habilidad
@onready var cooldown_habilidad: Timer = $cooldown_habilidad

var active_habilidad



func _ready() -> void:
	GamePool.process_mode = Node.PROCESS_MODE_INHERIT
	veneno.desactivar_veneno()

func _process(_delta: float) -> void:
	
	## cooldown para los habilidades y sus ataques ##
	if active_habilidad:
		if cooldown_habilidad.is_stopped():
			cooldown_habilidad.start()
		bar_cooldown.value = cooldown_habilidad.time_left * 100

func _on_pause_2_pressed() -> void:
	_configuracion_nivel.activar_ventana_pause()
func _on_atras_pressed() -> void:
	_configuracion_nivel.desactivar_ventana_pause()

## Botones de la pantalla de game over
func _on_reintentar_pressed() -> void:
	_configuracion_nivel.reiniciar_nivel()
func _on_menu_principal_pressed() -> void:
	_configuracion_nivel.nenu_principal()
	


func _on_1_pressed() -> void:
	pass
func _on_2_pressed() -> void:
	pass # Replace with function body.
func _on_3_pressed() -> void:
	pass # Replace with function body.


func reiniciar_habilidades():
	#habilidad.visible = false
	GamePool.puntos_value = 0
