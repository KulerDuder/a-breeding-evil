extends Node

var progreso: float = 0.0
var objetivo: float = 0.0
var velocidad_transicion: float = 3.6
var punto_mirada: Vector3 = Vector3.ZERO
var mirando_objetivo: bool = false

signal levantado_completo

func bajar(objetivo_pos: Vector3 = Vector3.ZERO) -> void:
	punto_mirada = objetivo_pos
	mirando_objetivo = objetivo_pos != Vector3.ZERO
	objetivo = 1.0

func subir() -> void:
	objetivo = 0.0
	while progreso > 0.02:
		await get_tree().process_frame
	progreso = 0.0
	mirando_objetivo = false
	emit_signal("levantado_completo")

func procesar(p: Node3D, delta: float) -> void:
	progreso = move_toward(progreso, objetivo, delta * velocidad_transicion)
	var t: float = smoothstep(0.0, 1.0, progreso)

	# Descenso de la pelvis hacia el suelo
	p.pivote_visual.position.y = lerp(0.0, -0.34, t)

	# Pierna izquierda adelantada
	p.cadera_izq.rotation.x = lerp(0.0, deg_to_rad(82.0), t)
	p.rodilla_izq.rotation.x = lerp(0.0, deg_to_rad(-86.0), t)

	# Pierna derecha con la rodilla en el suelo
	p.cadera_der.rotation.x = lerp(0.0, deg_to_rad(-14.0), t)
	p.rodilla_der.rotation.x = lerp(0.0, deg_to_rad(-88.0), t)

	# Inclinación del torso hacia adelante
	p.torso.rotation.x = lerp(0.0, deg_to_rad(24.0), t)

	# Orientación de la cabeza hacia el bicho en el suelo mientras está arrodillado
	if mirando_objetivo:
		var dir_local: Vector3 = p.pivote_visual.to_local(punto_mirada) - p.cabeza.position
		if dir_local.length() > 0.01:
			var yaw_objetivo: float = clamp(atan2(-dir_local.x, -dir_local.z), deg_to_rad(-55.0), deg_to_rad(55.0))
			var dist_xz: float = Vector2(dir_local.x, dir_local.z).length()
			# En Godot, mirando hacia -Z, rotar en X negativo inclina la cabeza hacia abajo
			var pitch_objetivo: float = clamp(atan2(dir_local.y, dist_xz), deg_to_rad(-52.0), deg_to_rad(10.0))

			p.cabeza.rotation.y = lerp(0.0, yaw_objetivo, t)
			p.cabeza.rotation.x = lerp(0.0, pitch_objetivo, t)
	else:
		p.cabeza.rotation.y = lerp(p.cabeza.rotation.y, 0.0, t)
		p.cabeza.rotation.x = lerp(p.cabeza.rotation.x, 0.0, t)

	# Brazos
	p.hombro_der.rotation.x = lerp(0.0, deg_to_rad(46.0), t)
	p.hombro_der.rotation.z = lerp(0.0, deg_to_rad(-8.0), t)
	p.hombro_izq.rotation.x = lerp(0.0, deg_to_rad(32.0), t)
	p.hombro_izq.rotation.z = lerp(0.0, deg_to_rad(10.0), t)
