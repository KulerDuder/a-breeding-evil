extends Node3D

var puerta_pos: Vector3 = Vector3(0.0, 0.0, -13.6)
var mesa_llave_pos: Vector3 = Vector3(4.3, 0.85, -10.4)

var pivote_puerta: Node3D
var lupa_puerta: Node3D
var lupa_llave: Node3D
var malla_llave_mesa: Node3D

var player_node: Node3D
var player_body: Node3D

var lbl_prompt: Label
var panel_dialogo: PanelContainer
var lbl_dialogo: Label

var en_rango_puerta: bool = false
var en_rango_llave: bool = false
var investigando: bool = false
var cerrando_dialogo: bool = false
var llave_recogida: bool = false
var puerta_abierta: bool = false
var abriendo_puerta: bool = false
var cambiando_escena: bool = false
var tiempo_lupa: float = 0.0

# Registro para apagar las luces globales/exteriores en Scene5 y restaurarlas al salir
var luces_exteriores_ocultas: Array[Node3D] = []
var world_envs_desactivados: Array[Dictionary] = []

func _ready() -> void:
	_activar_oscuridad_total()
	_construir_pasillo_acero()
	_construir_sala_lateral_y_llave()
	_construir_puerta_final()
	_construir_ui()

func _exit_tree() -> void:
	_restaurar_iluminacion_exterior()

func _activar_oscuridad_total() -> void:
	var raiz := get_tree().current_scene
	if raiz:
		# Apagar cualquier luz direccional, omni o spot externa, conservando la linterna y el halo del jugador
		for nodo in raiz.find_children("*", "Light3D", true, false):
			if not is_ancestor_of(nodo) and nodo.name != "HazLinterna" and nodo.name != "HaloLuzPlayer":
				if nodo.visible:
					luces_exteriores_ocultas.append(nodo)
					nodo.visible = false

		# Guardar y desactivar cualquier WorldEnvironment previo para evitar luz ambiental del cielo
		for we in raiz.find_children("*", "WorldEnvironment", true, false):
			if not is_ancestor_of(we) and we.environment != null:
				world_envs_desactivados.append({
					"nodo": we,
					"env": we.environment
				})
				we.environment = null

	# Crear un WorldEnvironment propio negro absoluto (sin luz ambiental ni cielo)
	var env_oscuro := Environment.new()
	env_oscuro.background_mode = Environment.BG_COLOR
	env_oscuro.background_color = Color(0.0, 0.0, 0.0)
	env_oscuro.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env_oscuro.ambient_light_color = Color(0.0, 0.0, 0.0)
	env_oscuro.ambient_light_energy = 0.0
	env_oscuro.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED

	var we_interior := WorldEnvironment.new()
	we_interior.name = "WorldEnvironmentOscuridadTotal"
	we_interior.environment = env_oscuro
	add_child(we_interior)

func _restaurar_iluminacion_exterior() -> void:
	for luz in luces_exteriores_ocultas:
		if is_instance_valid(luz):
			luz.visible = true
	luces_exteriores_ocultas.clear()

	for datos in world_envs_desactivados:
		var we = datos["nodo"]
		if is_instance_valid(we):
			we.environment = datos["env"]
	world_envs_desactivados.clear()

