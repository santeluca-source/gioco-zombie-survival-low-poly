shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scr : hint_screen_texture, filter_linear, repeat_disable;
uniform float hurt; uniform float panic; uniform float sick; uniform float sat = 1.0; uniform float scope;
void fragment(){
	vec2 p = SCREEN_UV; p += vec2(sin(p.y * 9.0 + TIME * 2.0), cos(p.x * 8.0 + TIME * 1.7)) * 0.006 * sick;
	vec3 c = textureLod(scr, p, 0.0).rgb;
	c = mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))), c, sat);
	vec2 q = SCREEN_UV - 0.5; float vg = dot(q, q);
	c *= 1.0 - vg * (0.45 + panic * 0.9);
	c = mix(c, vec3(0.45, 0.02, 0.01), hurt * smoothstep(0.08, 0.5, vg));
	if (scope > 0.5) {
		float asp = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x; vec2 s = q * vec2(asp, 1.0); float d = length(s);
		c = mix(c, vec3(0.01), smoothstep(0.38, 0.41, d));
		float cr = (step(abs(s.x), 0.0010) + step(abs(s.y), 0.0010)) * step(d, 0.4) * step(0.012, d);
		c = mix(c, vec3(0.02), clamp(cr, 0.0, 1.0)); c = mix(c, vec3(0.9, 0.1, 0.05), step(d, 0.0026));
	}
	COLOR = vec4(c, 1.0);
}
