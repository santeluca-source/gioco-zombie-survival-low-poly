// Luce cartoon morbida: mezzo lambert reale, mezzo a fasce. Tinta pennellata e superfici bagnate.
global uniform vec3 player_pos;
global uniform float wind;
global uniform float wet;
uniform float brush = 0.13;
uniform float sway = 0.0;
uniform float push = 0.0;
varying vec3 wp;

float h3(vec3 p){return fract(sin(dot(p, vec3(12.99, 78.23, 37.72))) * 43758.5);}
float n3(vec3 p){
	vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
void vertex(){
	if (sway > 0.0) {
		float h = max(0.0, VERTEX.y - MODEL_MATRIX[3].y);
		float s = h * sway * wind;
		VERTEX.x += sin(TIME * 1.7 + VERTEX.x * 0.35 + VERTEX.z * 0.2) * s;
		VERTEX.z += cos(TIME * 1.3 + VERTEX.z * 0.3) * s * 0.6;
		if (push > 0.0) {
			vec2 d = VERTEX.xz - player_pos.xz; float l = length(d);
			float k = (1.0 - smoothstep(0.1, 0.9, l)) * push * step(abs(VERTEX.y - player_pos.y), 1.5) * min(h * 2.0, 1.0);
			VERTEX.xz += d / max(l, 0.01) * k * 0.4; VERTEX.y -= k * h * 0.6;
		}
	}
	wp = VERTEX;
}
void fragment(){
	vec3 c = pow(COLOR.rgb, vec3(2.2));
	float br = n3(wp * vec3(2.2, 0.55, 2.2)) * 0.65 + n3(wp * vec3(0.35, 0.3, 0.35)) * 0.35;
	c *= 1.0 + (br - 0.5) * brush * 2.0;
	ALBEDO = c * mix(1.0, 0.68, wet);
	ROUGHNESS = 0.95; SPECULAR = 0.1;
#ifdef TWOSIDED
	if (!FRONT_FACING) NORMAL = -NORMAL;
#endif
}
void light(){
	float nl = dot(NORMAL, LIGHT);
	float band = smoothstep(-0.03, 0.05, nl) * 0.42 + smoothstep(0.32, 0.40, nl) * 0.30 + smoothstep(0.70, 0.76, nl) * 0.20;
	float d = mix(band, max(nl, 0.0), 0.45);
	DIFFUSE_LIGHT += d * ATTENUATION * LIGHT_COLOR / PI;
	vec3 hv = normalize(LIGHT + VIEW);
	SPECULAR_LIGHT += pow(max(dot(NORMAL, hv), 0.0), 90.0) * wet * 0.10 * ATTENUATION * LIGHT_COLOR / PI * step(0.0, nl);
}
