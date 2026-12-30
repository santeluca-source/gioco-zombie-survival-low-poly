shader_type spatial;
render_mode unshaded;
uniform float power = 1.6;
void fragment(){ ALBEDO = pow(COLOR.rgb, vec3(2.2)) * power; }
