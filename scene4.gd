extends Node3D

var guardia_pos: Vector3 = Vector3(3.15, 0.0, -2.55)
var lupa_pivote: Node3D
var player_node: Node3D
var player_body: Node3D

var lbl_prompt: Label
var panel_dialogo: PanelContainer
var lbl_dialogo: Label

var en_rango: bool = false
var investigando: bool = false
var cerrando_investigacion: bool = false
var cambiando_escena: bool = false
var linterna_recogida: bool = false
var mostrando_aviso_linterna: bool = false
var tiempo_lupa: float = 0.0

func _ready() -> void:
	_construir_entrada_fabrica()
	_construir_guardia_muerto()
	_construir_ui_investigacion()

func _construir_entrada_fabrica() -> void:
	var mat_suelo := _mat(Color(0.14, 0.14, 0.16))
	var mat_muro_fab := _mat(Color(0.22, 0.23, 0.26))
	var mat_ladrillo := _mat(Color(0.26, 0.16, 0.14))
	var mat_metal := _mat(Color(0.11, 0.12, 0.14))
	var mat_negro_puro := StandardMaterial3D.new()
	mat_negro_puro.albedo_color = Color(0.0, 0.0, 0.0)
	mat_negro_puro.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	# Suelo de hormigón de la explanada frontal
	_crear_bloque_estatico(Vector3(18.0, 0.4, 22.0), Vector3(0.0, -0.2, 1.0), mat_suelo)

	# Muros laterales
	_crear_bloque_estatico(Vector3(0.6, 4.5, 16.0), Vector3(-6.8, 2.25, 4.0), mat_ladrillo)
	_crear_bloque_estatico(Vector3(0.6, 4.5, 16.0), Vector3(6.8, 2.25, 4.0), mat_ladrillo)

	# Fachada de la fábrica en Z = -3.0
	_crear_bloque_estatico(Vector3(5.2, 6.5, 0.8), Vector3(-4.4, 3.25, -3.0), mat_muro_fab)
	_crear_bloque_estatico(Vector3(5.2, 6.5, 0.8), Vector3(4.4, 3.25, -3.0), mat_muro_fab)
	_crear_bloque_estatico(Vector3(3.6, 2.7, 0.8), Vector3(0.0, 5.15, -3.0), mat_muro_fab)

	# Marco metálico de la gran entrada negra
	_crear_bloque_estatico(Vector3(0.28, 3.9, 1.0), Vector3(-1.85, 1.95, -3.0), mat_metal)
	_crear_bloque_estatico(Vector3(0.28, 3.9, 1.0), Vector3(1.85, 1.95, -3.0), mat_metal)
	_crear_bloque_estatico(Vector3(4.0, 0.30, 1.0), Vector3(0.0, 3.85, -3.0), mat_metal)

	# Túnel negro interior hacia Scene5
	_crear_bloque_estatico(Vector3(0.3, 4.0, 5.5), Vector3(-1.85, 2.0, -5.75), mat_negro_puro)
	_crear_bloque_estatico(Vector3(0.3, 4.0, 5.5), Vector3(1.85, 2.0, -5.75), mat_negro_puro)
	add_child(_crear_mesh_caja(Vector3(4.0, 0.3, 5.5), Vector3(0.0, 3.85, -5.75), mat_negro_puro))
	add_child(_crear_mesh_caja(Vector3(4.0, 4.0, 0.2), Vector3(0.0, 2.0, -8.4), mat_negro_puro))

	# Luz tenue sobre el portón
	var foco := OmniLight3D.new()
	foco.position = Vector3(1.5, 4.2, -1.6)
	foco.light_color = Color(0.85, 0.90, 1.0)
	foco.light_energy = 2.6
	foco.omni_range = 9.0
	foco.shadow_enabled = true
	add_child(foco)

