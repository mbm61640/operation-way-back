shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, ambient_light_disabled, specular_disabled;

// Hand-Painted Cartoon Network Gouache Cutout Shader (Godot 4.8 — Zero Fog Washout & Zero Sticker Fringe!)
// - Neutralizes chroma-key edge halos/spills into crisp #16110d Cartoon Network black ink contours.
// - Preserves 100% rich gouache colors & pitch-black ink lines at highway combat distances (fog disabled on cutouts).

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform vec4 tint_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 flash_color : source_color = vec4(1.0, 0.96, 0.82, 1.0);
uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 highlight_color : source_color = vec4(1.0, 0.84, 0.24, 1.0);
uniform float highlight : hint_range(0.0, 1.0) = 0.0;
uniform float alpha_cutoff : hint_range(0.05, 0.95) = 0.46;
uniform float ambient_boost : hint_range(0.0, 1.0) = 0.56;
uniform float wind_sway : hint_range(0.0, 0.35) = 0.0;
uniform float ink_outline_px : hint_range(0.0, 4.0) = 1.6;

void vertex() {
	if (wind_sway > 0.001) {
		vec3 world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		float h_factor = clamp(1.0 - UV.y, 0.0, 1.0);
		VERTEX.x += sin(TIME * 2.1 + world_pos.x * 0.65 + world_pos.z * 0.45) * wind_sway * h_factor * h_factor;
	}
	NORMAL = normalize(vec3(0.0, 0.38, 0.92));
}

void fragment() {
	vec4 tex = texture(albedo_tex, UV);
	vec2 ts = vec2(1.0) / max(vec2(1.0), vec2(textureSize(albedo_tex, 0)));

	// 1. Detect outer silhouette edge & eliminate any white/magenta/green die-cut sticker fringe!
	vec2 ink_off = ts * ink_outline_px;
	float min_neighbor_a = min(
		min(texture(albedo_tex, UV + vec2(ink_off.x, 0.0)).a, texture(albedo_tex, UV - vec2(ink_off.x, 0.0)).a),
		min(texture(albedo_tex, UV + vec2(0.0, ink_off.y)).a, texture(albedo_tex, UV - vec2(0.0, ink_off.y)).a)
	);
	float silhouette_rim = 1.0 - smoothstep(0.18, 0.78, min(tex.a, min_neighbor_a));

	// Neutralize any residual magenta (#FF00FF) or neon-green (#00FF00) chroma-key spill inside trapped pixels
	vec3 clean_rgb = tex.rgb;
	float magenta_spill = clamp((clean_rgb.r + clean_rgb.b) * 0.5 - clean_rgb.g - 0.16, 0.0, 1.0);
	float green_spill = clamp(clean_rgb.g - max(clean_rgb.r, clean_rgb.b) - 0.18, 0.0, 1.0);
	vec3 ink_black = vec3(0.075, 0.058, 0.045);
	if (magenta_spill > 0.08 && clean_rgb.b > 0.45 && clean_rgb.r > 0.45) {
		clean_rgb = mix(clean_rgb, ink_black, clamp(magenta_spill * 3.5, 0.0, 1.0));
	}
	if (green_spill > 0.10 && silhouette_rim > 0.25) {
		clean_rgb = mix(clean_rgb, ink_black, clamp(green_spill * 3.5, 0.0, 1.0));
	}

	// Clamp outer anti-aliased edge pixels cleanly to Cartoon Network black ink instead of pale sticker halo!
	clean_rgb = mix(clean_rgb, ink_black, silhouette_rim * 0.88);

	// 2. Optional Golden Interaction Rim Ring (Exploration Diorama Props)
	float edge_ring = 0.0;
	if (highlight > 0.01) {
		vec2 px = ts * 4.0;
		float max_neighbor_a = max(
			max(texture(albedo_tex, UV + vec2(px.x, 0.0)).a, texture(albedo_tex, UV - vec2(px.x, 0.0)).a),
			max(texture(albedo_tex, UV + vec2(0.0, px.y)).a, texture(albedo_tex, UV - vec2(0.0, px.y)).a)
		);
		edge_ring = clamp(max_neighbor_a - tex.a, 0.0, 1.0) * highlight;
	}

	float final_a = max(tex.a, edge_ring);
	vec3 base_rgb = mix(clean_rgb * tint_color.rgb, highlight_color.rgb, edge_ring);
	vec3 shaded_rgb = mix(base_rgb, flash_color.rgb, flash);
	ALBEDO = shaded_rgb;
	float shadow_base = clamp(ambient_boost, 0.0, 0.85);
	EMISSION = shaded_rgb * shadow_base + highlight_color.rgb * (edge_ring * 0.85) + flash_color.rgb * (flash * 1.10);
	ROUGHNESS = 0.94;
	ALPHA = final_a;
	ALPHA_SCISSOR_THRESHOLD = alpha_cutoff;
}

void light() {
	float ndotl = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	float toon = smoothstep(0.08, 0.35, ndotl * ATTENUATION);
	DIFFUSE_LIGHT += (LIGHT_COLOR * toon * 0.34) / PI;
}
