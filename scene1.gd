extends Node3D

var animal_pos: Vector3 = Vector3(1.85, 0.0, 7.4)
var lupa_pivote: Node3D
var player_node: Node3D
var player_body: Node3D

var lbl_prompt: Label
var panel_dialogo: PanelContainer
var lbl_dialogo: Label

var en_rango: bool = false
var investigando: bool = false
var cerrando_investigacion: bool = false
var saliendo_escena: bool = false
var tiempo_lupa: float = 0.0

func _ready() -> void:
	_construir_escenario()
	_construir_animal_muerto()
	_construir_ui_investigacion()

func _construir_escenario() -> void:
	var mat_cesped := _mat(Color(0.11, 0.16, 0.10))
	var mat_piedra := _mat(Color(0.28, 0.28, 0.30))
	var mat_pared_ext := _mat(Color(0.36, 0.33, 0.29))
	var mat_pared_int := _mat(Color(0.24, 0.20, 0.18))
	var mat_madera := _mat(Color(0.18, 0.11, 0.07))
	var mat_tejado := _mat(Color(0.14, 0.10, 0.11))
	var mat_ventana := _mat(Color(0.08, 0.12, 0.16), true)

	# Suelo general del jardín
	_crear_bloque_estatico(Vector3(20.0, 0.4, 24.0), Vector3(0.0, -0.2, 2.0), mat_cesped)

	# Camino de losas hasta la salida del jardín
	for i in range(7):
		var z_pos: float = 11.8 - i * 1.8
		_crear_bloque_estatico(Vector3(2.2, 0.06, 1.3), Vector3(0.0, 0.03, z_pos), mat_piedra)

	# Muros perimetrales (dejando abertura central de 3.2m en Z=12.0 para salir a Scene2)
	_crear_bloque_estatico(Vector3(8.4, 1.6, 0.5), Vector3(-5.8, 0.8, 12.0), mat_piedra)
	_crear_bloque_estatico(Vector3(8.4, 1.6, 0.5), Vector3(5.8, 0.8, 12.0), mat_piedra)
	# Pilares de la salida del jardín
	_crear_bloque_estatico(Vector3(0.7, 2.1, 0.7), Vector3(-1.6, 1.05, 12.0), mat_piedra)
	_crear_bloque_estatico(Vector3(0.7, 2.1, 0.7), Vector3(1.6, 1.05, 12.0), mat_piedra)

	_crear_bloque_estatico(Vector3(0.5, 1.6, 22.0), Vector3(-9.75, 0.8, 1.0), mat_piedra)
	_crear_bloque_estatico(Vector3(0.5, 1.6, 22.0), Vector3(9.75, 0.8, 1.0), mat_piedra)

	# Porche de la casa
	_crear_bloque_estatico(Vector3(7.0, 0.2, 2.4), Vector3(0.0, 0.1, -0.6), mat_madera)
	_crear_bloque_estatico(Vector3(0.25, 3.2, 0.25), Vector3(-3.2, 1.6, 0.4), mat_madera)
	_crear_bloque_estatico(Vector3(0.25, 3.2, 0.25), Vector3(3.2, 1.6, 0.4), mat_madera)
	var tejado_porche := _crear_bloque_estatico(Vector3(7.4, 0.25, 2.8), Vector3(0.0, 3.25, -0.5), mat_tejado)
	tejado_porche.rotation_degrees.x = 12.0

	# Estructura de la casa
	_crear_bloque_estatico(Vector3(11.0, 0.22, 8.0), Vector3(0.0, 0.11, -5.8), mat_madera)
	_crear_bloque_estatico(Vector3(4.7, 3.8, 0.4), Vector3(-3.15, 1.9, -1.8), mat_pared_ext)
	_crear_bloque_estatico(Vector3(4.7, 3.8, 0.4), Vector3(3.15, 1.9, -1.8), mat_pared_ext)
	_crear_bloque_estatico(Vector3(1.6, 1.2, 0.4), Vector3(0.0, 3.2, -1.8), mat_pared_ext)

	var puerta := _crear_bloque_estatico(Vector3(1.4, 2.55, 0.12), Vector3(-0.65, 1.35, -2.45), mat_madera)
	puerta.rotation_degrees.y = 75.0

	_crear_bloque_estatico(Vector3(0.4, 3.8, 8.0), Vector3(-5.3, 1.9, -5.8), mat_pared_int)
	_crear_bloque_estatico(Vector3(0.4, 3.8, 8.0), Vector3(5.3, 1.9, -5.8), mat_pared_int)
	_crear_bloque_estatico(Vector3(11.0, 3.8, 0.4), Vector3(0.0, 1.9, -9.6), mat_pared_int)

	_crear_bloque_estatico(Vector3(1.8, 1.4, 0.46), Vector3(-3.1, 1.9, -1.8), mat_ventana)
	_crear_bloque_estatico(Vector3(1.8, 1.4, 0.46), Vector3(3.1, 1.9, -1.8), mat_ventana)

	var techo_izq := _crear_bloque_estatico(Vector3(6.8, 0.35, 9.2), Vector3(-2.7, 4.7, -5.8), mat_tejado)
	techo_izq.rotation_degrees.z = 26.0
	var techo_der := _crear_bloque_estatico(Vector3(6.8, 0.35, 9.2), Vector3(2.7, 4.7, -5.8), mat_tejado)
	techo_der.rotation_degrees.z = -26.0

	_crear_bloque_estatico(Vector3(1.8, 0.85, 0.9), Vector3(-3.2, 0.5, -5.5), mat_madera)

