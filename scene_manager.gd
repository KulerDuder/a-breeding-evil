extends Node3D

var escena_actual: Node3D
var nombre_escena_actual: String = ""
var en_transicion: bool = false

var fade_rect: ColorRect
var player_body: CharacterBody3D

func _ready() -> void:
	_crear_overlay_transicion()
	call_deferred("_iniciar_primera_escena")

func _crear_overlay_transicion() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 100
	add_child(canvas)

	fade_rect = ColorRect.new()
	fade_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(fade_rect)

func _iniciar_primera_escena() -> void:
	_buscar_player()
	cargar_escena("scene1", Vector3(0.0, 0.1, 1.4), 180.0)

func _buscar_player() -> void:
	var raiz := get_tree().current_scene
	if raiz:
		player_body = raiz.find_child("PlayerBody", true, false)

func _obtener_camara() -> Node:
	return get_tree().get_first_node_in_group("camara_juego")

func cambiar_escena(id_escena: String, pos_spawn: Vector3, rot_y_grados: float = 0.0) -> void:
	if en_transicion:
		return
	en_transicion = true

	var player_parent := player_body.get_parent() if player_body else null
	if player_parent and "bloqueado" in player_parent:
		player_parent.bloqueado = true

	var tween_out := create_tween()
	tween_out.tween_property(fade_rect, "color:a", 1.0, 0.35)
	await tween_out.finished

	cargar_escena(id_escena, pos_spawn, rot_y_grados)
	await get_tree().process_frame

	var tween_in := create_tween()
	tween_in.tween_property(fade_rect, "color:a", 0.0, 0.35)
	await tween_in.finished

	if player_parent and "bloqueado" in player_parent:
		player_parent.bloqueado = false

	en_transicion = false

func cargar_escena(id_escena: String, pos_spawn: Vector3, rot_y_grados: float) -> void:
	if escena_actual:
		escena_actual.queue_free()
		escena_actual = null

	nombre_escena_actual = id_escena
	escena_actual = Node3D.new()

	if not player_body:
		_buscar_player()

	if player_body:
		player_body.velocity = Vector3.ZERO
		player_body.global_position = pos_spawn
		player_body.rotation_degrees = Vector3(0.0, rot_y_grados, 0.0)

	var cam := _obtener_camara()

	if id_escena == "scene1":
		escena_actual.name = "Scene1"
		escena_actual.set_script(load("res://scene1.gd"))
		add_child(escena_actual)
		if cam and cam.has_method("configurar_fija"):
			cam.configurar_fija(Vector3(-4.8, 3.4, 11.4), Vector3(0.0, 1.4, 1.5), 50.0)

	elif id_escena == "scene2":
		escena_actual.name = "Scene2"
		escena_actual.set_script(load("res://scene2.gd"))
		add_child(escena_actual)
		if cam and cam.has_method("configurar_seguimiento_recto"):
			cam.configurar_seguimiento_recto(Vector3(0.0, 1.55, 3.4), 1.25, 54.0)

	elif id_escena == "scene3":
		escena_actual.name = "Scene3"
		escena_actual.set_script(load("res://scene3.gd"))
		add_child(escena_actual)
		if cam and cam.has_method("configurar_fija"):
			cam.configurar_fija(Vector3(-3.4, 2.7, 13.8), Vector3(2.2, 4.4, -18.0), 50.0)

	elif id_escena == "scene4":
		escena_actual.name = "Scene4"
		escena_actual.set_script(load("res://scene4.gd"))
		add_child(escena_actual)
		if cam and cam.has_method("configurar_fija"):
			cam.configurar_fija(Vector3(-5.2, 2.9, 6.8), Vector3(1.1, 1.3, -3.5), 50.0)

	elif id_escena == "scene5":
		escena_actual.name = "Scene5"
		escena_actual.set_script(load("res://scene5.gd"))
		add_child(escena_actual)
		if cam and cam.has_method("configurar_seguimiento_recto"):
			# Seguimiento recto por el pasillo de acero con vista hacia la sala lateral y la puerta final
			cam.configurar_seguimiento_recto(Vector3(0.25, 1.65, 3.3), 1.25, 55.0)

	elif id_escena == "scene6":
		escena_actual.name = "Scene6"
		if ResourceLoader.exists("res://scene6.gd"):
			escena_actual.set_script(load("res://scene6.gd"))
		add_child(escena_actual)
		if cam and cam.has_method("configurar_fija"):
			cam.configurar_fija(Vector3(-4.0, 3.0, 8.0), Vector3(0.0, 1.2, 0.0), 50.0)