func _construir_guardia_muerto() -> void:
	var contenedor := Node3D.new()
	contenedor.name = "GuardiaMuerto"
	contenedor.position = guardia_pos
	add_child(contenedor)

	var mat_uniforme := _mat(Color(0.11, 0.16, 0.26))
	var mat_pantalon := _mat(Color(0.09, 0.11, 0.16))
	var mat_piel := _mat(Color(0.72, 0.58, 0.50))
	var mat_botas := _mat(Color(0.06, 0.06, 0.07))
	var mat_gorra := _mat(Color(0.08, 0.11, 0.18))
	var mat_visera := _mat(Color(0.03, 0.03, 0.04))
	var mat_sangre := _mat(Color(0.26, 0.02, 0.02))

	contenedor.add_child(_crear_mesh_caja(Vector3(0.85, 0.015, 0.75), Vector3(0.0, 0.008, 0.15), mat_sangre))
	contenedor.add_child(_crear_mesh_caja(Vector3(0.55, 0.65, 0.02), Vector3(-0.05, 0.42, -0.04), mat_sangre))

	var col_body := StaticBody3D.new()
	col_body.position = Vector3(0.0, 0.45, 0.22)
	contenedor.add_child(col_body)
	var col_shape := CollisionShape3D.new()
	var box_col := BoxShape3D.new()
	box_col.size = Vector3(0.65, 0.9, 0.65)
	col_shape.shape = box_col
	col_body.add_child(col_shape)

	# Cadáver sentado contra la pared
	contenedor.add_child(_crear_mesh_caja(Vector3(0.42, 0.18, 0.28), Vector3(0.0, 0.09, 0.14), mat_pantalon))

	var torso := _crear_mesh_caja(Vector3(0.46, 0.56, 0.25), Vector3(0.0, 0.42, 0.10), mat_uniforme)
	torso.rotation_degrees = Vector3(-14.0, 4.0, -7.0)
	contenedor.add_child(torso)

	var cinturon := _crear_mesh_caja(Vector3(0.48, 0.08, 0.27), Vector3(0.0, 0.19, 0.12), mat_botas)
	cinturon.rotation_degrees = Vector3(-14.0, 4.0, -7.0)
	contenedor.add_child(cinturon)

	var cabeza := _crear_mesh_caja(Vector3(0.25, 0.28, 0.26), Vector3(0.05, 0.78, 0.19), mat_piel)
	cabeza.rotation_degrees = Vector3(34.0, -12.0, -24.0)
	contenedor.add_child(cabeza)

	var gorra := _crear_mesh_caja(Vector3(0.26, 0.10, 0.27), Vector3(-0.38, 0.05, 0.36), mat_gorra)
	gorra.rotation_degrees = Vector3(0.0, 35.0, 0.0)
	contenedor.add_child(gorra)
	var visera := _crear_mesh_caja(Vector3(0.24, 0.02, 0.10), Vector3(-0.32, 0.02, 0.48), mat_visera)
	visera.rotation_degrees = Vector3(0.0, 35.0, 0.0)
	contenedor.add_child(visera)

	var pierna_izq := _crear_mesh_caja(Vector3(0.17, 0.17, 0.68), Vector3(-0.14, 0.09, 0.52), mat_pantalon)
	pierna_izq.rotation_degrees = Vector3(0.0, -8.0, 0.0)
	contenedor.add_child(pierna_izq)
	var bota_izq := _crear_mesh_caja(Vector3(0.18, 0.22, 0.16), Vector3(-0.18, 0.11, 0.88), mat_botas)
	bota_izq.rotation_degrees = Vector3(0.0, -8.0, 14.0)
	contenedor.add_child(bota_izq)

	var pierna_der := _crear_mesh_caja(Vector3(0.17, 0.17, 0.66), Vector3(0.14, 0.09, 0.50), mat_pantalon)
	pierna_der.rotation_degrees = Vector3(0.0, 12.0, 0.0)
	contenedor.add_child(pierna_der)
	var bota_der := _crear_mesh_caja(Vector3(0.18, 0.22, 0.16), Vector3(0.21, 0.11, 0.85), mat_botas)
	bota_der.rotation_degrees = Vector3(0.0, 12.0, -18.0)
	contenedor.add_child(bota_der)

	var brazo_izq := _crear_mesh_caja(Vector3(0.13, 0.52, 0.14), Vector3(-0.29, 0.36, 0.16), mat_uniforme)
	brazo_izq.rotation_degrees = Vector3(16.0, 0.0, 18.0)
	contenedor.add_child(brazo_izq)
	contenedor.add_child(_crear_mesh_caja(Vector3(0.11, 0.11, 0.12), Vector3(-0.37, 0.10, 0.24), mat_piel))

	var brazo_der := _crear_mesh_caja(Vector3(0.13, 0.52, 0.14), Vector3(0.29, 0.35, 0.15), mat_uniforme)
	brazo_der.rotation_degrees = Vector3(12.0, 0.0, -22.0)
	contenedor.add_child(brazo_der)
	contenedor.add_child(_crear_mesh_caja(Vector3(0.11, 0.11, 0.12), Vector3(0.39, 0.09, 0.21), mat_piel))

	# Lupa flotante sobre el guardia
	lupa_pivote = Node3D.new()
	lupa_pivote.name = "LupaGuardia"
	lupa_pivote.position = Vector3(0.0, 1.35, 0.25)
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
	canvas.name = "UIInvestigacionScene4"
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
	lbl_dialogo.text = ""
	lbl_dialogo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_dialogo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_dialogo.add_theme_font_size_override("font_size", 21)
	lbl_dialogo.add_theme_color_override("font_color", Color(0.90, 0.92, 0.95))
	panel_dialogo.add_child(lbl_dialogo)

