shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, ambient_light_disabled, specular_disabled;

// Hand-Painted 2.5D Cardboard-Gouache Diorama Cutout Shader (Exact 1/PI Lambertian Toon Calibration!)
// Preserves 100% rich Cartoon Network gouache colors in sunlight while dropping cleanly to 0.62x in 3D shadows.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform vec4 tint_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 flash_color : source_color = vec4(1.0, 0.96, 0.82, 1.0);
uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 highlight_color : source_color = vec4(1.0, 0.84, 0.24, 1.0);
uniform float highlight : hint_range(0.0, 1.0) = 0.0;
uniform float alpha_cutoff : hint_range(0.05, 0.95) = 0.42;
uniform float ambient_boost : hint_range(0.0, 1.0) = 0.62;
uniform float wind_sway : hint_range(0.0, 0.35) = 0.0;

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
	float edge_ring = 0.0;
	if (highlight > 0.01) {
		vec2 ts = vec2(1.0) / vec2(textureSize(albedo_tex, 0));
		vec2 px = ts * 4.0;
		float neighbor_a = max(
			max(texture(albedo_tex, UV + vec2(px.x, 0.0)).a, texture(albedo_tex, UV - vec2(px.x, 0.0)).a),
			max(texture(albedo_tex, UV + vec2(0.0, px.y)).a, texture(albedo_tex, UV - vec2(0.0, px.y)).a)
		);
		edge_ring = clamp(neighbor_a - tex.a, 0.0, 1.0) * highlight;
	}

	float final_a = max(tex.a, edge_ring);
	vec3 base_rgb = mix(tex.rgb * tint_color.rgb, highlight_color.rgb, edge_ring);
	vec3 shaded_rgb = mix(base_rgb, flash_color.rgb, flash);
	ALBEDO = shaded_rgb;
	float shadow_base = clamp(ambient_boost, 0.56, 0.70);
	EMISSION = shaded_rgb * shadow_base + highlight_color.rgb * (edge_ring * 0.85) + flash_color.rgb * (flash * 1.15);
	ROUGHNESS = 0.92;
	ALPHA = final_a;
	ALPHA_SCISSOR_THRESHOLD = alpha_cutoff;
}

void light() {
	float ndotl = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	float toon = smoothstep(0.08, 0.35, ndotl * ATTENUATION);
	DIFFUSE_LIGHT += (LIGHT_COLOR * toon * 0.38) / PI;
}
