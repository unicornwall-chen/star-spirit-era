shader_type canvas_item;
// 標題字：落地時閃白、平常有一道光掃過
uniform float flash = 0.0; uniform float sweep = -1.0;
void fragment(){
	vec4 c = texture(TEXTURE, UV); float d = abs(UV.x + UV.y * 0.35 - sweep);
	c.rgb = mix(c.rgb, vec3(1.0, 0.99, 0.9), clamp(flash + smoothstep(0.13, 0.0, d) * 0.6, 0.0, 1.0)); COLOR = c * COLOR.a;
	COLOR.rgb = c.rgb;
}
