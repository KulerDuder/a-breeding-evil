extends Node3D

func _ready() -> void:
	_configurar_entorno()
	_configurar_luces()

func _configurar_entorno() -> void:
	var world_env := WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	add_child(world_env)

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.06, 0.08, 0.13)

	# Luz ambiental nocturna suficiente para distinguir volúmenes low-poly
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.24, 0.30, 0.44)
	env.ambient_light_energy = 1.2

	# Niebla sutil en la distancia
	env.fog_enabled = true
	env.fog_light_color = Color(0.08, 0.11, 0.16)
	env.fog_density = 0.015

	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env

func _configurar_luces() -> void:
	# Luz de luna principal iluminando el jardín y la fachada de la casa
	var luna := DirectionalLight3D.new()
	luna.name = "LuzLuna"
	luna.light_color = Color(0.65, 0.78, 1.0)
	luna.light_energy = 1.8
	luna.shadow_enabled = true
	luna.shadow_bias = 0.03
	# Apunta desde arriba-frente-izquierda hacia la casa y el jugador
	luna.rotation_degrees = Vector3(-42.0, -145.0, 0.0)
	add_child(luna)

	# Luz secundaria de contra/relleno para separar al personaje del fondo
	var relleno := DirectionalLight3D.new()
	relleno.name = "LuzRelleno"
	relleno.light_color = Color(0.35, 0.45, 0.65)
	relleno.light_energy = 0.65
	relleno.shadow_enabled = false
	relleno.rotation_degrees = Vector3(-25.0, 35.0, 0.0)
	add_child(relleno)

	# Farol cálido en el porche de entrada
	var luz_porche := OmniLight3D.new()
	luz_porche.name = "FarolPorche"
	luz_porche.position = Vector3(0.0, 2.6, -0.4)
	luz_porche.light_color = Color(1.0, 0.80, 0.50)
	luz_porche.light_energy = 3.2
	luz_porche.omni_range = 10.0
	luz_porche.omni_attenuation = 1.1
	luz_porche.shadow_enabled = true
	add_child(luz_porche)

	# Luz en el recibidor interior de la casa
	var luz_interior := OmniLight3D.new()
	luz_interior.name = "LuzInterior"
	luz_interior.position = Vector3(0.0, 2.8, -5.5)
	luz_interior.light_color = Color(1.0, 0.75, 0.45)
	luz_interior.light_energy = 2.8
	luz_interior.omni_range = 10.0
	luz_interior.shadow_enabled = false
	add_child(luz_interior)
