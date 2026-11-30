extends CanvasLayer

@export_range(0.0, 0.02) var intensidad_sangrado: float = 0.0045
@export_range(0.0, 2.0) var acumulacion_pigmento: float = 0.85
@export_range(0.0, 1.0) var grano_papel: float = 0.28
@export_range(0.0, 1.0) var brillo_humedo: float = 0.35
@export_range(0.5, 2.0) var saturacion_acuarela: float = 1.22

var rect_pantalla: ColorRect
var shader_mat: ShaderMaterial

const CODIGO_SHADER_ACUARELA := """
shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float intensidad_sangrado : hint_range(0.0, 0.02) = 0.0045;
uniform float acumulacion_pigmento : hint_range(0.0, 2.0) = 0.85;
uniform float grano_papel : hint_range(0.0, 1.0) = 0.28;
uniform float brillo_humedo : hint_range(0.0, 1.0) = 0.35;
uniform float saturacion_acuarela : hint_range(0.5, 2.0) = 1.22;

// Hash y ruido procedural rápido para papel y agua
float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);

	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));

	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float amp = 0.5;
	mat2 rot = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8));
	for (int i = 0; i < 4; i++) {
		v += amp * noise(p);
		p = rot * p * 2.05;
		amp *= 0.5;
	}
	return v;
}

float luminancia(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 texel = SCREEN_PIXEL_SIZE;
	float aspecto = texel.y / max(texel.x, 0.00001);
	vec2 uv_corr = vec2(uv.x * aspecto, uv.y);

	// 1. Movimiento muy lento del agua aún fresca + distorsión orgánica de pincelada
	float t = TIME * 0.18;
	float n1 = fbm(uv_corr * 6.5 + vec2(t, -t * 0.6));
	float n2 = fbm(uv_corr * 18.0 - vec2(t * 0.4, t * 0.8));
	vec2 flujo_agua = vec2(n1 - 0.5, n2 - 0.5) * 2.0;

	// Sangrado húmedo: mezclamos 3 muestras desplazadas por el flujo del agua
	vec2 uv_base = uv + flujo_agua * intensidad_sangrado;
	vec2 uv_sangrado1 = uv + flujo_agua * (intensidad_sangrado * 1.85) + vec2(texel.x * 1.5, 0.0);
	vec2 uv_sangrado2 = uv - flujo_agua * (intensidad_sangrado * 1.35) + vec2(0.0, texel.y * 1.5);

	vec3 col_base = texture(screen_texture, uv_base).rgb;
	vec3 col_s1 = texture(screen_texture, uv_sangrado1).rgb;
	vec3 col_s2 = texture(screen_texture, uv_sangrado2).rgb;

	// Mezcla acuosa suave
	vec3 color = mix(col_base, (col_s1 + col_s2) * 0.5, 0.42);

	// 2. Efecto "Coliflor" / Acumulación de pigmento en bordes de mancha
	float l_centro = luminancia(col_base);
	float l_der = luminancia(texture(screen_texture, uv_base + vec2(texel.x * 2.2, 0.0)).rgb);
	float l_izq = luminancia(texture(screen_texture, uv_base - vec2(texel.x * 2.2, 0.0)).rgb);
	float l_arr = luminancia(texture(screen_texture, uv_base + vec2(0.0, texel.y * 2.2)).rgb);
	float l_aba = luminancia(texture(screen_texture, uv_base - vec2(0.0, texel.y * 2.2)).rgb);

	float borde = abs(l_der - l_izq) + abs(l_arr - l_aba);
	float anillo_pigmento = smoothstep(0.03, 0.28, borde) * acumulacion_pigmento;

	// El pigmento acumulado oscurece y enriquece el color en los contornos
	color = mix(color, color * color * 1.35, clamp(anillo_pigmento, 0.0, 0.75));

	// 3. Saturación y lavado de luces (la acuarela aclara hacia el blanco/crema del papel)
	float lum = luminancia(color);
	color = mix(vec3(lum), color, saturacion_acuarela);

	// 4. Grano de papel de algodón prensado en frío
	float fibra_gruesa = fbm(uv_corr * 85.0);
	float fibra_fina = noise(uv_corr * 260.0);
	float textura_papel = mix(fibra_gruesa, fibra_fina, 0.45);

	// El papel absorbe menos pigmento en las crestas de la fibra
	float modulacion_papel = mix(1.0 - grano_papel * 0.35, 1.0 + grano_papel * 0.28, textura_papel);
	color *= modulacion_papel;

	// 5. Brillo especular de agua aún fresca en las zonas de charco (n1 alto)
	float charco_humedo = smoothstep(0.56, 0.78, n1) * smoothstep(0.45, 0.72, n2);
	float destello_agua = charco_humedo * brillo_humedo * (0.35 + lum * 0.9);
	color += vec3(0.75, 0.85, 0.95) * destello_agua * 0.28;

	// Viñeta suave de borde húmedo en el lienzo
	vec2 centro_dist = uv - 0.5;
	float vineta = 1.0 - dot(centro_dist, centro_dist) * 0.45;
	color *= clamp(vineta, 0.65, 1.0);

	COLOR = vec4(clamp(color, 0.0, 1.0), 1.0);
}
"""

func _ready() -> void:
	layer = 10 # Por debajo de los diálogos (layer 1) y del fundido (layer 100), ajustamos UI si hace falta
	_construir_capa_acuarela()

func _construir_capa_acuarela() -> void:
	var shader := Shader.new()
	shader.code = CODIGO_SHADER_ACUARELA

	shader_mat = ShaderMaterial.new()
	shader_mat.shader = shader
	_actualizar_uniforms()

	rect_pantalla = ColorRect.new()
	rect_pantalla.name = "FiltroAcuarela"
	rect_pantalla.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect_pantalla.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect_pantalla.material = shader_mat
	add_child(rect_pantalla)

func _process(_delta: float) -> void:
	if shader_mat:
		_actualizar_uniforms()

func _actualizar_uniforms() -> void:
	shader_mat.set_shader_parameter("intensidad_sangrado", intensidad_sangrado)
	shader_mat.set_shader_parameter("acumulacion_pigmento", acumulacion_pigmento)
	shader_mat.set_shader_parameter("grano_papel", grano_papel)
	shader_mat.set_shader_parameter("brillo_humedo", brillo_humedo)
	shader_mat.set_shader_parameter("saturacion_acuarela", saturacion_acuarela)