func _construir_pasillo_acero() -> void:
	var mat_acero := _mat_metal(Color(0.22, 0.24, 0.27), 0.65, 0.55)
	var mat_acero_oscuro := _mat_metal(Color(0.13, 0.14, 0.16), 0.75, 0.45)
	var mat_oxido1 := _mat_metal(Color(0.36, 0.16, 0.08), 0.15, 0.92)
	var mat_oxido2 := _mat_metal(Color(0.28, 0.11, 0.06), 0.10, 0.95)

	# Suelo del pasillo largo (Z de 8.0 hasta -18.0)
	_crear_bloque_estatico(Vector3(3.8, 0.4, 26.0), Vector3(0.0, -0.2, -5.0), mat_acero_oscuro)
	# Techo del pasillo
	add_child(_crear_mesh_caja(Vector3(4.0, 0.3, 26.0), Vector3(0.0, 3.75, -5.0), mat_acero_oscuro))

	# Pared izquierda completa del pasillo
	_crear_bloque_estatico(Vector3(0.35, 3.8, 26.0), Vector3(-1.95, 1.9, -5.0), mat_acero)

	# Pared derecha dividida para dejar el vano de entrada a la sala lateral (Z de -7.6 a -12.4)
	_crear_bloque_estatico(Vector3(0.35, 3.8, 15.6), Vector3(1.95, 1.9, 0.2), mat_acero)
	_crear_bloque_estatico(Vector3(0.35, 3.8, 5.6), Vector3(1.95, 1.9, -15.2), mat_acero)
	_crear_bloque_estatico(Vector3(0.35, 1.1, 4.8), Vector3(1.95, 3.25, -10.0), mat_acero)

	# Vigas estructurales de acero cada 3.5 metros
	for i in range(7):
		var z_viga: float = 6.0 - i * 3.4
		add_child(_crear_mesh_caja(Vector3(0.22, 3.6, 0.25), Vector3(-1.72, 1.8, z_viga), mat_acero_oscuro))
		if z_viga > -7.5 or z_viga < -12.5:
			add_child(_crear_mesh_caja(Vector3(0.22, 3.6, 0.25), Vector3(1.72, 1.8, z_viga), mat_acero_oscuro))
		add_child(_crear_mesh_caja(Vector3(3.6, 0.24, 0.25), Vector3(0.0, 3.5, z_viga), mat_acero_oscuro))

	# Manchas de óxido en paredes y suelo a lo largo del pasillo
	var manchas_izq: Array[Vector4] = [
		Vector4(0.03, 0.85, 1.4, 5.2),
		Vector4(0.03, 1.35, 2.1, 1.8),
		Vector4(0.03, 0.65, 1.1, -1.6),
		Vector4(0.03, 1.55, 2.4, -5.2),
		Vector4(0.03, 0.90, 1.7, -8.8),
		Vector4(0.03, 1.40, 1.9, -12.2)
	]
	for idx in range(manchas_izq.size()):
		var m := manchas_izq[idx]
		var mat_ox := mat_oxido1 if idx % 2 == 0 else mat_oxido2
		var y_pos: float = 0.55 + (idx % 3) * 0.65
		add_child(_crear_mesh_caja(Vector3(m.x, m.y, m.z), Vector3(-1.76, y_pos, m.w), mat_ox))

	var manchas_der: Array[Vector4] = [
		Vector4(0.03, 1.10, 1.8, 4.4),
		Vector4(0.03, 0.75, 1.5, 0.6),
		Vector4(0.03, 1.45, 2.2, -3.4),
		Vector4(0.03, 0.95, 1.4, -6.5),
		Vector4(0.03, 1.25, 1.6, -13.1)
	]
	for idx in range(manchas_der.size()):
		var m := manchas_der[idx]
		var mat_ox := mat_oxido2 if idx % 2 == 0 else mat_oxido1
		var y_pos: float = 0.65 + ((idx + 1) % 3) * 0.60
		add_child(_crear_mesh_caja(Vector3(m.x, m.y, m.z), Vector3(1.76, y_pos, m.w), mat_ox))

	# Manchas de óxido y humedad en el suelo metálico
	for s in range(6):
		var z_s: float = 5.5 - s * 3.1
		var x_s: float = -0.65 if s % 2 == 0 else 0.70
		add_child(_crear_mesh_caja(Vector3(1.25, 0.012, 1.65), Vector3(x_s, 0.006, z_s), mat_oxido2))

