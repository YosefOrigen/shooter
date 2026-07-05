extends Node
class_name configuracion_habilidad
@onready var player: CharacterBody2D = $"../player"
@onready var veneno = $/root/nivel/player/veneno
@onready var habilidad_1: Control = $"../CanvasLayer/Control/Container_habilidad/habilidad_1"
@onready var habilidad_2: Control = $"../CanvasLayer/Control/Container_habilidad/habilidad_2"
@onready var habilidad_5: Control = $"../CanvasLayer/Control/Container_habilidad/habilidad_5"

var vida = 100

			## veneno ##
func _on_fondo_habilidad_pressed() -> void:
	GamePool.desactivar_habilidad()
	if veneno.visible == false:
		veneno.activar_veneno()
		print("sii")
	if veneno.visible == true:
		veneno.mejorar() 
		if veneno.scale >= Vector2(4,4):
			habilidad_1.queue_free()

			## speed ##
func _on_speed_pressed() -> void:
	GamePool.desactivar_habilidad()
	if player.speed >= 165:
		habilidad_2.queue_free()
	else:
		player.speed += 15
func _on_escudo_pressed() -> void:
	GamePool.desactivar_habilidad()
	if vida < 200:
		vida += 25
		player.label_vida.text = str(vida) 
		player.vida_player = vida
		player.vida_bar.value = player.vida_player
		player.escudo.value = player.vida_player
	else:
		habilidad_5.queue_free()
