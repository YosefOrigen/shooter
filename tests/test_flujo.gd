extends SceneTree
## Pruebas del flujo de partida sin interfaz.
## Uso: godot --headless --fixed-fps 60 -s res://tests/test_flujo.gd
## Imprime OK/FALLO por comprobación y termina con código 1 si algo falla.

var fallos := 0

func _initialize():
	call_deferred("_ejecutar")

func comprobar(cond: bool, texto: String):
	if cond:
		print("OK    ", texto)
	else:
		fallos += 1
		print("FALLO ", texto)

func esperar(frames: int):
	for i in frames:
		await process_frame

func cargar_nivel():
	change_scene_to_file("res://scene/nivel/nivel_1.tscn")
	await esperar(5)
	return current_scene

func _ejecutar():
	var gp = root.get_node("GamePool")
	var nivel = await cargar_nivel()
	var p = nivel.get_node("player")
	var conf = nivel.get_node("configuracion_nivel")
	nivel.get_node("Spawn").process_mode = Node.PROCESS_MODE_DISABLED

	# --- Daño, escudo y derrota ---
	p.resta_vida_player(10)
	comprobar(p.vida_player == 90 and p.label_vida.text == "90" and p.vida_bar.value == 90, "un golpe de 10 deja 90 y el HUD lo muestra")
	p.mejorar_escudo(25)
	comprobar(p.escudo == 25 and p.escudo_bar.visible, "la mejora de escudo llena la barra azul")
	p.resta_vida_player(30)
	comprobar(p.escudo == 0 and p.vida_player == 85, "el escudo absorbe el daño antes que la vida")

	# --- Botiquín ---
	var b = gp.get_vida()
	b.activar(p.global_position)
	await esperar(5)
	comprobar(p.vida_player == 100 and not b.active and not b.visible, "el botiquín cura hasta el máximo y se consume")

	# --- Muerte de enemigo ---
	var e = gp.get_enemy()
	e.activar(p.global_position + Vector2(300, 0))
	await esperar(2)
	e.recibir_daño(100)
	await esperar(2)
	comprobar(not e.visible and not e.active and e.collision_layer == 0 and e.process_mode == Node.PROCESS_MODE_DISABLED, "el enemigo muerto deja de colisionar y procesar")
	var soltados = gp.pool_puntos.filter(func(x): return x.active and not x.suelto).size()
	comprobar(soltados == 1, "el enemigo suelta un punto al morir")

	# --- Veneno sin farmeo ---
	var v = p.get_node("veneno")
	v.activar_veneno()
	var e2 = gp.get_enemy()
	e2.activar(p.global_position + Vector2(10, 0))
	e2.speed = 0
	await esperar(5)
	for i in 6:
		v._on_habilidad_cooldown_timeout()
	var puntos_antes = gp.pool_puntos.filter(func(x): return x.active).size()
	for i in 6:
		v._on_habilidad_cooldown_timeout()
	var puntos_despues = gp.pool_puntos.filter(func(x): return x.active).size()
	comprobar(not e2.active and puntos_antes == puntos_despues, "un enemigo muerto en el veneno no sigue soltando puntos")
	e2.speed = 50
	v.desactivar_veneno()

	# --- Selección de mejoras ---
	var solo_validas := true
	for i in 30:
		gp.puntos_value = 100
		gp.generar_habilidad_aleatoria()
		for c in nivel.get_node("CanvasLayer/Control/Container_habilidad").get_children():
			if c.visible and not (c.name in ["habilidad_1", "habilidad_2", "habilidad_5"]):
				solo_validas = false
		gp.desactivar_habilidad()
	comprobar(solo_validas, "solo se ofrecen mejoras con acción conectada")
	gp.generar_habilidad_aleatoria()
	comprobar(paused, "elegir mejora pausa el juego")
	nivel.get_node("CanvasLayer/Control/Container_habilidad/habilidad_2/fondo habilidad").pressed.emit()
	comprobar(not paused and p.speed == 95, "pulsar una mejora la aplica y reanuda")

	# --- Joysticks tras elegir una mejora ---
	var mj = p.get_node("CanvasLayer/move_joystick")
	var rj = p.get_node("CanvasLayer/rotation_joystick")
	for j in [mj, rj]:
		var toque = InputEventScreenTouch.new()
		toque.index = 0 if j == mj else 1
		toque.pressed = true
		toque.position = Vector2(60, 200)
		j._gui_input(toque)
	gp.puntos_value = 100
	gp.generar_habilidad_aleatoria()
	await esperar(2)
	# Con el juego en pausa se suelta el dedo: el joystick no recibe el evento.
	nivel.get_node("CanvasLayer/Control/Container_habilidad/habilidad_2/fondo habilidad").pressed.emit()
	await esperar(2)
	var libres = not mj.is_active() and not rj.is_active()
	var toque2 = InputEventScreenTouch.new()
	toque2.index = 2
	toque2.pressed = true
	toque2.position = Vector2(80, 150)
	mj._gui_input(toque2)
	var arrastre = InputEventScreenDrag.new()
	arrastre.index = 2
	arrastre.position = Vector2(130, 150)
	mj._gui_input(arrastre)
	comprobar(libres and mj.is_active() and mj.get_direction().x > 0.9, "los joysticks responden tras elegir una mejora")
	var soltar = InputEventScreenTouch.new()
	soltar.index = 2
	soltar.pressed = false
	mj._gui_input(soltar)

	# --- Pausa ---
	nivel.get_node("Spawn").process_mode = Node.PROCESS_MODE_INHERIT
	conf.activar_ventana_pause()
	var t0 = nivel.get_node("Spawn").tiempo_actual
	await esperar(30)
	comprobar(paused and nivel.get_node("Spawn").tiempo_actual == t0, "en pausa el reloj no avanza")
	conf.desactivar_ventana_pause()
	await esperar(30)
	comprobar(not paused and nivel.get_node("Spawn").tiempo_actual > t0, "al continuar el reloj sigue")

	# --- Derrota ---
	p.resta_vida_player(1000)
	comprobar(p.vida_player == 0 and conf.en_game_over and nivel.get_node("CanvasLayer/Control/game_over").visible, "daño en exceso deja 0 y abre game over")
	p.resta_vida_player(10)
	comprobar(p.vida_player == 0, "tras la derrota no se recibe más daño")
	conf.desactivar_ventana_pause()
	comprobar(paused, "no se puede reanudar desde game over")

	# --- Reintentar tres veces ---
	for intento in 3:
		nivel.get_node("CanvasLayer/Control/game_over/reintentar").pressed.emit()
		await esperar(5)
		nivel = current_scene
		p = nivel.get_node("player")
		var activos = gp.pool_enemy.filter(func(x): return x.active).size()
		comprobar(not paused and p.vida_player == 100 and p.speed == 80 and p.escudo_max == 0 and gp.puntos_value == 0 and activos <= 1, "reintento %d empieza limpio" % (intento + 1))
		await esperar(120)
		nivel.get_node("configuracion_nivel").activar_ventana_game_over()

	# --- Menú principal ---
	nivel.get_node("CanvasLayer/Control/game_over/menu_principal").pressed.emit()
	await esperar(5)
	comprobar(current_scene.name == "Menu" and not paused, "Menú principal vuelve al menú")
	comprobar(gp.pool_enemy.filter(func(x): return x.active).size() == 0, "al salir al menú no quedan enemigos activos")
	nivel = await cargar_nivel()
	await esperar(120)
	comprobar(nivel.get_node("Spawn").tiempo_actual > 1.5, "se puede volver a jugar desde el menú")

	print("RESULTADO: %d fallos" % fallos)
	quit(1 if fallos > 0 else 0)
