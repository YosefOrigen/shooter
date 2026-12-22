## Prueba de joysticks con eventos de entrada reales (ratón o toques).
## Necesita ventana (no funciona con --headless). Modos: mouse, touch, hold, swap, real.
## Uso: godot -s res://tests/test_joysticks.gd -- real
extends SceneTree
var nivel; var p; var gp
func _initialize():
	call_deferred("run")
func w(n):
	for i in n: await process_frame
func mouse(pos, pressed):
	var e = InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = pressed; e.position = pos; e.global_position = pos
	if pressed: e.button_mask = MOUSE_BUTTON_MASK_LEFT
	Input.parse_input_event(e)
func mmove(pos):
	var e = InputEventMouseMotion.new(); e.position = pos; e.global_position = pos; e.button_mask = MOUSE_BUTTON_MASK_LEFT; e.relative = Vector2(5,0)
	Input.parse_input_event(e)
func touch(i, pos, pressed):
	var e = InputEventScreenTouch.new(); e.index = i; e.pressed = pressed; e.position = pos
	Input.parse_input_event(e)
func drag(i, pos):
	var e = InputEventScreenDrag.new(); e.index = i; e.position = pos; e.relative = Vector2(5,0)
	Input.parse_input_event(e)
func card_center():
	for c in nivel.get_node("CanvasLayer/Control/Container_habilidad").get_children():
		if c.visible:
			var b = c.get_node("fondo habilidad"); return b.get_global_rect().get_center()
func run():
	gp = root.get_node("GamePool")
	change_scene_to_file("res://scene/nivel/nivel_1.tscn"); await w(5)
	nivel = current_scene; p = nivel.get_node("player"); nivel.get_node("Spawn").process_mode = Node.PROCESS_MODE_DISABLED
	var mj = p.get_node("CanvasLayer/move_joystick")
	var modo = OS.get_cmdline_user_args()[0]
	if modo == "mouse":
		mouse(Vector2(100,250), true); await w(2); mmove(Vector2(140,250)); await w(2)
		print("J antes: activo=", mj.is_active(), " dir=", mj.get_direction())
		gp.puntos_value = 100; gp.generar_habilidad_aleatoria(); await w(3)
		mouse(Vector2(140,250), false); await w(2)
		var c = card_center(); mouse(c, true); await w(2); mouse(c, false); await w(3)
		print("J paused=", paused)
		mouse(Vector2(100,250), true); await w(2); mmove(Vector2(150,250)); await w(2)
		print("J despues: activo=", mj.is_active(), " dir=", mj.get_direction(), " vel=", p.velocity)
	elif modo == "real":
		mouse(Vector2(100,250), true); await w(2); mmove(Vector2(140,250)); await w(2)
		gp.puntos_value = 80
		var pt = gp.get_puntos(); pt.activar(p.global_position + Vector2(30,0))
		await w(40)
		print("J tras recoger: paused=", paused, " activo=", mj.is_active(), " vis=", mj.get_node("base").visible)
		mmove(Vector2(150,250)); await w(2)
		mouse(Vector2(150,250), false); await w(2)
		var c = card_center(); print("J card=", c)
		mouse(c, true); await w(2); mouse(c, false); await w(5)
		await w(3); print("J tras elegir: paused=", paused, " activo=", mj.is_active(), " vel=", p.velocity, " base_visible=", mj.get_node("base").visible)
		mouse(Vector2(100,250), true); await w(2); mmove(Vector2(150,250)); await w(2); mmove(Vector2(160,250)); await w(2)
		print("J despues: activo=", mj.is_active(), " dir=", mj.get_direction(), " vel=", p.velocity, " pos=", p.global_position)
		mouse(Vector2(160,250), false); await w(2)
	elif modo == "swap":
		touch(0, Vector2(100,250), true); touch(1, Vector2(500,250), true); await w(2); drag(0, Vector2(140,250)); await w(2)
		gp.puntos_value = 100; gp.generar_habilidad_aleatoria(); await w(3)
		touch(0, Vector2(140,250), false); touch(1, Vector2(500,250), false); await w(2)
		var c = card_center(); touch(0, c, true); await w(2); touch(0, c, false); await w(3)
		touch(0, Vector2(500,250), true); await w(2); touch(1, Vector2(100,250), true); await w(2); drag(1, Vector2(150,250)); await w(2)
		print("J swap: activo=", mj.is_active(), " vel=", p.velocity)
	elif modo == "hold":
		touch(0, Vector2(100,250), true); await w(2); drag(0, Vector2(140,250)); await w(2)
		gp.puntos_value = 100; gp.generar_habilidad_aleatoria(); await w(3)
		var c = card_center(); touch(1, c, true); await w(2); touch(1, c, false); await w(3)
		print("J paused=", paused)
		drag(0, Vector2(150,250)); await w(2); drag(0, Vector2(160,250)); await w(2)
		print("J sin soltar: activo=", mj.is_active(), " dir=", mj.get_direction(), " vel=", p.velocity)
		touch(0, Vector2(160,250), false); await w(2)
		touch(0, Vector2(100,250), true); await w(2); drag(0, Vector2(150,250)); await w(2)
		print("J retocar: activo=", mj.is_active(), " vel=", p.velocity)
	else:
		touch(0, Vector2(100,250), true); touch(1, Vector2(500,250), true); await w(2); drag(0, Vector2(140,250)); await w(2)
		print("J antes: activo=", mj.is_active(), " dir=", mj.get_direction())
		gp.puntos_value = 100; gp.generar_habilidad_aleatoria(); await w(3)
		touch(0, Vector2(140,250), false); touch(1, Vector2(500,250), false); await w(2)
		var c = card_center(); touch(0, c, true); await w(2); touch(0, c, false); await w(3)
		print("J paused=", paused)
		touch(0, Vector2(100,250), true); await w(2); drag(0, Vector2(150,250)); await w(2)
		print("J despues: activo=", mj.is_active(), " dir=", mj.get_direction(), " vel=", p.velocity)
	quit()
