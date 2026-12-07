shader_type canvas_item;
// Crisp white outline hugging every exposed block edge (inside the edge cell), a soft inner glow,
// and a faint halo just outside. Works for isolated chunks too.
uniform float cell_px = 36.0;
uniform float line_px = 4.0;
uniform float glow_px = 16.0;
uniform vec3 line_color : source_color = vec3(0.88, 1.0, 0.94);
uniform float halo_alpha = 0.30;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec2 f = fract(UV / px);
	float nl = texture(TEXTURE, UV - vec2(px.x, 0.0)).a;
	float nr = texture(TEXTURE, UV + vec2(px.x, 0.0)).a;
	float nu = texture(TEXTURE, UV - vec2(0.0, px.y)).a;
	float nd = texture(TEXTURE, UV + vec2(0.0, px.y)).a;
	float lt = line_px / cell_px;
	float gt = glow_px / cell_px;
	if (c.a > 0.5) {
		float line = 0.0;
		float glow = 0.0;
		if (nl < 0.5) { line = max(line, step(f.x, lt)); glow = max(glow, 1.0 - smoothstep(0.0, gt, f.x)); }
		if (nr < 0.5) { line = max(line, step(1.0 - f.x, lt)); glow = max(glow, 1.0 - smoothstep(0.0, gt, 1.0 - f.x)); }
		if (nu < 0.5) { line = max(line, step(f.y, lt)); glow = max(glow, 1.0 - smoothstep(0.0, gt, f.y)); }
		if (nd < 0.5) { line = max(line, step(1.0 - f.y, lt)); glow = max(glow, 1.0 - smoothstep(0.0, gt, 1.0 - f.y)); }
		vec3 col = c.rgb + line_color * 0.35 * glow;
		col = mix(col, line_color, line);
		COLOR = vec4(min(col, vec3(1.0)), 1.0);
	} else {
		float g = 0.0;
		if (nl > 0.5) { g = max(g, 1.0 - smoothstep(0.0, gt, f.x)); }
		if (nr > 0.5) { g = max(g, 1.0 - smoothstep(0.0, gt, 1.0 - f.x)); }
		if (nu > 0.5) { g = max(g, 1.0 - smoothstep(0.0, gt, f.y)); }
		if (nd > 0.5) { g = max(g, 1.0 - smoothstep(0.0, gt, 1.0 - f.y)); }
		COLOR = vec4(line_color, g * halo_alpha);
	}
}
