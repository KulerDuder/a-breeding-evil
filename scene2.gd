extends Node3D

var valla_pos: Vector3 = Vector3(0.0, 0.0, -15.2)
var lupa_pivote: Node3D
var player_node: Node3D
var player_body: Node3D

var lbl_prompt: Label
var panel_dialogo: PanelContainer
var lbl_dialogo: Label

var en_rango: bool = false
var investigando: bool = false
var cerrando_investigacion: bool = false
var volviendo_escena: bool = false
var tiempo_lupa: float = 0.0

func _ready() -> void:
	_construir_escenario()
	_construir_valla_rota()
	_construir_ui_investigacion()

func _construir_escenario() -> void:
	var mat_tierra := _mat(Color(0.16, 0.14, 0.11))
	var mat_bosque := _mat(Color(0.08, 0.12, 0.08))
	var mat_tronco := _mat(Color(0.18, 0.11, 0.07))
	var mat_copa := _mat(Color(0.09, 0.15, 0.09))

	# Terreno base del bosque (24m ancho x 32m largo)
	_crear_bloque_estatico(Vector3(24.0, 0.4, 32.0), Vector3(0.0, -0.2, -4.0), mat_bosque)

	# Camino largo de tierra central desde Z=10 hasta Z=-16
	_crear_bloque_estatico(Vector3(3.4, 0.05, 26.5), Vector3(0.0, 0.025, -3.0), mat_tierra)

	# Límites laterales invisibles del camino
	_crear_pared_invisible(Vector3(0.5, 3.0, 28.0), Vector3(-3.4, 1.5, -3.0))
	_crear_pared_invisible(Vector3(0.5, 3.0, 28.0), Vector3(3.4, 1.5, -3.0))

	# Hileras de árboles low-poly a ambos lados del camino
	var posiciones_z: Array[float] = [7.5, 3.5, -0.5, -4.5, -8.5, -12.5, -16.5]
	for i in range(posiciones_z.size()):
		var z: float = posiciones_z[i]
		var offset_izq: float = -4.6 - (i % 2) * 0.8
		var offset_der: float = 4.6 + ((i + 1) % 2) * 0.8

		_crear_arbol_bosque(Vector3(offset_izq, 0.0, z), mat_tronco, mat_copa, 1.0 + (i % 3) * 0.15)
		_crear_arbol_bosque(Vector3(offset_der, 0.0, z - 1.2), mat_tronco, mat_copa, 1.1 + ((i + 1) % 3) * 0.15)

		_crear_arbol_bosque(Vector3(offset_izq - 3.6, 0.0, z - 1.8), mat_tronco, mat_copa, 1.3)
		_crear_arbol_bosque(Vector3(offset_der + 3.6, 0.0, z + 0.6), mat_tronco, mat_copa, 1.3)

func _crear_arbol_bosque(pos: Vector3, mat_tronco: StandardMaterial3D, mat_copa: StandardMaterial3D, escala: float) -> void:
	_crear_bloque_estatico(Vector3(0.6 * escala, 3.4 * escala, 0.6 * escala), pos + Vector3(0.0, 1.7 * escala, 0.0), mat_tronco)

	var copa1 := _crear_mesh_caja(Vector3(2.8 * escala, 2.4 * escala, 2.8 * escala), pos + Vector3(0.0, 3.8 * escala, 0.0), mat_copa)
	copa1.rotation_degrees = Vector3(6.0, 22.0, -5.0)
	add_child(copa1)

	var copa2 := _crear_mesh_caja(Vector3(1.9 * escala, 1.9 * escala, 1.9 * escala), pos + Vector3(0.2, 5.1 * escala, -0.1), mat_copa)
	copa2.rotation_degrees = Vector3(-8.0, 48.0, 10.0)
	add_child(copa2)

