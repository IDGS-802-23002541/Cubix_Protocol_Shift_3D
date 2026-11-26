shader_type spatial;

uniform vec3 color : source_color = vec3(0.0, 0.9, 1.0);
uniform float intensidad = 1.5;

void fragment() {
	float bandas = smoothstep(0.8, 1.0, sin(UV.y * 12.0 - TIME * 3.0) * 0.5 + 0.5);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	float pulso = 0.85 + 0.15 * sin(TIME * 3.0);

	ALBEDO = color * 0.15;
	EMISSION = color * (0.55 + bandas * 0.25 + fres * 1.2) * intensidad * pulso;
}
