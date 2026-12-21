extends Area2D
var active: bool = false
## true si apareció suelto por el mapa (no lo soltó un enemigo).
var suelto: bool = false
@export var valor: int = 20
var punto_position
var offset: Vector2 = Vector2(0,-50)
var tween: Tween
@onready var timer: Timer = $Timer


func _ready() -> void:
	monitoring = false
	monitorable = false

## Saca el punto del pool en pos.
func activar(pos: Vector2, es_suelto: bool = false):
	if tween:
		tween.kill()
	global_position = pos
	suelto = es_suelto
	visible = true
	active = true
	set_deferred("monitoring", true)

func desactivar():
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	visible = false
	active = false
	suelto = false

func reiniciar():
	if tween:
		tween.kill()
	timer.stop()
	desactivar()

func _on_body_entered(body: Node2D) -> void:
	if not active or not body.is_in_group("player"):
		return
	# Se marca como recogido al instante para no contarlo dos veces.
	active = false
	set_deferred("monitoring", false)
	var node_punto = body.get_node("CanvasLayer/perfil/puntos2")
	var barra_punto = body.get_node("CanvasLayer/perfil/puntos")
	GamePool.puntos_value += valor
	barra_punto.value = GamePool.puntos_value
	punto_position = get_viewport().get_canvas_transform().affine_inverse() * node_punto.global_position + offset
	tween = create_tween()
	tween.tween_property(self, "global_position", punto_position, 0.4).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_callback(desactivar)

	if GamePool.puntos_value >= 100:
		GamePool.generar_habilidad_aleatoria()
