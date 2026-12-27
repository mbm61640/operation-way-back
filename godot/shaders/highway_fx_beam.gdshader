shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;

// OPERATION: WAY-BACK! — 3D Volumetric Beams, Police Spotlight Cones & Sonic Finger-Snap Shockwaves
// Renders glowing, animated 3D energy pulses, searchlight cones, and counter-reflect shock-rings in 3D space!

uniform vec4 beam_color : source_color = vec4(0.36, 0.95, 1.0, 0.65);
uniform float energy : hint_range(0.0, 6.0) = 1.6;
uniform float pulse_speed : hint_range(0.0, 30.0) = 10.0;
uniform int effect_kind = 0; // 0 = spotlight/grapple cone, 1 = expanding sonic shockwave ring

void fragment() {
	float alpha = beam_color.a;
	vec3 rgb = beam_color.rgb * energy;

	if (effect_kind == 1) {
		// Expanding 3D Sonic Shockwave Ring (UV centered on quad [0..1])
		vec2 p = UV * 2.0 - vec2(1.0);
		float r = length(p);
		float outer_ring = smoothstep(0.62, 0.86, r) * (1.0 - smoothstep(0.88, 1.0, r));
		float inner_ring = smoothstep(0.32, 0.48, r) * (1.0 - smoothstep(0.50, 0.62, r)) * 0.55;
		float core_glow = (1.0 - smoothstep(0.0, 0.85, r)) * 0.22;
		float wave = 0.85 + 0.15 * sin(TIME * pulse_speed + atan(p.y, p.x) * 6.0);
		alpha *= clamp((outer_ring + inner_ring + core_glow) * wave, 0.0, 1.0);
		rgb = mix(rgb, vec3(1.0, 0.98, 0.88) * energy, outer_ring * 0.55);
	} else {
		// Volumetric 3D Searchlight / Grapple Cone
		float edge_fade = sin(clamp(UV.x, 0.0, 1.0) * 3.14159265);
		float len_fade = 1.0 - smoothstep(0.75, 1.0, UV.y);
		float scan = 0.82 + 0.18 * sin(UV.y * 22.0 - TIME * pulse_speed);
		alpha *= pow(max(edge_fade, 0.0), 1.35) * len_fade * scan;
	}

	ALBEDO = rgb;
	ALPHA = clamp(alpha, 0.0, 1.0);
}
