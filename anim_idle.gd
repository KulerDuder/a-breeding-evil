extends Node

var tiempo: float = 0.0

func procesar(p: Node3D, delta: float) -> void:
	tiempo += delta * 2.2
	var resp: float = sin(tiempo)

	p.pivote_visual.position.y = lerp(p.pivote_visual.position.y, resp * 0.015, delta * 8.0)
	p.torso.rotation.x = lerp(p.torso.rotation.x, 0.0, delta * 8.0)
	p.torso.rotation.z = lerp(p.torso.rotation.z, 0.0, delta * 8.0)
	p.cabeza.rotation.x = lerp(p.cabeza.rotation.x, 0.0, delta * 8.0)
	p.cabeza.rotation.y = sin(tiempo * 0.5) * 0.08

	p.cadera_izq.rotation.x = lerp(p.cadera_izq.rotation.x, 0.0, delta * 8.0)
	p.cadera_der.rotation.x = lerp(p.cadera_der.rotation.x, 0.0, delta * 8.0)
	p.rodilla_izq.rotation.x = lerp(p.rodilla_izq.rotation.x, 0.0, delta * 8.0)
	p.rodilla_der.rotation.x = lerp(p.rodilla_der.rotation.x, 0.0, delta * 8.0)

	# Brazo izquierdo libre
	p.hombro_izq.rotation.x = lerp(p.hombro_izq.rotation.x, deg_to_rad(5.0) + resp * 0.03, delta * 6.0)
	p.hombro_izq.rotation.z = deg_to_rad(4.0)

	# Brazo derecho: si tiene linterna, apunta hacia adelante con leve respiración
	if "tiene_linterna" in p and p.tiene_linterna:
		p.hombro_der.rotation.x = lerp(p.hombro_der.rotation.x, deg_to_rad(82.0) + resp * 0.025, delta * 8.0)
		p.hombro_der.rotation.z = lerp(p.hombro_der.rotation.z, deg_to_rad(-4.0), delta * 8.0)
	else:
		p.hombro_der.rotation.x = lerp(p.hombro_der.rotation.x, deg_to_rad(5.0) - resp * 0.03, delta * 6.0)
		p.hombro_der.rotation.z = deg_to_rad(-4.0)
