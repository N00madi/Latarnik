shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;

// Lit stylized water: Perlin/fBm displacement + optional gentle swell.
uniform vec3 water_color : source_color = vec3(0.04, 0.14, 0.24);
uniform float wave_amp : hint_range(0.0, 1.0) = 0.28;
uniform float swell_amp : hint_range(0.0, 1.0) = 0.05;
uniform float swell_freq : hint_range(0.0, 5.0) = 0.4;
uniform float swell_speed : hint_range(0.0, 3.0) = 0.4;
uniform float noise_amp : hint_range(0.0, 1.0) = 0.35;
uniform float noise_scale : hint_range(0.005, 0.5) = 0.05;
uniform float noise_speed : hint_range(0.0, 5.0) = 0.8;
uniform int noise_octaves : hint_range(1, 5) = 3;
uniform float noise_roughness : hint_range(0.2, 0.9) = 0.55;
uniform float specular_strength : hint_range(0.0, 2.0) = 0.9;
uniform float roughness_base : hint_range(0.0, 1.0) = 0.18;
uniform float fresnel_power : hint_range(0.5, 8.0) = 3.0;
uniform float fresnel_strength : hint_range(0.0, 2.0) = 0.35;

float hash3(vec3 p) {
	return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453);
}

float noise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);

	float n000 = hash3(i + vec3(0.0, 0.0, 0.0));
	float n100 = hash3(i + vec3(1.0, 0.0, 0.0));
	float n010 = hash3(i + vec3(0.0, 1.0, 0.0));
	float n110 = hash3(i + vec3(1.0, 1.0, 0.0));
	float n001 = hash3(i + vec3(0.0, 0.0, 1.0));
	float n101 = hash3(i + vec3(1.0, 0.0, 1.0));
	float n011 = hash3(i + vec3(0.0, 1.0, 1.0));
	float n111 = hash3(i + vec3(1.0, 1.0, 1.0));

	float nx00 = mix(n000, n100, f.x);
	float nx10 = mix(n010, n110, f.x);
	float nx01 = mix(n001, n101, f.x);
	float nx11 = mix(n011, n111, f.x);
	float nxy0 = mix(nx00, nx10, f.y);
	float nxy1 = mix(nx01, nx11, f.y);
	return mix(nxy0, nxy1, f.z) * 2.0 - 1.0;
}

float fbm(vec3 p, int octaves, float roughness) {
	float amp = 0.5;
	float freq = 1.0;
	float sum = 0.0;
	for (int i = 0; i < 5; i++) {
		if (i >= octaves) break;
		sum += amp * noise3(p * freq);
		freq *= 2.0;
		amp *= roughness;
	}
	return sum;
}

float wave_height(vec2 p) {
	// gentle rotated swell
	float a = 0.63;
	float ca = cos(a); float sa = sin(a);
	vec2 ps = vec2(ca * p.x - sa * p.y, sa * p.x + ca * p.y);
	float swell = swell_amp * sin(ps.x * swell_freq + TIME * swell_speed);

	// isotropic fBm noise
	float n = fbm(vec3(p * noise_scale, TIME * noise_speed), noise_octaves, noise_roughness);
	return swell + n * noise_amp;
}

void vertex() {
	vec2 p = VERTEX.xz;
	float h = wave_height(p);
	VERTEX.y += h * wave_amp;
	// normal from gradient of height field
	const float eps = 0.1;
	float hx = wave_height(p + vec2(eps, 0.0));
	float hz = wave_height(p + vec2(0.0, eps));
	vec3 grad = vec3((hx - h) / eps, 1.0, (hz - h) / eps);
	NORMAL = normalize(vec3(-grad.x * wave_amp, grad.y, -grad.z * wave_amp));
}

void fragment() {
	ALBEDO = water_color;
	SPECULAR = specular_strength;
	ROUGHNESS = roughness_base;
	// simple fresnel boost for glancing angles
	float fres = pow(1.0 - dot(NORMAL, vec3(0.0, 1.0, 0.0)), fresnel_power) * fresnel_strength;
	EMISSION = water_color * fres;
}