func _construir_sala_lateral_y_llave() -> void:
	var mat_acero := _mat_metal(Color(0.20, 0.22, 0.25), 0.60, 0.58)
	var mat_oxido := _mat_metal(Color(0.38, 0.17, 0.08), 0.20, 0.90)
	var mat_mesa := _mat_metal(Color(0.26, 0.18, 0.14), 0.35, 0.82)

	# Suelo y techo de la sala lateral
	_crear_bloque_estatico(Vector3(4.8, 0.4, 5.2), Vector3(4.1, -0.2, -10.1), mat_acero)
	add_child(_crear_mesh_caja(Vector3(4.8, 0.3, 5.2), Vector3(4.1, 3.75, -10.1), mat_acero))

	# Paredes de la sala lateral
	_crear_bloque_estatico(Vector3(4.8, 3.8, 0.35), Vector3(4.1, 1.9, -7.5), mat_acero)
	_crear_bloque_estatico(Vector3(4.8, 3.8, 0.35), Vector3(4.1, 1.9, -12.7), mat_acero)
	_crear_bloque_estatico(Vector3(0.35, 3.8, 5.4), Vector3(6.45, 1.9, -10.1), mat_acero)

	# Mancha grande de óxido en la pared del fondo de la sala
	add_child(_crear_mesh_caja(Vector3(0.03, 1.6, 2.6), Vector3(6.26, 1.4, -10.2), mat_oxido))

	# --- MESA METÁLICA EN LA SALA ---
	var centro_mesa := Vector3(4.4, 0.0, -10.4)
	_crear_bloque_estatico(Vector3(1.3, 0.08, 1.9), centro_mesa + Vector3(0.0, 0.80, 0.0), mat_mesa)

	var offsets_patas: Array[Vector3] = [
		Vector3(-0.55, 0.40, -0.82),
		Vector3(0.55, 0.40, -0.82),
		Vector3(-0.55, 0.40, 0.82),
		Vector3(0.55, 0.40, 0.82)
	]
	for p in offsets_patas:
		_crear_bloque_estatico(Vector3(0.08, 0.80, 0.08), centro_mesa + p, mat_mesa)

	# --- LLAVE OXIDADA SOBRE LA MESA ---
	malla_llave_mesa = Node3D.new()
	malla_llave_mesa.name = "LlaveOxidadaMesa"
	malla_llave_mesa.position = mesa_llave_pos
	malla_llave_mesa.rotation_degrees = Vector3(0.0, 32.0, 0.0)
	add_child(malla_llave_mesa)

	var mat_llave := _mat_metal(Color(0.52, 0.23, 0.10), 0.45, 0.82)
	malla_llave_mesa.add_child(_crear_mesh_caja(Vector3(0.11, 0.025, 0.11), Vector3(0.0, 0.012, 0.08), mat_llave))
	malla_llave_mesa.add_child(_crear_mesh_caja(Vector3(0.03, 0.022, 0.22), Vector3(0.0, 0.011, -0.06), mat_llave))
	malla_llave_mesa.add_child(_crear_mesh_caja(Vector3(0.045, 0.022, 0.03), Vector3(0.03, 0.011, -0.11), mat_llave))
	malla_llave_mesa.add_child(_crear_mesh_caja(Vector3(0.055, 0.022, 0.03), Vector3(0.035, 0.011, -0.155), mat_llave))

	# Lupa flotante sobre la llave
	lupa_llave = _crear_lupa_indicador()
	lupa_llave.position = mesa_llave_pos + Vector3(0.0, 0.62, 0.0)
	add_child(lupa_llave)

