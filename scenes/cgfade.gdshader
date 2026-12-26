shader_type canvas_item;
// 人像的邊緣慢慢淡掉，跟對話框接起來
uniform float l = 0.0; uniform float r = 0.0; uniform float b = 0.0;
void fragment(){
	float a = 1.0;
	if (l > 0.001) a *= smoothstep(0.0, l, UV.x);
	if (r > 0.001) a *= smoothstep(0.0, r, 1.0 - UV.x);
	if (b > 0.001) a *= smoothstep(0.0, b, 1.0 - UV.y);
	COLOR.a *= a;
}
