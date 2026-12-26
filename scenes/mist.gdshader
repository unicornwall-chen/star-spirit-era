shader_type canvas_item;
// 大霧：主角身邊看得清楚，越遠越濃
uniform vec2 center = vec2(300.0); uniform vec2 size = vec2(720.0); uniform float r0 = 150.0;
float h(vec2 p){ return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float n(vec2 p){ vec2 i = floor(p), f = fract(p); f = f*f*(3.0-2.0*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y); }
void fragment(){
	vec2 p = UV * size; float d = distance(p, center); float R = max(size.x, size.y) * 0.6;
	float c = n(p/260.0 + vec2(TIME*0.09, 0.0))*0.65 + n(p/110.0 - vec2(TIME*0.13, TIME*0.03))*0.35;
	float a = mix(0.06, 0.95, smoothstep(r0*0.7, R, d)) + (c-0.5)*0.42*smoothstep(r0*0.4, r0*2.2, d);
	COLOR = vec4(mix(vec3(0.58,0.65,0.68), vec3(0.84,0.87,0.88), c*0.7+0.2), clamp(a, 0.0, 0.97));
}
