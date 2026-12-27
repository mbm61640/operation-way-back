shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_toon, specular_toon;

// OPERATION: WAY-BACK! — True 3D Winding California Highway & Coastal Biome Shader (Godot 4.8)
// Compatible with GL Compatibility (WebGL2 + Desktop) and Forward+.
// - UV.x encodes cross-road coordinate:
//     [-1.0 .. +1.0] = 4-lane California asphalt
//     [±1.0 .. ±1.15] = gravel shoulder / bridge deck curb
//     [<-1.15, >+1.15] = biome terrain / Pacific Ocean surf / SF Bay water / Redwood forest floor
// - UV.y encodes scrolling longitudinal distance in meters along the highway.
// - COLOR.r = guardrail/curb mask (1.0 on raised parapet/guardrail geometry, 0.0 on ground/road).
// - Receives real 3D DirectionalLight3D vehicle/chopper/landmark shadows & Police OmniLight3D strobes!

uniform float road_scroll_m = 0.0;
uniform int theme_id = 0;   // 0=malibu_coast, 1=mojave_canyon, 2=big_sur_bixby, 3=santa_cruz, 4=redwoods
uniform int bridge_mode = 0; // 0=normal highway, 1=Bixby Creek White Concrete Bridge, 2=Golden Gate Orange Bridge

uniform vec4 asphalt_dark : source_color = vec4(0.25, 0.27, 0.31, 1.0);
uniform vec4 asphalt_light : source_color = vec4(0.33, 0.35, 0.40, 1.0);
uniform vec4 line_yellow : source_color = vec4(1.0, 0.81, 0.20, 1.0);
uniform vec4 line_white : source_color = vec4(0.96, 0.95, 0.89, 1.0);

