extends Area2D
var active: bool = false
var punto_position
var offset: Vector2 = Vector2(0,-50)
@onready var timer: Timer = $Timer


func _ready() -> void:
	monitoring = false
	monitorable = false
	
func _process(_delta: float) -> void:
	if active:
		monitoring = true
		monitorable = true
		
func desactivar():
	self.call_deferred("set", "monitoring", false)
	self.call_deferred("set", "monitorable", false)
	visible = false
	active = false

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var habilidad = get_node("/root/nivel")
		var node_punto = get_node("/root/nivel/player/CanvasLayer/perfil/puntos2")
		var barra_punto = get_node("/root/nivel/player/CanvasLayer/perfil/puntos")
		var viewport = get_viewport()
		GamePool.puntos_value += 20
		barra_punto.value = GamePool.puntos_value
		punto_position = viewport.get_canvas_transform().affine_inverse() * node_punto.global_position + offset
		var tween = create_tween()
		tween.tween_property(self, "global_position", punto_position, 0.4).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.tween_callback(desactivar)
		
		if GamePool.puntos_value >= 100:
			if habilidad != null:
				GamePool.generar_habilidad_aleatoria()
