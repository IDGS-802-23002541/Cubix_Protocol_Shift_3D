shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec3 color_base : source_color = vec3(0.02, 0.035, 0.07);
uniform vec3 color_linea : source_color = vec3(0.0, 0.75, 1.0);
uniform float escala = 0.4444;
uniform float grosor = 0.015;
uniform float velocidad = 16.0;
uniform float intensidad = 0.55;

varying vec3 pos_mundo;

void vertex() {
	pos_mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 c = pos_mundo.xz * escala;
	vec2 g = abs(fract(c - 0.5) - 0.5);
	float linea = 1.0 - smoothstep(grosor, grosor + 0.02, min(g.x, g.y));
	float onda = smoothstep(0.92, 0.995, sin((pos_mundo.z + TIME * velocidad) * 0.15) * 0.5 + 0.5);
	float borde = smoothstep(6.6, 7.4, abs(pos_mundo.x));

	vec3 emision = color_linea * (linea * intensidad + onda * 0.1 + borde * 0.25);
	ALBEDO = color_base;
	EMISSION = emision;
	ROUGHNESS = 0.35;
	METALLIC = 0.55;
}
