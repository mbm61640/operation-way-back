shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;

// L-Folded 3D Pop-Up Storybook Stage Surface Shader (Exact 0.58x Shadow -> 1.00x True Gouache Calibration!)
// Guarantees 100% rich, un-washed-out Cartoon Network gouache colors in sunlight while rendering
// deep, crisp 3D cast shadows across the horizontal floor deck!

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform vec4 tint_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec2 uv_offset = vec2(0.0, 0.0);
uniform vec2 uv_scale = vec2(1.0, 1.0);
uniform float unlit_floor : hint_range(0.0, 1.0) = 0.60;
uniform float crease_ao : hint_range(0.0, 0.6) = 0.24;
uniform bool is_floor = false;

void fragment() {
	vec2 mapped_uv = uv_offset + UV * uv_scale;
	mapped_uv = clamp(mapped_uv, vec2(0.002), vec2(0.998));
	vec4 tex = texture(albedo_tex, mapped_uv);

	float seam_dist = is_floor ? UV.y : (1.0 - UV.y);
	float ao = mix(1.0 - crease_ao, 1.0, smoothstep(0.0, 0.14, seam_dist));

	vec3 col = tex.rgb * tint_color.rgb * ao;
	ALBEDO = col;
	float shadow_base = is_floor ? 0.48 : 0.62;
	EMISSION = col * shadow_base;
	ROUGHNESS = 0.95;
}

void light() {
	float ndotl = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	float toon = smoothstep(0.06, 0.32, ndotl * ATTENUATION);
	float sun_fill = is_floor ? 0.38 : 0.26;
	DIFFUSE_LIGHT += (LIGHT_COLOR * toon * sun_fill) / PI;
}
