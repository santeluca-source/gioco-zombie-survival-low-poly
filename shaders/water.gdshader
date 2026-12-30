shader_type spatial;
render_mode world_vertex_coords, cull_back;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
varying vec3 wp;
float h2(vec2 p){ return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5); }
float n2(vec2 p){ vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
float fb(vec2 p){ return n2(p) * 0.55 + n2(mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * p * 2.1 + 7.3) * 0.3 + n2(p.yx * 4.3 - 3.1) * 0.15; }
void vertex(){ VERTEX.y += sin(TIME * 0.9 + VERTEX.x * 0.12 + VERTEX.z * 0.07) * 0.10; wp = VERTEX; }
void fragment(){
	float raw = texture(depth_tex, SCREEN_UV).x;
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, raw);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ndc.z = raw * 2.0 - 1.0;
#endif
	vec4 v = INV_PROJECTION_MATRIX * vec4(ndc, 1.0); v.xyz /= v.w;
	float thick = max(0.0, VERTEX.z - v.z);
	float wv = fb(vec2(wp.x * 0.16 - TIME * 0.10, wp.z * 0.42 + TIME * 0.04)) * 2.0 - 1.0;
	vec3 deep = vec3(0.03, 0.15, 0.20), shal = vec3(0.10, 0.36, 0.38);
	vec3 c = mix(shal, deep, clamp(thick * 0.22, 0.0, 1.0));
	float foam = 1.0 - smoothstep(0.05, 0.55 + 0.2 * wv, thick);
	c = mix(c, vec3(0.8, 0.9, 0.88), max(foam * 0.8, smoothstep(0.42, 0.60, wv) * 0.4));
	ALBEDO = c; ALPHA = clamp(0.45 + thick * 0.35 + foam * 0.4, 0.0, 0.94);
	vec2 u = wp.xz * 0.9; float e = 0.12, t = TIME * 0.35;
	float a = fb(u + vec2(t, 0.0)) + fb(u * 0.63 - vec2(0.0, t)), ax = fb(u + vec2(t + e, 0.0)) + fb(u * 0.63 - vec2(-e, t)), az = fb(u + vec2(t, e)) + fb(u * 0.63 - vec2(0.0, t - e));
	float far = 1.0 / (1.0 + length(VERTEX) * 0.03);
	NORMAL = normalize((VIEW_MATRIX * vec4((a - ax) * 1.1 * far, 1.0, (a - az) * 1.1 * far, 0.0)).xyz);
	ROUGHNESS = 0.12; SPECULAR = 0.5;
}
