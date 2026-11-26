shader_type sky;

uniform vec3 color_cenit : source_color = vec3(0.004, 0.008, 0.02);
uniform vec3 color_horizonte : source_color = vec3(0.0, 0.08, 0.15);
uniform vec3 color_bruma : source_color = vec3(0.0, 0.55, 0.8);
uniform float intensidad = 1.0;

void sky() {
	float h = clamp(EYEDIR.y, 0.0, 1.0);
	vec3 base = mix(color_horizonte, color_cenit, smoothstep(0.0, 0.7, h));
	float linea = exp(-h * 38.0);
	COLOR = base + color_bruma * linea * 0.5 * intensidad;
}