func _construir_puerta_final() -> void:
	var mat_marco := _mat_metal(Color(0.14, 0.15, 0.17), 0.70, 0.50)
	var mat_hoja_puerta := _mat_metal(Color(0.24, 0.22, 0.21), 0.55, 0.68)
	var mat_oxido_puerta := _mat_metal(Color(0.42, 0.18, 0.08), 0.20, 0.90)
	var mat_cerradura := _mat_metal(Color(0.68, 0.56, 0.22), 0.85, 0.35)

	# Muros laterales que enmarcan la puerta al final del pasillo (Z = -14.0)
	_crear_bloque_estatico(Vector3(1.1, 3.8, 0.45), Vector3(-1.35, 1.9, -14.0), mat_marco)
	_crear_bloque_estatico(Vector3(1.1, 3.8, 0.45), Vector3(1.35, 1.9, -14.0), mat_marco)
	_crear_bloque_estatico(Vector3(1.6, 1.2, 0.45), Vector3(0.0, 3.2, -14.0), mat_marco)

	# Pivote en la bisagra izquierda
	pivote_puerta = Node3D.new()
	pivote_puerta.name = "PivotePuertaAcero"
	pivote_puerta.position = Vector3(-0.78, 0.0, -14.0)
	add_child(pivote_puerta)

	# Hoja de la puerta con colisión hija
	var hoja := _crear_bloque_estatico_en(pivote_puerta, Vector3(1.56, 2.6, 0.16), Vector3(0.78, 1.3, 0.0), mat_hoja_puerta)
	hoja.add_child(_crear_mesh_caja(Vector3(0.75, 0.95, 0.18), Vector3(-0.15, -0.35, 0.0), mat_oxido_puerta))
	hoja.add_child(_crear_mesh_caja(Vector3(0.14, 0.28, 0.22), Vector3(0.58, -0.10, 0.0), mat_cerradura))

	# Lupa flotante delante de la cerradura
	lupa_puerta = _crear_lupa_indicador()
	lupa_puerta.position = Vector3(0.45, 1.35, -13.55)
	add_child(lupa_puerta)

func _crear_lupa_indicador() -> Node3D:
	var pivote := Node3D.new()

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
	torus.inner_radius = 0.10
	torus.outer_radius = 0.135
	torus.rings = 16
	torus.ring_segments = 8
	aro_mi.mesh = torus
	aro_mi.rotation_degrees.x = 90.0
	aro_mi.material_override = mat_aro
	pivote.add_child(aro_mi)

	var lente_mi := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.10
	cyl.bottom_radius = 0.10
	cyl.height = 0.02
	cyl.radial_segments = 16
	lente_mi.mesh = cyl
	lente_mi.rotation_degrees.x = 90.0
	lente_mi.material_override = mat_cristal
	pivote.add_child(lente_mi)

	var mango_mi := MeshInstance3D.new()
	var box_mango := BoxMesh.new()
	box_mango.size = Vector3(0.038, 0.20, 0.038)
	mango_mi.mesh = box_mango
	mango_mi.position = Vector3(0.14, -0.14, 0.0)
	mango_mi.rotation_degrees.z = 45.0
	mango_mi.material_override = mat_mango
	pivote.add_child(mango_mi)

	return pivote

func _construir_ui() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "UIScene5"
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
	tiempo_lupa += delta * 2.6
	if lupa_puerta and lupa_puerta.visible:
		lupa_puerta.rotation.y += delta * 1.8
		lupa_puerta.position.y = 1.35 + sin(tiempo_lupa) * 0.07

	if lupa_llave and lupa_llave.visible:
		lupa_llave.rotation.y += delta * 1.8
		lupa_llave.position.y = (mesa_llave_pos.y + 0.62) + sin(tiempo_lupa) * 0.07

	if not player_body:
		_buscar_player()
		return

	if cambiando_escena:
		return

	var pos_p: Vector3 = player_body.global_position

	# Si tenemos la llave oxidada y nos acercamos a la puerta del final, se abre automáticamente y desaparece la llave
	if llave_recogida and not puerta_abierta and not abriendo_puerta and not investigando:
		if pos_p.distance_to(puerta_pos) <= 2.45:
			_abrir_puerta_automaticamente()
			return

	# Al cruzar la puerta abierta hacia adelante (Z < -15.4), pasamos a Scene6
	if puerta_abierta and not investigando and pos_p.z < -15.4:
		cambiando_escena = true
		var manager := get_parent()
		if manager and manager.has_method("cambiar_escena"):
			manager.cambiar_escena("scene6", Vector3(0.0, 0.1, 6.0), 0.0)
		return

	# Si volvemos hacia atrás por la entrada del pasillo (Z > 7.4), regresamos a Scene4
	if not investigando and pos_p.z > 7.4:
		cambiando_escena = true
		var manager := get_parent()
		if manager and manager.has_method("cambiar_escena"):
			manager.cambiar_escena("scene4", Vector3(0.0, 0.1, -4.4), 180.0)
		return

	en_rango_puerta = (not puerta_abierta) and (pos_p.distance_to(puerta_pos) <= 2.2)
	en_rango_llave = (not llave_recogida) and (pos_p.distance_to(Vector3(mesa_llave_pos.x, 0.0, mesa_llave_pos.z)) <= 1.85)

	if not investigando:
		lbl_prompt.visible = en_rango_puerta or en_rango_llave
	else:
		lbl_prompt.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E:
			if not investigando:
				if en_rango_llave:
					_recoger_llave()
				elif en_rango_puerta:
					_investigar_puerta_cerrada()
			elif investigando and not cerrando_dialogo and panel_dialogo.visible:
				_cerrar_dialogo()

