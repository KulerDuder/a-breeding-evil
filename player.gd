extends Node3D

@export var velocidad_avance: float = 2.6
@export var velocidad_retroceso: float = 1.4
@export var velocidad_rotacion: float = 2.3

@export_group("Halo Ambiental del Jugador")
@export var halo_activo: bool = true
@export_range(0.0, 2.0) var halo_energia: float = 0.38
@export_range(1.0, 8.0) var halo_radio: float = 3.8
@export var halo_color: Color = Color(0.75, 0.82, 0.94)

var cuerpo: CharacterBody3D
var pivote_visual: Node3D
var torso: MeshInstance3D
var cabeza: MeshInstance3D
var hombro_izq: Node3D
var hombro_der: Node3D
var cadera_izq: Node3D
var cadera_der: Node3D
var rodilla_izq: Node3D
var rodilla_der: Node3D

var luz_halo: OmniLight3D

var linterna_pivote: Node3D
var luz_linterna: SpotLight3D
var tiene_linterna: bool = false

var llave_pivote: Node3D
var tiene_llave: bool = false

var anim_manager: Node
var bloqueado: bool = false
var gravedad: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	_construir_personaje()
	_configurar_animaciones()

func _configurar_animaciones() -> void:
	anim_manager = get_node_or_null("AnimManager")
	if not anim_manager:
		anim_manager = Node.new()
		anim_manager.name = "AnimManager"
		anim_manager.set_script(load("res://anim_manager.gd"))
		add_child(anim_manager)

	_asegurar_modulo_anim(anim_manager, "AnimIdle", "res://anim_idle.gd")
	_asegurar_modulo_anim(anim_manager, "AnimWalk", "res://anim_walk.gd")
	_asegurar_modulo_anim(anim_manager, "AnimKneel", "res://anim_kneel.gd")

	if anim_manager.has_method("inicializar"):
		anim_manager.inicializar(self)

func _asegurar_modulo_anim(padre: Node, nombre_nodo: String, ruta_script: String) -> void:
	var mod := padre.get_node_or_null(nombre_nodo)
	if not mod:
		mod = Node.new()
		mod.name = nombre_nodo
		padre.add_child(mod)
	if mod.get_script() == null and ResourceLoader.exists(ruta_script):
		mod.set_script(load(ruta_script))

