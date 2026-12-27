shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

// Grounded 3D Vehicle Asphalt Contact Shadow & Dual Headlight Road-Pool Shader (Godot 4.8)
// Anchors highway duelists into the 3D asphalt with deep under-chassis AO + 4 tire contact patches
// (effect_mode == 0) and warm additive headlight road pools ahead of the front bumper (effect_mode == 1).

uniform int effect_mode = 0; // 0 = Under-chassis + 4-tire contact shadow, 1 = Dual headlight road pools
uniform vec4 tint_color : source_color = vec4(0.04, 0.03, 0.03, 0.86);
uniform float left_tire_ok = 1.0;
uniform float right_tire_ok = 1.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0; // [-1..1] across local XZ quad

	if (effect_mode == 0) {
		// Soft rounded-box under-chassis shadow + 4 darker wheel contact patches
		vec2 q = abs(p) - vec2(0.46, 0.52);
		float box_d = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0);
		float body_ao = 1.0 - smoothstep(-0.12, 0.44, box_d);

		// 4 tire contact patches near corners (±0.62, ±0.56)
		float fl = (1.0 - smoothstep(0.05, 0.28, length((p - vec2(-0.60, -0.52)) * vec2(1.4, 1.0)))) * left_tire_ok;
		float fr = (1.0 - smoothstep(0.05, 0.28, length((p - vec2( 0.60, -0.52)) * vec2(1.4, 1.0)))) * right_tire_ok;
		float rl = 1.0 - smoothstep(0.05, 0.30, length((p - vec2(-0.58,  0.50)) * vec2(1.4, 1.0)));
		float rr = 1.0 - smoothstep(0.05, 0.30, length((p - vec2( 0.58,  0.50)) * vec2(1.4, 1.0)));
		float tires = clamp(fl + fr + rl + rr, 0.0, 1.0);

		float alpha = clamp(body_ao * 0.82 + tires * 0.42, 0.0, 0.94) * tint_color.a;
		ALBEDO = tint_color.rgb;
		ALPHA = alpha;
	} else {
		// Warm dual headlight beams fanning forward across the asphalt from front bumper (UV.y: 0=farther forward, 1=bumper)
		float fwd = clamp(UV.y, 0.0, 1.0);
		float spread = mix(0.36, 0.16, fwd);
		float beam_l = exp(-pow((p.x + 0.46) / spread, 2.0));
		float beam_r = exp(-pow((p.x - 0.46) / spread, 2.0));
		float long_fade = smoothstep(0.0, 0.78, fwd) * (1.0 - smoothstep(0.86, 1.0, fwd));
		float glow = clamp((beam_l + beam_r) * long_fade, 0.0, 1.0);
		ALBEDO = tint_color.rgb * (1.2 + glow * 0.6);
		ALPHA = glow * tint_color.a;
	}
}
