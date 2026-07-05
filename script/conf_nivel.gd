extends Node
class_name configuracion_nivel
@onready var player: CharacterBody2D = $"../player"

@onready var spawn: Node2D = $"../Spawn"
@onready var menu_nivel: TextureRect = $"../CanvasLayer/Control/menu_nivel"
@onready var color_rect: ColorRect = $"../CanvasLayer/Control/ColorRect"
@onready var pause: Control = $"../CanvasLayer/Control/pause"
@onready var game_over: Control = $"../CanvasLayer/Control/game_over"
@onready var btn_pausa: TextureButton = $"../CanvasLayer/Control/btn_pausa"


func _ready() -> void:
	btn_pausa.visible = true

func pause_ecenario():
	GamePool.call_deferred("set", "process_mode", Node.PROCESS_MODE_DISABLED)
	player.process_mode = Node.PROCESS_MODE_DISABLED
	spawn.process_mode = Node.PROCESS_MODE_DISABLED
	btn_pausa.visible = false
func reanudar_ecenario():
	GamePool.call_deferred("set", "process_mode", Node.PROCESS_MODE_INHERIT)
	player.process_mode = Node.PROCESS_MODE_INHERIT
	spawn.process_mode = Node.PROCESS_MODE_INHERIT
	btn_pausa.visible = true
func reiniciar_nivel():
	get_tree().reload_current_scene()
	reanudar_ecenario()
	GamePool.reiniciar_pool()
func nenu_principal():
	get_tree().change_scene_to_file("res://scene/menu.tscn")
	GamePool.reiniciar_pool()

func activar_ventana_pause():
	menu_nivel.visible = true
	color_rect.visible = true
	pause.visible = true
	pause_ecenario()
func desactivar_ventana_pause():
	menu_nivel.visible = false
	color_rect.visible = false
	pause.visible = false
	reanudar_ecenario()
	
func activar_ventana_game_over():
	btn_pausa.visible = false
	menu_nivel.visible = true
	color_rect.visible = true
	game_over.visible = true
	pause_ecenario()
	
