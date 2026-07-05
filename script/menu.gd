extends CanvasLayer

@export var nivel: Array  # Aquí guardas los nodos de tus niveles
var select: int = 0
@onready var _nivel: Control = $nivel

func _ready():
	# Al iniciar, solo mostramos el primer nivel
	for i in nivel.size():
		get_node(nivel[i]).visible = i == select

func _on_play_pressed() -> void:
	if _nivel.visible == false:
		_nivel.visible = true

func _on_atras_pressed() -> void:
	if _nivel.visible == true:
		_nivel.visible = false
		
# Botón para ir al nivel anterior
func _on_iq_pressed() -> void:
	if select > 0:
		get_node(nivel[select]).visible = false        # Oculta el nivel actual
		select -= 1                           # Disminuye el índice
		get_node(nivel[select]).visible = true        # Muestra el nuevo nivel
# Botón para ir al siguiente nivel
func _on_dr_pressed() -> void:
	if select < nivel.size() - 1:
		get_node(nivel[select]).visible = false        # Oculta el nivel actual
		select += 1                           # Aumenta el índice
		get_node(nivel[select]).visible = true 

func _on_nivel_1_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/nivel/nivel_1.tscn")
