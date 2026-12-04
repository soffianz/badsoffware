shader_type canvas_item;
// Neon outline for the asteroid: a one-cell glow halo outside the rock and a bright rim inside it.
uniform vec3 glow_color : source_color = vec3(0.75, 0.95, 1.0);
uniform float halo_strength = 0.45;
uniform float rim_boost = 0.35;

float alpha_at(sampler2D tex, vec2 uv) {
	return texture(tex, uv).a;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 px = TEXTURE_PIXEL_SIZE;
	float n = alpha_at(TEXTURE, UV + vec2(px.x, 0.0))
		+ alpha_at(TEXTURE, UV - vec2(px.x, 0.0))
		+ alpha_at(TEXTURE, UV + vec2(0.0, px.y))
		+ alpha_at(TEXTURE, UV - vec2(0.0, px.y));
	if (c.a < 0.5) {
		COLOR = n > 0.5 ? vec4(glow_color, halo_strength * min(n, 2.0) * 0.5) : vec4(0.0);
	} else {
		float edge = n < 3.5 ? 1.0 : 0.0;
		COLOR = vec4(min(c.rgb + glow_color * rim_boost * edge, vec3(1.0)), 1.0);
	}
}