varying float v_rail_mask;
varying vec3 v_rail_col;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash12(i + vec2(0.0, 0.0)), hash12(i + vec2(1.0, 0.0)), u.x),
		mix(hash12(i + vec2(0.0, 1.0)), hash12(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

void vertex() {
	v_rail_mask = COLOR.a < 0.5 ? 1.0 : 0.0;
	v_rail_col = COLOR.rgb;
}

void fragment() {
	float u = UV.x;
	float au = abs(u);
	float dist_m = UV.y - road_scroll_m;

	vec3 col = asphalt_dark.rgb;
	float rough = 0.86;
	float spec = 0.12;
	vec3 emis = vec3(0.0);

	if (v_rail_mask > 0.5) {
		// Raised 3D bridge balustrade / coastal guardrail / concrete divider
		float post_band = step(0.18, fract(dist_m * 0.35));
		col = mix(v_rail_col * 0.78, v_rail_col, post_band);
		rough = 0.65;
		spec = 0.22;
	} else if (au <= 1.0) {
		// ---- 4-LANE CALIFORNIA HIGHWAY ASPHALT ----
		float grain = value_noise(vec2(u * 26.0, dist_m * 3.4)) * 0.55
				+ value_noise(vec2(u * 78.0, dist_m * 11.0)) * 0.45;
		float slab_seam = 1.0 - smoothstep(0.0, 0.045, abs(fract(dist_m * 0.085) - 0.5));
		col = mix(asphalt_dark.rgb, asphalt_light.rgb, clamp(grain * 0.85 + 0.12, 0.0, 1.0));
		col *= (1.0 - slab_seam * 0.20);

		// Subtle tire-wear tracks down the 4 lane centers (±0.25, ±0.73)
		float track_inner = exp(-pow((au - 0.25) * 11.0, 2.0));
		float track_outer = exp(-pow((au - 0.73) * 11.0, 2.0));
		col *= (1.0 - (track_inner + track_outer) * 0.11);

		// Double-Yellow California Center Stripes
		float dy_center = abs(au - 0.022);
		float yellow_mask = 1.0 - smoothstep(0.008, 0.014, dy_center);
		col = mix(col, line_yellow.rgb, yellow_mask);

		// Reflective Amber Centerline Botts' Dots every 4.5m
		float dot_z = abs(fract(dist_m / 4.5) - 0.5) * 4.5;
		float botts = (1.0 - smoothstep(0.06, 0.12, dot_z)) * (1.0 - smoothstep(0.008, 0.016, au));
		col = mix(col, vec3(1.0, 0.92, 0.45), botts);
		emis += vec3(0.55, 0.38, 0.05) * botts;

		// Dashed White Inner Lane Dividers at u = ±0.50 (2.4m dash every 6.0m)
		float dash_phase = fract(dist_m / 6.0);
		float dash_on = smoothstep(0.02, 0.05, dash_phase) * (1.0 - smoothstep(0.38, 0.41, dash_phase));
		float inner_lane_mask = (1.0 - smoothstep(0.008, 0.014, abs(au - 0.50))) * dash_on;
		col = mix(col, line_white.rgb, inner_lane_mask * 0.92);

		// Solid Crisp White Outer Fog Lines at u = ±0.945
		float fog_line = 1.0 - smoothstep(0.009, 0.016, abs(au - 0.945));
		col = mix(col, line_white.rgb, fog_line);

		// Crisp Comic Ink Road Edge at u = ±0.99
		float ink_edge = smoothstep(0.982, 0.995, au);
		col = mix(col, vec3(0.09, 0.07, 0.05), ink_edge * 0.85);
		rough = 0.82;
		spec = 0.16;
	} else if (au <= 1.16) {
		// ---- SHOULDER / RUMBLE STRIP / BRIDGE CURB ----
		float rumble = step(0.45, fract(dist_m * 0.65));
		if (bridge_mode == 1) {
			// Bixby Creek Bridge Art-Deco white concrete deck curb
			col = mix(vec3(0.84, 0.81, 0.75), vec3(0.94, 0.92, 0.87), rumble);
		} else if (bridge_mode == 2) {
			// Golden Gate Bridge International-Orange steel sidewalk curb
			col = mix(vec3(0.74, 0.23, 0.10), vec3(0.89, 0.32, 0.15), rumble);
		} else if (theme_id == 4) {
			// Humboldt Redwood rich bark-mulch & pine needle shoulder
			float g2 = value_noise(vec2(u * 16.0, dist_m * 2.2));
			col = mix(vec3(0.32, 0.23, 0.15), vec3(0.44, 0.32, 0.21), g2);
		} else {
			// California sandy gravel shoulder with subtle rumble indentations
			float g2 = value_noise(vec2(u * 20.0, dist_m * 2.8));
			col = mix(vec3(0.60, 0.47, 0.29), vec3(0.74, 0.59, 0.37), g2 * 0.7 + rumble * 0.3);
		}
		float outer_ink = 1.0 - smoothstep(1.145, 1.16, au);
		col = mix(vec3(0.09, 0.07, 0.05), col, outer_ink);
	} else {
		// ---- ROADSIDE BIOME APRON / PACIFIC OCEAN / SF BAY / CANYON / REDWOOD FLOOR ----
		bool is_ocean_side = (bridge_mode == 2) || (bridge_mode == 1) || ((theme_id == 0 || theme_id == 2) && u < -1.16);
		if (is_ocean_side) {
			// Sparkling Pacific Ocean / San Francisco Bay Water + Whitecap Surf!
			float shore_dist = au - 1.16;
			float wave_n = value_noise(vec2(shore_dist * 3.2 - TIME * 0.75, dist_m * 0.28 + TIME * 0.4));
			vec3 shallow_water = (bridge_mode == 2) ? vec3(0.15, 0.36, 0.48) : vec3(0.10, 0.60, 0.68);
			vec3 deep_water = (bridge_mode == 2) ? vec3(0.10, 0.26, 0.38) : vec3(0.06, 0.43, 0.56);
			vec3 water_col = mix(shallow_water, deep_water, clamp(shore_dist * 0.45 + wave_n * 0.25, 0.0, 1.0));

			// Sandy beach / rocky cliff margin right next to road on non-bridge coastal legs
			if (bridge_mode == 0) {
				float beach_w = (theme_id == 0) ? 0.42 : 0.26;
				float wave_edge = beach_w + sin(dist_m * 0.22 + TIME * 2.4) * 0.07;
				vec3 bank_col = (theme_id == 0) ? vec3(0.92, 0.80, 0.55) : vec3(0.30, 0.43, 0.32);
				float is_water = smoothstep(wave_edge - 0.04, wave_edge + 0.04, shore_dist);
				float foam_line = 1.0 - smoothstep(0.0, 0.085, abs(shore_dist - wave_edge));
				float second_foam = (1.0 - smoothstep(0.0, 0.055, abs(shore_dist - (wave_edge + 0.28 + sin(TIME * 1.8 + dist_m * 0.15) * 0.06)))) * 0.65;
				col = mix(bank_col, water_col, is_water);
				col = mix(col, vec3(0.97, 0.99, 1.0), clamp(foam_line + second_foam, 0.0, 1.0));
			} else {
				float whitecap = smoothstep(0.74, 0.86, wave_n) * 0.55;
				col = mix(water_col, vec3(0.92, 0.97, 1.0), whitecap);
			}
			// Sun shimmer glints on ocean waves
			float glint = smoothstep(0.82, 0.93, value_noise(vec2(shore_dist * 9.0 + TIME * 1.3, dist_m * 0.85 - TIME * 0.9)));
			emis += vec3(0.35, 0.48, 0.52) * glint;
			rough = 0.24;
			spec = 0.65;
		} else {
			// Land Terrain: Coastal Bluff / Mojave Desert Sandstone / Golden Salinas Hills / Humboldt Redwood Moss
			float t_noise = value_noise(vec2(u * 4.5, dist_m * 0.45)) * 0.65
					+ value_noise(vec2(u * 14.0, dist_m * 1.6)) * 0.35;
			vec3 c_a = vec3(0.76, 0.60, 0.37);
			vec3 c_b = vec3(0.85, 0.70, 0.45);
			if (theme_id == 1) {
				// Vasquez Rocks Mojave terracotta & red sandstone
				c_a = vec3(0.74, 0.46, 0.28);
				c_b = vec3(0.87, 0.60, 0.37);
			} else if (theme_id == 2) {
				// Big Sur emerald coastal cliffside
				c_a = vec3(0.21, 0.42, 0.25);
				c_b = vec3(0.32, 0.56, 0.34);
			} else if (theme_id == 3) {
				// Santa Cruz / Salinas golden rolling hills & grass
				c_a = vec3(0.72, 0.64, 0.34);
				c_b = vec3(0.45, 0.62, 0.32);
			} else if (theme_id == 4) {
				// Humboldt Redwood mossy fern & pine-bark forest floor
				c_a = vec3(0.24, 0.32, 0.19);
				c_b = vec3(0.39, 0.28, 0.19);
			}
			col = mix(c_a, c_b, clamp(t_noise, 0.0, 1.0));
			rough = 0.92;
			spec = 0.05;
		}
	}

	ALBEDO = col;
	ROUGHNESS = rough;
	SPECULAR = spec;
	EMISSION = emis;
}
