extends Node
class_name configuracion_nivel
@onready var player: CharacterBody2D = $"../player"

@onready var spawn: Node2D = $"../Spawn"
@onready var interfaz: CanvasLayer = $"../CanvasLayer"
@onready var menu_nivel: TextureRect = $"../CanvasLayer/Control/menu_nivel"
@onready var color_rect: ColorRect = $"../CanvasLayer/Control/ColorRect"
@onready var pause: Control = $"../CanvasLayer/Control/pause"
@onready var game_over: Control = $"../CanvasLayer/Control/game_over"
@onready var btn_pausa: TextureButton = $"../CanvasLayer/Control/btn_pausa"

var en_game_over: bool = false


func _ready() -> void:
	# La interfaz del nivel sigue funcionando con el juego en pausa.
	interfaz.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = false
	btn_pausa.visible = true

## Pausa todo el mundo de juego (jugador, enemigos, balas, timers y tweens)
## usando la pausa de Godot; solo la interfaz del nivel sigue activa.
func pause_ecenario():
	get_tree().paused = true
	btn_pausa.visible = false
func reanudar_ecenario():
	if en_game_over:
		return
	get_tree().paused = false
	btn_pausa.visible = true
func reiniciar_nivel():
	get_tree().paused = false
	GamePool.reiniciar_pool()
	get_tree().reload_current_scene()
func nenu_principal():
	get_tree().paused = false
	GamePool.reiniciar_pool()
	GamePool.process_mode = Node.PROCESS_MODE_DISABLED
	get_tree().change_scene_to_file("res://scene/menu.tscn")

func activar_ventana_pause():
	if en_game_over:
		return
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
	if en_game_over:
		return
	en_game_over = true
	btn_pausa.visible = false
	pause.visible = false
	menu_nivel.visible = true
	color_rect.visible = true
	game_over.visible = true
	pause_ecenario()
