shader_type sky;
render_mode use_half_res_pass;
uniform vec3 top : source_color; uniform vec3 bot : source_color; uniform vec3 sun_c : source_color; uniform vec3 moon_c : source_color;
uniform vec3 sun_d; uniform float night; uniform float cloud;
float h(vec2 p){return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5);}
float n(vec2 p){vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);}
void sky(){
	vec3 v = EYEDIR; float y = max(0.0, v.y);
	vec3 c = mix(bot, top, smoothstep(0.0, 0.55, y));
	float a = max(0.0, dot(v, sun_d));
	c += sun_c * (smoothstep(0.9975, 0.9982, a) * 2.4 + pow(a, 24.0) * 0.22) * (1.0 - night);
	float m = dot(v, normalize(vec3(-sun_d.x, 0.55, -sun_d.z)));
	c = mix(c, moon_c * 1.4, smoothstep(0.9978, 0.9984, m) * night); c += moon_c * pow(max(0.0, m), 60.0) * 0.12 * night;
	if (night > 0.05) {
		vec2 q = vec2(atan(v.z, v.x) * 60.0, v.y * 70.0); float s = step(0.985, h(floor(q))); vec2 f = fract(q) - 0.5;
		c += s * night * smoothstep(0.22, 0.0, length(f)) * step(0.08, v.y);
	}
	vec2 cp = v.xz / (y + 0.18) * 1.6 + TIME * 0.006;
	float k = n(cp) * 0.6 + n(cp * 2.3) * 0.3 + n(cp * 5.0) * 0.1;
	k = smoothstep(0.62 - cloud * 0.35, 0.74 - cloud * 0.33, k) * smoothstep(0.02, 0.16, v.y);
	c = mix(c, mix(bot * 1.16, top * 0.6 + bot * 0.5, cloud * 0.5), k * 0.62);
	COLOR = c;
}
