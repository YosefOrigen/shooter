extends Area2D
## Botiquín: cura al jugador y vuelve al pool al recogerlo.

@export var curacion: int = 50
var active: bool = false


func _ready() -> void:
	monitoring = false

## Saca el botiquín del pool en pos.
func activar(pos: Vector2):
	global_position = pos
	visible = true
	active = true
	set_deferred("monitoring", true)

func desactivar():
	visible = false
	active = false
	set_deferred("monitoring", false)

func reiniciar():
	desactivar()

func _on_body_entered(body: Node2D) -> void:
	if active and body.is_in_group("player"):
		body.sumar_vida_player(curacion)
		desactivar()
