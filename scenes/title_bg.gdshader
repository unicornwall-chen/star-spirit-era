shader_type canvas_item;
// 標題背景的動態。m1：R 草木搖、G 水、B 雲和山霧；m2：R 浮空城、G 小鹿尾巴、B 小鹿耳朵
uniform sampler2D m1 : filter_linear; uniform sampler2D m2 : filter_linear; uniform float t = 0.0;
float h1(vec2 p){ return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
void fragment(){
	vec2 uv = UV; vec3 a = texture(m1, uv).rgb; vec3 b = texture(m2, uv).rgb; vec2 o = vec2(0.0);
	float gust = 0.55 + 0.75 * smoothstep(-0.2, 1.0, sin(t * 0.55 - uv.x * 5.0));
	o.x += a.r * gust * (sin(t * 1.7 + uv.x * 26.0 + uv.y * 11.0) * 0.0026 + sin(t * 4.1 + uv.x * 74.0 + uv.y * 47.0) * 0.0008);
	o.y += a.r * gust * sin(t * 2.3 + uv.x * 38.0) * 0.0010;
	o.y += b.r * sin(t * 0.8) * 0.010;
	o.x += b.g * sin(t * 9.0) * 0.0035 * smoothstep(0.3, 0.6, sin(t * 0.7));
	o.y += b.b * sin(t * 24.0) * 0.0035 * smoothstep(0.93, 0.97, sin(t * 0.9 + 1.0));
	o += a.g * vec2(sin(uv.y * 210.0 + t * 1.8) * 0.0012, sin(uv.x * 90.0 + t * 1.3) * 0.0008);
	float p1 = fract(t / 26.0), p2 = fract(t / 26.0 + 0.5); vec2 v = vec2(0.045, -0.002) * a.b; float w = 1.0 - abs(2.0 * p1 - 1.0);
	vec3 c = texture(TEXTURE, uv + o - v * (p1 - 0.5)).rgb * w + texture(TEXTURE, uv + o - v * (p2 - 0.5)).rgb * (1.0 - w);
	vec2 g = uv * vec2(150.0, 190.0); vec2 id = floor(g); vec2 f = (fract(g) - 0.5) * vec2(1.0, 1.7); float h = h1(id);
	c += a.g * step(0.80, h1(id + 7.0)) * pow(max(0.0, sin(t * (0.8 + h * 1.6) + h * 60.0)), 10.0) * smoothstep(0.42, 0.05, length(f)) * vec3(1.0, 0.98, 0.86) * 0.85;
	vec2 q = uv - vec2(0.97, -0.06); q.x *= 1.778; float an = atan(q.y, -q.x); float r = length(q);
	float ray = (0.5 + 0.5 * sin(an * 34.0 + t * 0.35)) * (0.5 + 0.5 * sin(an * 19.0 - t * 0.22 + 1.3));
	c += vec3(1.0, 0.88, 0.58) * ray * 0.14 * smoothstep(0.95, 0.15, r) * smoothstep(0.15, 0.6, an);
	COLOR = vec4(c, 1.0);
}
