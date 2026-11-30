extends Node

var tiempo: float = 0.0

func procesar(p: Node3D, delta: float, avance: float) -> void:
	var freq: float = 5.5 if avance >= 0.0 else 4.2
	tiempo += delta * freq
	var onda: float = sin(tiempo)

	var amplitud_pierna: float = 0.42 if avance >= 0.0 else 0.26
	var amplitud_brazo: float = 0.28

	p.cadera_izq.rotation.x = onda * amplitud_pierna
	p.cadera_der.rotation.x = -onda * amplitud_pierna

	p.rodilla_izq.rotation.x = -max(0.0, onda) * 0.48
	p.rodilla_der.rotation.x = -max(0.0, -onda) * 0.48

	# Brazo izquierdo balancea normal
	p.hombro_izq.rotation.x = -onda * amplitud_brazo
	p.hombro_izq.rotation.z = deg_to_rad(3.0)

	# Brazo derecho: si tiene linterna, se mantiene apuntando adelante con sutil vaivén de paso
	if "tiene_linterna" in p and p.tiene_linterna:
		p.hombro_der.rotation.x = lerp(p.hombro_der.rotation.x, deg_to_rad(80.0) + onda * 0.05, delta * 10.0)
		p.hombro_der.rotation.z = lerp(p.hombro_der.rotation.z, deg_to_rad(-4.0), delta * 8.0)
	else:
		p.hombro_der.rotation.x = onda * amplitud_brazo
		p.hombro_der.rotation.z = deg_to_rad(-3.0)

	p.pivote_visual.position.y = abs(cos(tiempo)) * 0.035
	p.torso.rotation.z = onda * 0.04
	p.torso.rotation.x = deg_to_rad(4.0) if avance > 0.0 else deg_to_rad(-2.0)
	p.cabeza.rotation.x = lerp(p.cabeza.rotation.x, 0.0, delta * 8.0)