func _construir_animal_muerto() -> void:
	var contenedor := Node3D.new()
	contenedor.name = "AnimalMuerto"
	contenedor.position = animal_pos
	add_child(contenedor)

	var mat_pelaje := _mat(Color(0.32, 0.24, 0.18))
	var mat_oscuro := _mat(Color(0.16, 0.12, 0.10))
	var mat_sangre := _mat(Color(0.28, 0.03, 0.03))

	var charco := _crear_mesh_caja(Vector3(0.55, 0.015, 0.42), Vector3(0.0, 0.008, 0.0), mat_sangre)
	contenedor.add_child(charco)

	var cuerpo_animal := Node3D.new()
	cuerpo_animal.position = Vector3(0.0, 0.10, 0.0)
	cuerpo_animal.rotation_degrees = Vector3(0.0, 28.0, 82.0)
	contenedor.add_child(cuerpo_animal)

	cuerpo_animal.add_child(_crear_mesh_caja(Vector3(0.22, 0.20, 0.46), Vector3.ZERO, mat_pelaje))
	cuerpo_animal.add_child(_crear_mesh_caja(Vector3(0.17, 0.16, 0.18), Vector3(0.0, 0.03, -0.30), mat_pelaje))
	cuerpo_animal.add_child(_crear_mesh_caja(Vector3(0.10, 0.09, 0.11), Vector3(0.0, 0.0, -0.42), mat_oscuro))
	cuerpo_animal.add_child(_crear_mesh_caja(Vector3(0.04, 0.09, 0.05), Vector3(-0.06, 0.13, -0.26), mat_oscuro))
	cuerpo_animal.add_child(_crear_mesh_caja(Vector3(0.04, 0.09, 0.05), Vector3(0.06, 0.13, -0.26), mat_oscuro))

	var cola := _crear_mesh_caja(Vector3(0.05, 0.05, 0.22), Vector3(0.0, 0.02, 0.31), mat_oscuro)
	cola.rotation_degrees.x = -18.0
	cuerpo_animal.add_child(cola)

	var posiciones_patas: Array[Vector3] = [
		Vector3(-0.08, -0.16, -0.16),
		Vector3(0.08, -0.16, -0.16),
		Vector3(-0.08, -0.16, 0.16),
		Vector3(0.08, -0.16, 0.16)
	]
	for p_pos in posiciones_patas:
		var pata := _crear_mesh_caja(Vector3(0.055, 0.22, 0.055), p_pos, mat_oscuro)
		pata.rotation_degrees.z = -12.0
		cuerpo_animal.add_child(pata)

	lupa_pivote = Node3D.new()
	lupa_pivote.name = "LupaIndicador"
	lupa_pivote.position = Vector3(0.0, 0.78, 0.0)
	contenedor.add_child(lupa_pivote)

	var mat_aro := StandardMaterial3D.new()
	mat_aro.albedo_color = Color(0.95, 0.85, 0.35)
	mat_aro.emission_enabled = true
	mat_aro.emission = Color(0.95, 0.80, 0.25)
	mat_aro.emission_energy_multiplier = 1.4

	var mat_cristal := StandardMaterial3D.new()
	mat_cristal.albedo_color = Color(0.65, 0.88, 1.0, 0.55)
	mat_cristal.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_cristal.emission_enabled = true
	mat_cristal.emission = Color(0.45, 0.75, 1.0)
	mat_cristal.emission_energy_multiplier = 0.8

	var mat_mango := StandardMaterial3D.new()
	mat_mango.albedo_color = Color(0.28, 0.15, 0.08)

	var aro_mi := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.11
	torus.outer_radius = 0.145
	torus.rings = 16
	torus.ring_segments = 8
	aro_mi.mesh = torus
	aro_mi.rotation_degrees.x = 90.0
	aro_mi.material_override = mat_aro
	lupa_pivote.add_child(aro_mi)

	var lente_mi := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.11
	cyl.bottom_radius = 0.11
	cyl.height = 0.02
	cyl.radial_segments = 16
	lente_mi.mesh = cyl
	lente_mi.rotation_degrees.x = 90.0
	lente_mi.material_override = mat_cristal
	lupa_pivote.add_child(lente_mi)

	var mango_mi := MeshInstance3D.new()
	var box_mango := BoxMesh.new()
	box_mango.size = Vector3(0.04, 0.22, 0.04)
	mango_mi.mesh = box_mango
	mango_mi.position = Vector3(0.15, -0.15, 0.0)
	mango_mi.rotation_degrees.z = 45.0
	mango_mi.material_override = mat_mango
	lupa_pivote.add_child(mango_mi)