func _process(delta: float) -> void:
	if lupa_pivote:
		tiempo_lupa += delta * 2.6
		lupa_pivote.rotation.y += delta * 1.8
		lupa_pivote.position.y = 1.35 + sin(tiempo_lupa) * 0.08

	if not player_body:
		_buscar_player()
		return

	if cambiando_escena:
		return

	# Al adentrarse lo suficiente en la gran entrada negra (Z < -5.8), pasamos a Scene5
	if not investigando and player_body.global_position.z < -5.8 and abs(player_body.global_position.x) < 1.8:
		cambiando_escena = true
		var manager := get_parent()
		if manager and manager.has_method("cambiar_escena"):
			manager.cambiar_escena("scene5", Vector3(0.0, 0.1, 6.0), 0.0)
		return

	# Si vuelve hacia atrás al borde del patio (Z > 9.5), regresa a la cima de Scene3
	if not investigando and player_body.global_position.z > 9.5:
		cambiando_escena = true
		var manager := get_parent()
		if manager and manager.has_method("cambiar_escena"):
			manager.cambiar_escena("scene3", Vector3(1.8, 6.2, -15.2), 180.0)
		return

	var dist: float = player_body.global_position.distance_to(guardia_pos + Vector3(0.0, 0.0, 0.4))
	en_rango = dist <= 2.1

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
				if not linterna_recogida and not mostrando_aviso_linterna:
					_otorgar_linterna()
				else:
					_finalizar_investigacion()

func _comenzar_investigacion() -> void:
	investigando = true
	cerrando_investigacion = false
	mostrando_aviso_linterna = false
	lbl_prompt.visible = false

	if not player_node:
		_buscar_player()
	if player_node and player_node.has_method("iniciar_investigacion_suelo"):
		player_node.iniciar_investigacion_suelo(guardia_pos + Vector3(0.0, 0.35, 0.2))

	if not linterna_recogida:
		lbl_dialogo.add_theme_color_override("font_color", Color(0.90, 0.92, 0.95))
		lbl_dialogo.text = "A security guard... He's dead.\nSomething brutal attacked him right outside the entrance. There is a heavy flashlight clipped to his belt."
	else:
		lbl_dialogo.add_theme_color_override("font_color", Color(0.90, 0.92, 0.95))
		lbl_dialogo.text = "The dead security guard. I already took his flashlight."

	await get_tree().create_timer(0.32).timeout
	if investigando:
		panel_dialogo.visible = true

func _otorgar_linterna() -> void:
	linterna_recogida = true
	mostrando_aviso_linterna = true

	if player_node and player_node.has_method("equipar_linterna"):
		player_node.equipar_linterna()

	# Aviso destacado en color cálido/dorado estilo Resident Evil al obtener un objeto clave
	lbl_dialogo.add_theme_color_override("font_color", Color(0.98, 0.86, 0.45))
	lbl_dialogo.text = "You obtained a Flashlight.\nYour right hand is now occupied aiming the beam ahead."

func _finalizar_investigacion() -> void:
	cerrando_investigacion = true
	panel_dialogo.visible = false
	mostrando_aviso_linterna = false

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

func _mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.95
	return m
