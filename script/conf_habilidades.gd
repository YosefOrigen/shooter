extends Node
class_name configuracion_habilidad
@onready var player: CharacterBody2D = $"../player"
@onready var veneno = $"../player/veneno"
@onready var habilidad_1: Control = $"../CanvasLayer/Control/Container_habilidad/habilidad_1"
@onready var habilidad_2: Control = $"../CanvasLayer/Control/Container_habilidad/habilidad_2"
@onready var habilidad_5: Control = $"../CanvasLayer/Control/Container_habilidad/habilidad_5"

@export var velocidad_max: float = 165
@export var velocidad_por_mejora: float = 15
@export var escudo_por_mejora: int = 25

			## veneno ##
func _on_fondo_habilidad_pressed() -> void:
	GamePool.desactivar_habilidad()
	if not veneno.visible:
		veneno.activar_veneno()
	else:
		veneno.mejorar()
	if veneno.scale.x >= 4:
		habilidad_1.queue_free()

			## speed ##
func _on_speed_pressed() -> void:
	GamePool.desactivar_habilidad()
	player.speed = min(player.speed + velocidad_por_mejora, velocidad_max)
	if player.speed >= velocidad_max:
		habilidad_2.queue_free()

			## escudo ##
func _on_escudo_pressed() -> void:
	GamePool.desactivar_habilidad()
	player.mejorar_escudo(escudo_por_mejora)
	if player.escudo_al_maximo():
		habilidad_5.queue_free()
