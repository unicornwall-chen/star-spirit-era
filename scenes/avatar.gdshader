shader_type canvas_item;
// 圓形頭像：裁出臉的部分，加金色外框
uniform vec4 reg = vec4(0.2, 0.0, 0.6, 0.6);
void fragment(){
	float d = distance(UV, vec2(0.5)); vec4 t = texture(TEXTURE, reg.xy + UV * reg.zw); float w = fwidth(d);
	vec3 bg = mix(vec3(0.95,0.88,0.72), vec3(0.80,0.70,0.50), UV.y); vec3 c = mix(bg, t.rgb, t.a);
	c = mix(c, vec3(0.70,0.50,0.22), smoothstep(0.452-w, 0.452+w, d));
	COLOR = vec4(c, 1.0 - smoothstep(0.495-w, 0.495, d));
}