func _construir_ui_investigacion() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "UIInvestigacion"
	add_child(canvas)

	lbl_prompt = Label.new()
	lbl_prompt.text = "Press E"
	lbl_prompt.visible = false
	lbl_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_prompt.add_theme_font_size_override("font_size", 22)
	lbl_prompt.add_theme_color_override("font_color", Color(0.95, 0.95, 0.85))
	lbl_prompt.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0))
	lbl_prompt.add_theme_constant_override("outline_size", 4)
	lbl_prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	lbl_prompt.offset_left = -80
	lbl_prompt.offset_right = 80
	lbl_prompt.offset_top = -150
	lbl_prompt.offset_bottom = -115
	canvas.add_child(lbl_prompt)

	panel_dialogo = PanelContainer.new()
	panel_dialogo.visible = false
	panel_dialogo.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel_dialogo.offset_left = 140
	panel_dialogo.offset_right = -140
	panel_dialogo.offset_top = -145
	panel_dialogo.offset_bottom = -30

	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.03, 0.04, 0.07, 0.88)
	estilo.border_width_left = 2
	estilo.border_width_top = 2
	estilo.border_width_right = 2
	estilo.border_width_bottom = 2
	estilo.border_color = Color(0.45, 0.48, 0.55, 0.9)
	estilo.content_margin_left = 24
	estilo.content_margin_right = 24
	estilo.content_margin_top = 18
	estilo.content_margin_bottom = 18
	panel_dialogo.add_theme_stylebox_override("panel", estilo)
	canvas.add_child(panel_dialogo)

	lbl_dialogo = Label.new()
	lbl_dialogo.text = "A poor little dead animal...\nIt feels strange seeing something like this lying in my own front yard."
	lbl_dialogo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_dialogo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_dialogo.add_theme_font_size_override("font_size", 21)
	lbl_dialogo.add_theme_color_override("font_color", Color(0.90, 0.92, 0.95))
	panel_dialogo.add_child(lbl_dialogo)

func _process(delta: float) -> void:
	if lupa_pivote:
		tiempo_lupa += delta * 2.6
		lupa_pivote.rotation.y += delta * 1.8
		lupa_pivote.position.y = 0.78 + sin(tiempo_lupa) * 0.08

	if not player_body:
		_buscar_player()
		return

	# Comprobar salida del jardín hacia Scene2
	if not saliendo_escena and not investigando and player_body.global_position.z > 11.8:
		saliendo_escena = true
		var manager := get_parent()
		if manager and manager.has_method("cambiar_escena"):
			manager.cambiar_escena("scene2", Vector3(0.0, 0.1, 8.2), 0.0)
		return

	var dist: float = player_body.global_position.distance_to(animal_pos)
	en_rango = dist <= 1.95

	if not investigando:
		lbl_prompt.visible = en_rango
	else:
		lbl_prompt.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E:
			if not investigando and en_rango:
				_comenzar_investigacion()
			elif investigando and not cerrando_investigacion and panel_dialogo.visible:
				_finalizar_investigacion()

func _comenzar_investigacion() -> void:
	investigando = true
	cerrando_investigacion = false
	lbl_prompt.visible = false

	if not player_node:
		_buscar_player()
	if player_node and player_node.has_method("iniciar_investigacion_suelo"):
		player_node.iniciar_investigacion_suelo(animal_pos)

	await get_tree().create_timer(0.32).timeout
	if investigando:
		panel_dialogo.visible = true

func _finalizar_investigacion() -> void:
	cerrando_investigacion = true
	panel_dialogo.visible = false

	if player_node and player_node.has_method("terminar_investigacion_suelo"):
		await player_node.terminar_investigacion_suelo()

	investigando = false
	cerrando_investigacion = false

func _buscar_player() -> void:
	var raiz := get_tree().current_scene
	if raiz:
		player_body = raiz.find_child("PlayerBody", true, false)
		if player_body:
			player_node = player_body.get_parent()

func _crear_bloque_estatico(tamano: Vector3, pos: Vector3, mat: StandardMaterial3D) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.position = pos
	add_child(sb)

	var mi := _crear_mesh_caja(tamano, Vector3.ZERO, mat)
	sb.add_child(mi)

	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = tamano
	col.shape = shape
	sb.add_child(col)

	return sb

func _crear_mesh_caja(tamano: Vector3, pos: Vector3, mat: StandardMaterial3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = tamano
	mi.mesh = box
	mi.material_override = mat
	mi.position = pos
	return mi

func _mat(color: Color, emisivo: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.95
	if emisivo:
		m.emission_enabled = true
		m.emission = Color(0.15, 0.22, 0.30)
		m.emission_energy_multiplier = 0.7
	return m