func _investigar_puerta_cerrada() -> void:
	investigando = true
	cerrando_dialogo = false
	lbl_prompt.visible = false

	if player_node and "bloqueado" in player_node:
		player_node.bloqueado = true

	lbl_dialogo.add_theme_color_override("font_color", Color(0.90, 0.92, 0.95))
	lbl_dialogo.text = "It won't budge. The steel door is locked tight, and there's a keyhole right next to the handle."
	panel_dialogo.visible = true

func _recoger_llave() -> void:
	investigando = true
	cerrando_dialogo = false
	llave_recogida = true
	lbl_prompt.visible = false

	if malla_llave_mesa:
		malla_llave_mesa.visible = false
	if lupa_llave:
		lupa_llave.visible = false

	if not player_node:
		_buscar_player()
	if player_node:
		if "bloqueado" in player_node:
			player_node.bloqueado = true
		if player_node.has_method("equipar_llave"):
			player_node.equipar_llave()

	lbl_dialogo.add_theme_color_override("font_color", Color(0.98, 0.86, 0.45))
	lbl_dialogo.text = "You picked up the Rusty Key."
	panel_dialogo.visible = true

func _cerrar_dialogo() -> void:
	cerrando_dialogo = true
	panel_dialogo.visible = false

	if player_node and "bloqueado" in player_node:
		player_node.bloqueado = false

	investigando = false
	cerrando_dialogo = false

func _abrir_puerta_automaticamente() -> void:
	abriendo_puerta = true
	puerta_abierta = true
	lbl_prompt.visible = false

	if lupa_puerta:
		lupa_puerta.visible = false

	if not player_node:
		_buscar_player()
	if player_node and player_node.has_method("consumir_llave"):
		player_node.consumir_llave()

	var tween := create_tween()
	tween.tween_property(pivote_puerta, "rotation_degrees:y", 95.0, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	lbl_dialogo.add_theme_color_override("font_color", Color(0.98, 0.86, 0.45))
	lbl_dialogo.text = "You used the Rusty Key. The steel door unlocked."
	panel_dialogo.visible = true
	await get_tree().create_timer(2.0).timeout
	if not investigando:
		panel_dialogo.visible = false

	abriendo_puerta = false

func _buscar_player() -> void:
	var raiz := get_tree().current_scene
	if raiz:
		player_body = raiz.find_child("PlayerBody", true, false)
		if player_body:
			player_node = player_body.get_parent()

func _crear_bloque_estatico(tamano: Vector3, pos: Vector3, mat: StandardMaterial3D) -> StaticBody3D:
	return _crear_bloque_estatico_en(self, tamano, pos, mat)

func _crear_bloque_estatico_en(padre: Node, tamano: Vector3, pos: Vector3, mat: StandardMaterial3D) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.position = pos
	padre.add_child(sb)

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

func _mat_metal(color: Color, metalico: float, rugosidad: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metalico
	m.roughness = rugosidad
	return m
