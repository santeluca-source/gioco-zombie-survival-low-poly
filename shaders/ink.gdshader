shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform float ink = 0.86;
uniform float fog_d = 180.0;
uniform float width = 1.0;
void vertex(){ POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0); }
float lin(vec2 uv, float raw, mat4 ip){
	vec3 n = vec3(uv * 2.0 - 1.0, raw);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	n.z = raw * 2.0 - 1.0;
#endif
	vec4 v = ip * vec4(n, 1.0);
	return -v.w / v.z;
}
void fragment(){
	vec2 px = 1.0 / VIEWPORT_SIZE; vec2 o = px * width * max(1.0, VIEWPORT_SIZE.y / 1000.0);
	mat4 ip = INV_PROJECTION_MATRIX;
	float z = lin(SCREEN_UV, textureLod(depth_tex, SCREEN_UV, 0.0).x, ip), l = lin(SCREEN_UV - vec2(o.x, 0), textureLod(depth_tex, SCREEN_UV - vec2(o.x, 0), 0.0).x, ip), r = lin(SCREEN_UV + vec2(o.x, 0), textureLod(depth_tex, SCREEN_UV + vec2(o.x, 0), 0.0).x, ip), t = lin(SCREEN_UV + vec2(0, o.y), textureLod(depth_tex, SCREEN_UV + vec2(0, o.y), 0.0).x, ip), b = lin(SCREEN_UV - vec2(0, o.y), textureLod(depth_tex, SCREEN_UV - vec2(0, o.y), 0.0).x, ip);
	float dist = 1.0 / max(z, 0.0001);
	float e = (abs(l + r - 2.0 * z) + abs(t + b - 2.0 * z)) / max(z, 0.0001);
	float w = px.y * 2.2;
	float k = smoothstep(0.9 * w, 2.6 * w + 0.02 + dist * 0.0004, e);
	k *= 1.0 - smoothstep(fog_d * 0.35, fog_d * 0.9, dist);
	k *= mix(1.0, 0.3, smoothstep(12.0, 60.0, dist)); // lontano più leggero: l'erba non diventa una macchia nera
	ALBEDO = vec3(0.018, 0.012, 0.010); ALPHA = k * ink;
}
