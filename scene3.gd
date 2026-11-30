extends Node3D

var player_body: Node3D
var cambiando_escena: bool = false

func _ready() -> void:
	_construir_camino_curvo_empinado()
	_construir_fabrica_lejana()

func _construir_camino_curvo_empinado() -> void:
	var mat_asfalto := _mat(Color(0.15, 0.15, 0.17))
	var mat_borde := _mat(Color(0.24, 0.22, 0.20))
	var mat_colina := _mat(Color(0.08, 0.11, 0.08))
	var mat_poste := _mat(Color(0.20, 0.14, 0.09))

	_crear_bloque_estatico(Vector3(46.0, 0.5, 48.0), Vector3(0.0, -0.35, -6.0), mat_colina)

	var num_tramos: int = 28
	var z_inicio: float = 12.0
	var largo_total: float = 28.0
	var altura_total: float = 6.2

	for i in range(num_tramos):
		var t0: float = float(i) / float(num_tramos)
		var t1: float = float(i + 1) / float(num_tramos)

		var p0 := _punto_curva(t0, z_inicio, largo_total, altura_total)
		var p1 := _punto_curva(t1, z_inicio, largo_total, altura_total)
		var pm := (p0 + p1) * 0.5

		var dir := (p1 - p0).normalized()
		var dist_seg := p0.distance_to(p1) + 0.35

		var tramo := _crear_bloque_estatico(Vector3(3.6, 0.4, dist_seg), pm - Vector3(0.0, 0.2, 0.0), mat_asfalto)
		tramo.look_at(tramo.global_position + dir, Vector3.UP)

		var altura_relleno: float = pm.y + 0.5
		var relleno := _crear_mesh_caja(Vector3(4.6, altura_relleno, dist_seg * 1.1), Vector3(pm.x, altura_relleno * 0.5 - 0.3, pm.z), mat_colina)
		relleno.rotation.y = tramo.rotation.y
		add_child(relleno)

		var lateral := dir.cross(Vector3.UP).normalized()
		var pos_izq := pm - lateral * 1.95
		var pos_der := pm + lateral * 1.95

		var bordillo_izq := _crear_bloque_estatico(Vector3(0.28, 0.35, dist_seg), pos_izq + Vector3(0.0, 0.12, 0.0), mat_borde)
		bordillo_izq.rotation = tramo.rotation
		var bordillo_der := _crear_bloque_estatico(Vector3(0.28, 0.35, dist_seg), pos_der + Vector3(0.0, 0.12, 0.0), mat_borde)
		bordillo_der.rotation = tramo.rotation

		_crear_pared_invisible(Vector3(0.4, 2.5, dist_seg), pos_izq + Vector3(0.0, 1.2, 0.0), tramo.rotation)
		_crear_pared_invisible(Vector3(0.4, 2.5, dist_seg), pos_der + Vector3(0.0, 1.2, 0.0), tramo.rotation)

		if i % 3 == 0:
			_crear_mesh_caja(Vector3(0.14, 0.85, 0.14), pos_izq + Vector3(0.0, 0.42, 0.0), mat_poste)
			_crear_mesh_caja(Vector3(0.14, 0.85, 0.14), pos_der + Vector3(0.0, 0.42, 0.0), mat_poste)

	# Explanada superior al final de la cuesta
	var final_p := _punto_curva(1.0, z_inicio, largo_total, altura_total)
	_crear_bloque_estatico(Vector3(6.5, 0.4, 5.5), final_p + Vector3(0.0, -0.2, -2.2), mat_asfalto)

func _punto_curva(t: float, z_inicio: float, largo_total: float, altura_total: float) -> Vector3:
	var x: float = sin(t * PI * 1.15) * 3.4 + t * 1.8
	var y: float = pow(t, 1.15) * altura_total
	var z: float = z_inicio - t * largo_total
	return Vector3(x, y, z)