func _construir_personaje() -> void:
	cuerpo = CharacterBody3D.new()
	cuerpo.name = "PlayerBody"
	cuerpo.position = Vector3(0.0, 0.1, 1.4)
	add_child(cuerpo)

	var col := CollisionShape3D.new()
	var capsula := CapsuleShape3D.new()
	capsula.radius = 0.28
	capsula.height = 1.75
	col.shape = capsula
	col.position = Vector3(0.0, 0.875, 0.0)
	cuerpo.add_child(col)

	# Halo ambiental elevado y sin brillo especular (estilo Dark Souls): ilumina el entorno sin crear puntos de luz en el cuerpo
	luz_halo = OmniLight3D.new()
	luz_halo.name = "HaloLuzPlayer"
	luz_halo.position = Vector3(0.0, 2.35, 0.0)
	luz_halo.light_color = halo_color
	luz_halo.light_energy = halo_energia
	luz_halo.light_specular = 0.0
	luz_halo.omni_range = halo_radio
	luz_halo.omni_attenuation = 1.25
	luz_halo.shadow_enabled = false
	luz_halo.visible = halo_activo
	cuerpo.add_child(luz_halo)

	pivote_visual = Node3D.new()
	pivote_visual.name = "VisualRoot"
	cuerpo.add_child(pivote_visual)

	var mat_piel := _crear_material_ps1(Color(0.84, 0.66, 0.54))
	var mat_chaqueta := _crear_material_ps1(Color(0.16, 0.24, 0.38))
	var mat_pantalon := _crear_material_ps1(Color(0.14, 0.15, 0.18))
	var mat_pelo := _crear_material_ps1(Color(0.22, 0.15, 0.10))
	var mat_botas := _crear_material_ps1(Color(0.08, 0.08, 0.09))

	# Torso y Cabeza
	torso = _crear_caja(Vector3(0.46, 0.58, 0.26), mat_chaqueta, Vector3(0.0, 1.12, 0.0))
	pivote_visual.add_child(torso)

	var cuello := _crear_caja(Vector3(0.14, 0.12, 0.14), mat_piel, Vector3(0.0, 1.44, 0.0))
	pivote_visual.add_child(cuello)

	cabeza = _crear_caja(Vector3(0.26, 0.30, 0.28), mat_piel, Vector3(0.0, 1.62, 0.0))
	pivote_visual.add_child(cabeza)

	var pelo := _crear_caja(Vector3(0.28, 0.14, 0.30), mat_pelo, Vector3(0.0, 0.11, -0.01))
	cabeza.add_child(pelo)

	# Brazo Izquierdo + Llave oxidada acoplada en la mano izquierda
	hombro_izq = Node3D.new()
	hombro_izq.position = Vector3(-0.30, 1.36, 0.0)
	pivote_visual.add_child(hombro_izq)
	hombro_izq.add_child(_crear_caja(Vector3(0.13, 0.54, 0.14), mat_chaqueta, Vector3(0.0, -0.24, 0.0)))
	hombro_izq.add_child(_crear_caja(Vector3(0.11, 0.12, 0.12), mat_piel, Vector3(0.0, -0.54, 0.0)))

	_construir_llave_en_mano()

	# Brazo Derecho + Linterna acoplada en la mano derecha
	hombro_der = Node3D.new()
	hombro_der.position = Vector3(0.30, 1.36, 0.0)
	pivote_visual.add_child(hombro_der)
	hombro_der.add_child(_crear_caja(Vector3(0.13, 0.54, 0.14), mat_chaqueta, Vector3(0.0, -0.24, 0.0)))
	hombro_der.add_child(_crear_caja(Vector3(0.11, 0.12, 0.12), mat_piel, Vector3(0.0, -0.54, 0.0)))

	_construir_linterna_en_mano()

	# Pierna Izquierda
	cadera_izq = Node3D.new()
	cadera_izq.position = Vector3(-0.13, 0.82, 0.0)
	pivote_visual.add_child(cadera_izq)
	cadera_izq.add_child(_crear_caja(Vector3(0.17, 0.36, 0.18), mat_pantalon, Vector3(0.0, -0.18, 0.0)))

	rodilla_izq = Node3D.new()
	rodilla_izq.position = Vector3(0.0, -0.36, 0.0)
	cadera_izq.add_child(rodilla_izq)
	rodilla_izq.add_child(_crear_caja(Vector3(0.16, 0.34, 0.17), mat_pantalon, Vector3(0.0, -0.17, 0.0)))
	rodilla_izq.add_child(_crear_caja(Vector3(0.18, 0.14, 0.25), mat_botas, Vector3(0.0, -0.39, -0.03)))

	# Pierna Derecha
	cadera_der = Node3D.new()
	cadera_der.position = Vector3(0.13, 0.82, 0.0)
	pivote_visual.add_child(cadera_der)
	cadera_der.add_child(_crear_caja(Vector3(0.17, 0.36, 0.18), mat_pantalon, Vector3(0.0, -0.18, 0.0)))

	rodilla_der = Node3D.new()
	rodilla_der.position = Vector3(0.0, -0.36, 0.0)
	cadera_der.add_child(rodilla_der)
	rodilla_der.add_child(_crear_caja(Vector3(0.16, 0.34, 0.17), mat_pantalon, Vector3(0.0, -0.17, 0.0)))
	rodilla_der.add_child(_crear_caja(Vector3(0.18, 0.14, 0.25), mat_botas, Vector3(0.0, -0.39, -0.03)))

func _construir_llave_en_mano() -> void:
	llave_pivote = Node3D.new()
	llave_pivote.name = "LlaveEnMano"
	llave_pivote.position = Vector3(0.0, -0.57, -0.04)
	llave_pivote.visible = false
	hombro_izq.add_child(llave_pivote)

	var mat_oxido := _crear_material_ps1(Color(0.46, 0.21, 0.10))
	mat_oxido.metallic = 0.45
	mat_oxido.roughness = 0.85

	llave_pivote.add_child(_crear_caja(Vector3(0.025, 0.075, 0.075), mat_oxido, Vector3(0.0, -0.02, 0.0)))
	llave_pivote.add_child(_crear_caja(Vector3(0.02, 0.024, 0.16), mat_oxido, Vector3(0.0, -0.04, -0.10)))
	llave_pivote.add_child(_crear_caja(Vector3(0.02, 0.035, 0.025), mat_oxido, Vector3(0.0, -0.065, -0.14)))
	llave_pivote.add_child(_crear_caja(Vector3(0.02, 0.042, 0.025), mat_oxido, Vector3(0.0, -0.068, -0.175)))