func _construir_valla_rota() -> void:
	var mat_madera_vieja := _mat(Color(0.24, 0.16, 0.10))
	var mat_madera_astilla := _mat(Color(0.32, 0.22, 0.14))

	_crear_pared_invisible(Vector3(8.0, 2.5, 0.6), Vector3(0.0, 1.25, -15.8))

	# Tramo izquierdo de la valla
	_crear_bloque_estatico(Vector3(0.22, 1.45, 0.22), Vector3(-2.6, 0.72, -15.6), mat_madera_vieja)
	_crear_bloque_estatico(Vector3(0.22, 1.40, 0.22), Vector3(-1.3, 0.70, -15.6), mat_madera_vieja)
	_crear_bloque_estatico(Vector3(1.6, 0.16, 0.08), Vector3(-1.95, 1.10, -15.52), mat_madera_vieja)
	_crear_bloque_estatico(Vector3(1.6, 0.16, 0.08), Vector3(-1.95, 0.55, -15.52), mat_madera_vieja)

	# Tramo derecho de la valla
	_crear_bloque_estatico(Vector3(0.22, 1.45, 0.22), Vector3(1.3, 0.72, -15.6), mat_madera_vieja)
	_crear_bloque_estatico(Vector3(0.22, 1.45, 0.22), Vector3(2.6, 0.72, -15.6), mat_madera_vieja)
	_crear_bloque_estatico(Vector3(1.6, 0.16, 0.08), Vector3(1.95, 1.10, -15.52), mat_madera_vieja)
	_crear_bloque_estatico(Vector3(1.6, 0.16, 0.08), Vector3(1.95, 0.55, -15.52), mat_madera_vieja)

	# Sección central ROTA
	var poste_roto := _crear_mesh_caja(Vector3(0.20, 0.65, 0.20), Vector3(-0.05, 0.30, -15.6), mat_madera_astilla)
	poste_roto.rotation_degrees = Vector3(14.0, 10.0, -18.0)
	add_child(poste_roto)

	var tablon_caido1 := _crear_mesh_caja(Vector3(1.35, 0.15, 0.08), Vector3(-0.35, 0.08, -15.15), mat_madera_astilla)
	tablon_caido1.rotation_degrees = Vector3(82.0, 24.0, 12.0)
	add_child(tablon_caido1)

	var tablon_caido2 := _crear_mesh_caja(Vector3(1.15, 0.15, 0.08), Vector3(0.42, 0.10, -15.30), mat_madera_astilla)
	tablon_caido2.rotation_degrees = Vector3(74.0, -32.0, -15.0)
	add_child(tablon_caido2)

	var tablon_colgando := _crear_mesh_caja(Vector3(1.25, 0.15, 0.08), Vector3(0.72, 0.42, -15.48), mat_madera_astilla)
	tablon_colgando.rotation_degrees = Vector3(0.0, 8.0, -38.0)
	add_child(tablon_colgando)

	# Lupa flotante
	lupa_pivote = Node3D.new()
	lupa_pivote.name = "LupaVallaRota"
	lupa_pivote.position = Vector3(0.0, 0.95, -15.2)
	add_child(lupa_pivote)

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
	canvas.name = "UIInvestigacionScene2"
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
	lbl_dialogo.text = "I've never seen this fence broken like this before...\nI wonder what lies beyond it."
	lbl_dialogo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_dialogo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_dialogo.add_theme_font_size_override("font_size", 21)
	lbl_dialogo.add_theme_color_override("font_color", Color(0.90, 0.92, 0.95))
	panel_dialogo.add_child(lbl_dialogo)

func _process(delta: float) -> void:
	if lupa_pivote:
		tiempo_lupa += delta * 2.6
		lupa_pivote.rotation.y += delta * 1.8
		lupa_pivote.position.y = 0.95 + sin(tiempo_lupa) * 0.08

	if not player_body:
		_buscar_player()
		return

	# Si el jugador regresa hacia atrás al inicio del camino, vuelve al jardín (Scene1)
	if not volviendo_escena and not investigando and player_body.global_position.z > 9.5:
		volviendo_escena = true
		var manager := get_parent()
		if manager and manager.has_method("cambiar_escena"):
			manager.cambiar_escena("scene1", Vector3(0.0, 0.1, 10.6), 0.0)
		return

	var dist: float = player_body.global_position.distance_to(valla_pos)
	en_rango = dist <= 2.35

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
		player_node.iniciar_investigacion_suelo(valla_pos)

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

	# Tras leer lo de la valla rota, cruzamos directos a Scene3 (camino curvo empinado hacia la fábrica)
	volviendo_escena = true
	var manager := get_parent()
	if manager and manager.has_method("cambiar_escena"):
		manager.cambiar_escena("scene3", Vector3(0.0, 0.25, 11.0), 0.0)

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

func _crear_pared_invisible(tamano: Vector3, pos: Vector3) -> void:
	var sb := StaticBody3D.new()
	sb.position = pos
	add_child(sb)

	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = tamano
	col.shape = shape
	sb.add_child(col)

func _crear_mesh_caja(tamano: Vector3, pos: Vector3, mat: StandardMaterial3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = tamano
	mi.mesh = box
	mi.material_override = mat
	mi.position = pos
	return mi

func _mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.95
	return m