func _construir_fabrica_lejana() -> void:
	var fab := Node3D.new()
	fab.name = "FabricaLejana"
	fab.position = Vector3(2.8, 6.2, -29.0)
	add_child(fab)

	var mat_hormigon := _mat(Color(0.20, 0.21, 0.24))
	var mat_metal_oscuro := _mat(Color(0.12, 0.13, 0.16))
	var mat_ladrillo := _mat(Color(0.26, 0.15, 0.13))
	var mat_ventana_fab := _mat(Color(0.85, 0.62, 0.24), Color(0.95, 0.65, 0.20), 1.1)
	var mat_baliza_roja := _mat(Color(0.95, 0.12, 0.10), Color(1.0, 0.10, 0.08), 2.4)

	fab.add_child(_crear_mesh_caja(Vector3(28.0, 7.0, 16.0), Vector3(0.0, -3.5, 0.0), _mat(Color(0.07, 0.09, 0.08))))
	fab.add_child(_crear_mesh_caja(Vector3(14.0, 6.2, 8.5), Vector3(0.0, 3.1, 0.0), mat_hormigon))

	for k in range(-2, 3):
		var diente := _crear_mesh_caja(Vector3(2.6, 1.5, 8.6), Vector3(k * 2.7, 6.7, 0.0), mat_metal_oscuro)
		diente.rotation_degrees.z = 28.0
		fab.add_child(diente)

	fab.add_child(_crear_mesh_caja(Vector3(5.5, 4.4, 6.5), Vector3(-9.2, 2.2, 1.0), mat_ladrillo))

	for s in range(2):
		var silo := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 1.2
		cyl.bottom_radius = 1.2
		cyl.height = 7.4
		cyl.radial_segments = 10
		silo.mesh = cyl
		silo.material_override = mat_metal_oscuro
		silo.position = Vector3(8.8 + s * 2.7, 3.7, 0.5)
		fab.add_child(silo)

	var chimenea1 := _crear_chimenea(13.5, 0.75, mat_ladrillo, mat_baliza_roja)
	chimenea1.position = Vector3(-4.5, 0.0, -3.2)
	fab.add_child(chimenea1)

	var chimenea2 := _crear_chimenea(11.0, 0.65, mat_ladrillo, mat_baliza_roja)
	chimenea2.position = Vector3(4.2, 0.0, -3.5)
	fab.add_child(chimenea2)

	for col_v in range(-2, 3):
		fab.add_child(_crear_mesh_caja(Vector3(1.8, 1.1, 0.15), Vector3(col_v * 2.6, 3.8, 4.3), mat_ventana_fab))
		fab.add_child(_crear_mesh_caja(Vector3(1.8, 0.9, 0.15), Vector3(col_v * 2.6, 1.9, 4.3), mat_ventana_fab))

func _crear_chimenea(altura: float, radio: float, mat_cuerpo: StandardMaterial3D, mat_luz: StandardMaterial3D) -> Node3D:
	var nodo := Node3D.new()

	var tubo := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = radio * 0.72
	cyl.bottom_radius = radio
	cyl.height = altura
	cyl.radial_segments = 10
	tubo.mesh = cyl
	tubo.position = Vector3(0.0, altura * 0.5, 0.0)
	tubo.material_override = mat_cuerpo
	nodo.add_child(tubo)

	var baliza := _crear_mesh_caja(Vector3(0.32, 0.32, 0.32), Vector3(0.0, altura + 0.2, 0.0), mat_luz)
	nodo.add_child(baliza)

	return nodo

func _process(_delta: float) -> void:
	if not player_body:
		_buscar_player()
		return

	if cambiando_escena:
		return

	# Al llegar al tope de la cuesta (Z < -16.4), entramos a Scene4 (fachada de la fábrica)
	if player_body.global_position.z < -16.4:
		cambiando_escena = true
		var manager := get_parent()
		if manager and manager.has_method("cambiar_escena"):
			manager.cambiar_escena("scene4", Vector3(0.0, 0.1, 7.2), 0.0)
		return

	# Si baja de vuelta al principio de la cuesta, regresa a Scene2
	if player_body.global_position.z > 12.2:
		cambiando_escena = true
		var manager := get_parent()
		if manager and manager.has_method("cambiar_escena"):
			manager.cambiar_escena("scene2", Vector3(0.0, 0.1, -13.5), 180.0)

func _buscar_player() -> void:
	var raiz := get_tree().current_scene
	if raiz:
		player_body = raiz.find_child("PlayerBody", true, false)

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

func _crear_pared_invisible(tamano: Vector3, pos: Vector3, rot: Vector3) -> void:
	var sb := StaticBody3D.new()
	sb.position = pos
	sb.rotation = rot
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

func _mat(color: Color, color_emision: Color = Color.BLACK, energia: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.95
	if energia > 0.0:
		m.emission_enabled = true
		m.emission = color_emision
		m.emission_energy_multiplier = energia
	return m
