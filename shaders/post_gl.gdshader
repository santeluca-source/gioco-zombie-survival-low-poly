shader_type canvas_item;
render_mode unshaded;
// Versione per OpenGL: non rilegge lo schermo, si limita a coprirlo (niente ondeggiamento né desaturazione).
uniform float hurt; uniform float panic; uniform float sick; uniform float sat = 1.0; uniform float scope;
void over(inout vec4 b, vec3 c, float a){ float o = a + b.a * (1.0 - a); b = vec4(o > 0.0 ? (c * a + b.rgb * b.a * (1.0 - a)) / o : c, o); }
void fragment(){
	vec2 q = SCREEN_UV - 0.5; float vg = dot(q, q);
	vec4 b = vec4(0.0, 0.0, 0.0, clamp(vg * (0.45 + panic * 0.9), 0.0, 1.0));
	over(b, vec3(0.30, 0.36, 0.12), sick * (0.12 + 0.08 * sin(TIME * 2.0)));
	over(b, vec3(0.45, 0.02, 0.01), clamp(hurt * smoothstep(0.08, 0.5, vg), 0.0, 1.0));
	over(b, vec3(0.35), (1.0 - sat) * 0.4);
	if (scope > 0.5) {
		float asp = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x; vec2 s = q * vec2(asp, 1.0); float d = length(s);
		over(b, vec3(0.01), smoothstep(0.38, 0.41, d));
		over(b, vec3(0.02), clamp((step(abs(s.x), 0.0010) + step(abs(s.y), 0.0010)) * step(d, 0.4) * step(0.012, d), 0.0, 1.0));
		over(b, vec3(0.9, 0.1, 0.05), step(d, 0.0026));
	}
	COLOR = b;
}
