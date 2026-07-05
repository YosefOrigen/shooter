extends Node2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var veneno_cooldown: Timer = $"../veneno_cooldown"

var enemy_dentro: Array = []

func _ready() -> void:
	scale = Vector2(1.0 , 1.0)

func activar_veneno():
	visible = true
	process_mode = Node.PROCESS_MODE_INHERIT
	animation_player.play("veneno")
func desactivar_veneno():
	visible = false
	process_mode = Node.PROCESS_MODE_DISABLED
	animation_player.stop()
func mejorar():
		
	scale += Vector2(0.5 , 0.5)
	
	
	
####         ###     habilidad veneno      ###       ###
# si enemigo entra en el veneno
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy_1"):
		if not enemy_dentro.has(body):
			enemy_dentro.append(body)
		if not veneno_cooldown.is_stopped():
			return
		veneno_cooldown.start()
# si el enemigo sale del veneno
func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.is_in_group("enemy_1"):
		enemy_dentro.erase(body)
		if enemy_dentro.is_empty():
			veneno_cooldown.stop() 
#veneno daño
func _on_habilidad_cooldown_timeout() -> void:
	for enemy in enemy_dentro:
		if enemy: # por si ya fue eliminado
			enemy.vida -= 30
		if enemy.vida <= 0:
			enemy.desactivar()
####         ###     habilidad veneno      ###       ###
