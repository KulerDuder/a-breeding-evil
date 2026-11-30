extends Node3D

var camara: Camera3D
var objetivo_player: Node3D

var modo: String = "fija" # "fija" o "seguir_recto"
var posicion_fija: Vector3 = Vector3(-4.8, 3.4, 11.4)
var punto_mira_fijo: Vector3 = Vector3(0.0, 1.4, 1.5)
var offset_seguimiento: Vector3 = Vector3(0.0, 1.55, 3.4)
var altura_mira_seguimiento: float = 1.25
var fov_actual: float = 52.0

func _ready() -> void:
	add_to_group("camara_juego")

	camara = Camera3D.new()
	camara.name = "GameCamera"
	camara.near = 0.1
	camara.far = 100.0
	camara.fov = fov_actual
	add_child(camara)

	call_deferred("_forzar_activa")

func _forzar_activa() -> void:
	if camara:
		camara.make_current()

func configurar_fija(pos: Vector3, mira: Vector3, fov: float = 50.0) -> void:
	modo = "fija"
	posicion_fija = pos
	punto_mira_fijo = mira
	fov_actual = clamp(fov, 20.0, 110.0)

	if camara:
		camara.fov = fov_actual
		camara.global_position = posicion_fija
		camara.look_at(punto_mira_fijo, Vector3.UP)
		camara.make_current()

func configurar_seguimiento_recto(offset: Vector3 = Vector3(0.0, 1.55, 3.4), altura_mira: float = 1.25, fov: float = 54.0) -> void:
	modo = "seguir_recto"
	offset_seguimiento = offset
	altura_mira_seguimiento = altura_mira
	fov_actual = clamp(fov, 20.0, 110.0)

	if not objetivo_player:
		_buscar_player()

	if camara:
		camara.fov = fov_actual
		camara.make_current()
		_actualizar_seguimiento(1.0, true)

func _process(delta: float) -> void:
	if not camara:
		return

	if not camara.current:
		camara.make_current()

	if modo == "seguir_recto":
		if not objetivo_player:
			_buscar_player()
			return
		_actualizar_seguimiento(delta, false)

func _actualizar_seguimiento(delta: float, inmediato: bool) -> void:
	var pos_p: Vector3 = objetivo_player.global_position
	# Mantiene X centrado en el camino (0.0) y sigue el avance en Z desde atrás
	var pos_deseada := Vector3(
		offset_seguimiento.x,
		pos_p.y + offset_seguimiento.y,
		pos_p.z + offset_seguimiento.z
	)

	if inmediato:
		camara.global_position = pos_deseada
	else:
		camara.global_position = camara.global_position.lerp(pos_deseada, clamp(delta * 8.0, 0.0, 1.0))

	# Mira siempre en línea recta hacia adelante del camino (-Z)
	var punto_mira := Vector3(
		offset_seguimiento.x,
		pos_p.y + altura_mira_seguimiento,
		pos_p.z - 12.0
	)
	camara.look_at(punto_mira, Vector3.UP)

func _buscar_player() -> void:
	var raiz := get_tree().current_scene
	if raiz:
		objetivo_player = raiz.find_child("PlayerBody", true, false)
