extends Node

var player: Node3D
var anim_idle: Node
var anim_walk: Node
var anim_kneel: Node

var estado: String = "idle" # "idle", "walk", "kneel"

func inicializar(ref_player: Node3D) -> void:
	player = ref_player
	anim_idle = get_node_or_null("AnimIdle")
	anim_walk = get_node_or_null("AnimWalk")
	anim_kneel = get_node_or_null("AnimKneel")

func actualizar(delta: float, avance: float, giro: float) -> void:
	if not player:
		return

	if estado == "kneel":
		if anim_kneel and anim_kneel.has_method("procesar"):
			anim_kneel.procesar(player, delta)
		return

	var moviendose: bool = abs(avance) > 0.05 or abs(giro) > 0.05
	if moviendose:
		estado = "walk"
		if anim_walk and anim_walk.has_method("procesar"):
			anim_walk.procesar(player, delta, avance)
	else:
		estado = "idle"
		if anim_idle and anim_idle.has_method("procesar"):
			anim_idle.procesar(player, delta)

func reproducir_arrodillarse(objetivo_mirada: Vector3 = Vector3.ZERO) -> void:
	estado = "kneel"
	if anim_kneel and anim_kneel.has_method("bajar"):
		anim_kneel.bajar(objetivo_mirada)

func reproducir_levantarse() -> void:
	if anim_kneel and anim_kneel.has_method("subir"):
		await anim_kneel.subir()
	estado = "idle"