func _construir_linterna_en_mano() -> void:
	linterna_pivote = Node3D.new()
	linterna_pivote.name = "LinternaPivote"
	linterna_pivote.position = Vector3(0.0, -0.56, 0.0)
	linterna_pivote.visible = false
	hombro_der.add_child(linterna_pivote)

	var mat_cuerpo_linterna := _crear_material_ps1(Color(0.12, 0.13, 0.15))
	var mat_foco := StandardMaterial3D.new()
	mat_foco.albedo_color = Color(1.0, 0.96, 0.82)
	mat_foco.emission_enabled = true
	mat_foco.emission = Color(1.0, 0.94, 0.75)
	mat_foco.emission_energy_multiplier = 2.2

	var cuerpo_lint := _crear_caja(Vector3(0.065, 0.20, 0.065), mat_cuerpo_linterna, Vector3(0.0, -0.08, 0.0))
	linterna_pivote.add_child(cuerpo_lint)

	var cabezal := _crear_caja(Vector3(0.095, 0.06, 0.095), mat_cuerpo_linterna, Vector3(0.0, -0.19, 0.0))
	linterna_pivote.add_child(cabezal)

	var lente := _crear_caja(Vector3(0.075, 0.015, 0.075), mat_foco, Vector3(0.0, -0.222, 0.0))
	linterna_pivote.add_child(lente)

	luz_linterna = SpotLight3D.new()
	luz_linterna.name = "HazLinterna"
	luz_linterna.position = Vector3(0.0, -0.24, 0.0)
	luz_linterna.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	luz_linterna.light_color = Color(1.0, 0.95, 0.82)
	luz_linterna.light_energy = 4.8
	luz_linterna.spot_range = 16.0
	luz_linterna.spot_angle = 32.0
	luz_linterna.spot_attenuation = 1.15
	luz_linterna.shadow_enabled = true
	luz_linterna.visible = false
	linterna_pivote.add_child(luz_linterna)

func equipar_linterna() -> void:
	tiene_linterna = true
	if linterna_pivote:
		linterna_pivote.visible = true
	if luz_linterna:
		luz_linterna.visible = true

func equipar_llave() -> void:
	tiene_llave = true
	if llave_pivote:
		llave_pivote.visible = true

func consumir_llave() -> void:
	tiene_llave = false
	if llave_pivote:
		llave_pivote.visible = false

func _physics_process(delta: float) -> void:
	if not cuerpo:
		return

	if luz_halo:
		luz_halo.visible = halo_activo
		luz_halo.light_energy = halo_energia
		luz_halo.omni_range = halo_radio
		luz_halo.light_color = halo_color

	if not cuerpo.is_on_floor():
		cuerpo.velocity.y -= gravedad * delta

	var avance: float = 0.0
	var giro: float = 0.0

	if not bloqueado:
		giro = Input.get_axis("ui_right", "ui_left")
		if Input.is_key_pressed(KEY_A):
			giro = 1.0
		elif Input.is_key_pressed(KEY_D):
			giro = -1.0

		avance = Input.get_axis("ui_down", "ui_up")
		if Input.is_key_pressed(KEY_W):
			avance = 1.0
		elif Input.is_key_pressed(KEY_S):
			avance = -1.0

		cuerpo.rotate_y(giro * velocidad_rotacion * delta)

		var direccion_frente: Vector3 = -cuerpo.global_transform.basis.z
		var velocidad_actual: float = 0.0
		if avance > 0.0:
			velocidad_actual = avance * velocidad_avance
		elif avance < 0.0:
			velocidad_actual = avance * velocidad_retroceso

		cuerpo.velocity.x = direccion_frente.x * velocidad_actual
		cuerpo.velocity.z = direccion_frente.z * velocidad_actual
	else:
		cuerpo.velocity.x = 0.0
		cuerpo.velocity.z = 0.0

	cuerpo.move_and_slide()

	if anim_manager and anim_manager.has_method("actualizar"):
		anim_manager.actualizar(delta, avance, giro)

func iniciar_investigacion_suelo(objetivo_pos: Vector3) -> void:
	bloqueado = true
	var dir := objetivo_pos - cuerpo.global_position
	dir.y = 0.0
	if dir.length() > 0.01:
		cuerpo.look_at(cuerpo.global_position + dir, Vector3.UP)

	if anim_manager and anim_manager.has_method("reproducir_arrodillarse"):
		anim_manager.reproducir_arrodillarse(objetivo_pos)

func terminar_investigacion_suelo() -> void:
	if anim_manager and anim_manager.has_method("reproducir_levantarse"):
		await anim_manager.reproducir_levantarse()
	bloqueado = false

func _crear_caja(tamano: Vector3, material: StandardMaterial3D, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = tamano
	mi.mesh = box
	mi.material_override = material
	mi.position = pos
	return mi

func _crear_material_ps1(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.92
	mat.metallic = 0.0
	return mat
