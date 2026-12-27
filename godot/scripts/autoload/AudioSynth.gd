extends Node

# Procedural 90s Cartoon Network Foley & Audio Synthesizer (zero external .wav dependencies!)
# Uses Godot 4 AudioStreamWAV generated cleanly in memory for zero-latency crisp playback!

const SAMPLE_RATE := 22050
var muted: bool = false
var _clips: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next_player: int = 0

func _ready() -> void:
	for i in range(14):
		var p := AudioStreamPlayer.new()
		p.volume_db = -6.0
		add_child(p)
		_players.append(p)
	_build_all_clips()

func _make_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in range(samples.size()):
		var v := int(clampf(samples[i], -1.0, 1.0) * 32767.0)
		bytes.encode_s16(i * 2, v)
	wav.data = bytes
	return wav

func _build_all_clips() -> void:
	_clips["step_wood"] = _gen_step(160.0, 0.06, 0.45)
	_clips["step_carpet"] = _gen_step(95.0, 0.055, 0.30)
	_clips["step_grass"] = _gen_step(240.0, 0.065, 0.25)
	_clips["step_concrete"] = _gen_step(320.0, 0.05, 0.42)
	_clips["step_tile"] = _gen_step(420.0, 0.045, 0.36)
	_clips["pickup"] = _gen_arpeggio([523.25, 659.25, 783.99, 1046.5], 0.055)
	_clips["door"] = _gen_door()
	_clips["rummage"] = _gen_rummage()
	_clips["craft"] = _gen_arpeggio([330.0, 440.0, 554.37, 659.25, 880.0], 0.065)
	_clips["horn_single"] = _gen_horn(0.28)
	_clips["horn_double"] = _gen_double_horn()
	_clips["blip_dad"] = _gen_blip(145.0)
	_clips["blip_mom"] = _gen_blip(340.0)
	_clips["blip_npc"] = _gen_blip(260.0)
	# Highway Shooter SFX
	_clips["finger_pew"] = _gen_laser_pew(920.0, 220.0, 0.11, 0.42)
	_clips["finger_pew2"] = _gen_laser_pew(1120.0, 180.0, 0.13, 0.46)
	_clips["soda_shot"] = _gen_boom(0.24, 175.0, 0.55)
	_clips["sniper_shot"] = _gen_sniper_crack()
	_clips["gatling_shot"] = _gen_twang()
	_clips["shield_shot"] = _gen_boom(0.18, 220.0, 0.48)
	_clips["charge_ready"] = _gen_arpeggio([659.25, 880.0, 1318.5], 0.045)
	_clips["charged_boom"] = _gen_boom(0.46, 130.0, 0.72)
	_clips["grenade_throw"] = _gen_whoosh(240.0, 620.0, 0.16, 0.34)
	_clips["grenade_boom"] = _gen_boom(0.55, 95.0, 0.78)
	_clips["hit_confirm"] = _gen_step(280.0, 0.065, 0.50)
	_clips["crit_ping"] = _gen_crit_ping()
	_clips["armor_clang"] = _gen_armor_clang()
	_clips["intercept"] = _gen_arpeggio([784.0, 1174.66], 0.04)
	_clips["duck_down"] = _gen_whoosh(520.0, 140.0, 0.14, 0.38)
	_clips["duck_up"] = _gen_whoosh(180.0, 480.0, 0.11, 0.30)
	_clips["reload_click"] = _gen_arpeggio([310.0, 440.0], 0.045)
	_clips["reload_instant"] = _gen_arpeggio([440.0, 659.25, 880.0], 0.04)
	_clips["big_warning"] = _gen_warning_siren()
	_clips["police_siren"] = _gen_police_siren()
	_clips["semi_horn"] = _gen_semi_horn()
	_clips["damage_thud"] = _gen_boom(0.32, 72.0, 0.75)
	_clips["tape_break"] = _gen_tape_rip()
	_clips["enemy_explode"] = _gen_boom(0.34, 115.0, 0.62)
	_clips["enemy_mega_explode"] = _gen_boom(0.58, 78.0, 0.76)
	_clips["empty_click"] = _gen_step(520.0, 0.035, 0.32)
	# V2 California Odyssey Weapons, Throwables & Goliath Boss SFX
	_clips["soaker_shot"] = _gen_soaker_jet()
	_clips["roman_shot"] = _gen_roman_pop()
	_clips["water_splash"] = _gen_water_splash()
	_clips["stink_cloud"] = _gen_stink_fizz()
	_clips["buzzsaw_whir"] = _gen_buzzsaw()
	_clips["boss_roar"] = _gen_boss_roar()
	_clips["victory_fanfare"] = _gen_arpeggio([523.25, 659.25, 783.99, 1046.5, 1318.5, 1567.98], 0.075)
	_clips["relic_chime"] = _gen_arpeggio([783.99, 987.77, 1174.66, 1567.98], 0.05)
	_clips["tire_blowout"] = _gen_tire_blowout()
	_clips["car_sideswipe"] = _gen_car_sideswipe()
	_clips["part_clatter"] = _gen_armor_clang()
	_clips["coin_bounce"] = _gen_arpeggio([987.77, 1318.51], 0.032)
	_clips["reflect_parry"] = _gen_arpeggio([587.33, 880.0, 1760.0], 0.038)
	_clips["sabotage"] = _gen_sabotage()

func _gen_step(base_hz: float, dur: float, gain: float) -> AudioStreamWAV:
	var n := int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var t := float(i) / SAMPLE_RATE
		var env := pow(1.0 - float(i) / n, 2.2)
		var thud := sin(TAU * base_hz * (1.0 - 0.5 * t / dur) * t) * 0.55
		var grit := (randf() * 2.0 - 1.0) * 0.45
		out[i] = (thud + grit) * env * gain
	return _make_wav(out)

func _gen_arpeggio(freqs: Array, note_dur: float) -> AudioStreamWAV:
	var per_note := int(SAMPLE_RATE * note_dur)
	var out := PackedFloat32Array()
	out.resize(per_note * freqs.size())
	for ni in range(freqs.size()):
		var f := float(freqs[ni])
		for i in range(per_note):
			var t := float(i) / SAMPLE_RATE
			var env := sin(PI * minf(1.0, float(i) / (per_note * 0.12))) * pow(1.0 - float(i) / per_note, 1.3)
			var s := (sin(TAU * f * t) * 0.65 + (1.0 if sin(TAU * f * t) > 0.0 else -1.0) * 0.20)
			out[ni * per_note + i] = s * env * 0.42
	return _make_wav(out)

func _gen_door() -> AudioStreamWAV:
	var n := int(SAMPLE_RATE * 0.22)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var t := float(i) / SAMPLE_RATE
		var env := pow(1.0 - float(i) / n, 1.4)
		var creak := sin(TAU * (180.0 + 260.0 * t) * t) * 0.35
		var latch := sin(TAU * 90.0 * t) * (1.0 if i < 900 else 0.0) * 0.6
		out[i] = (creak + latch) * env * 0.45
	return _make_wav(out)

func _gen_rummage() -> AudioStreamWAV:
	var n := int(SAMPLE_RATE * 0.16)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var t := float(i) / SAMPLE_RATE
		var env := sin(PI * float(i) / n)
		var rattle := (randf() * 2.0 - 1.0) * 0.45 + sin(TAU * (240.0 + sin(t * 70.0) * 80.0) * t) * 0.35
		out[i] = rattle * env * 0.4
	return _make_wav(out)

func _gen_horn(dur: float) -> AudioStreamWAV:
	var n := int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var t := float(i) / SAMPLE_RATE
		var attack := minf(1.0, float(i) / 400.0)
		var release := minf(1.0, float(n - i) / 900.0)
		var env := attack * release
		# Classic 1990s station wagon dual-tone F#4 + A#4 horn!
		var s := sin(TAU * 370.0 * t) * 0.4 + sin(TAU * 466.16 * t) * 0.4 + sin(TAU * 740.0 * t) * 0.15
		out[i] = clampf(s * 1.4, -0.9, 0.9) * env * 0.34
	return _make_wav(out)

func _gen_double_horn() -> AudioStreamWAV:
	var gap := int(SAMPLE_RATE * 0.08)
	var tone := int(SAMPLE_RATE * 0.18)
	var total := tone * 2 + gap
	var out := PackedFloat32Array()
	out.resize(total)
	for pass_idx in range(2):
		var start := pass_idx * (tone + gap)
		for i in range(tone):
			var t := float(i) / SAMPLE_RATE
			var env := minf(1.0, float(i) / 300.0) * minf(1.0, float(tone - i) / 600.0)
			var s := sin(TAU * 370.0 * t) * 0.4 + sin(TAU * 466.16 * t) * 0.4 + sin(TAU * 740.0 * t) * 0.15
			out[start + i] = clampf(s * 1.4, -0.9, 0.9) * env * 0.36
	return _make_wav(out)

func _gen_blip(hz: float) -> AudioStreamWAV:
	var n := int(SAMPLE_RATE * 0.075)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var t := float(i) / SAMPLE_RATE
		var env := pow(1.0 - float(i) / n, 1.5)
		out[i] = sin(TAU * (hz + 45.0 * t / 0.075) * t) * env * 0.35
	return _make_wav(out)

func _gen_laser_pew(f_start: float, f_end: float, dur: float, gain: float) -> AudioStreamWAV:
	var n := int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	for i in range(n):
		var u := float(i) / float(n)
		var hz := lerpf(f_start, f_end, pow(u, 0.55))
		phase += TAU * hz / SAMPLE_RATE
		var env := minf(1.0, float(i) / 140.0) * pow(1.0 - u, 1.45)
		var s := sin(phase) * 0.72 + (1.0 if sin(phase) > 0.0 else -1.0) * 0.22
		out[i] = s * env * gain
	return _make_wav(out)

func _gen_boom(dur: float, base_hz: float, gain: float) -> AudioStreamWAV:
	var n := int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	var lp := 0.0
	for i in range(n):
		var u := float(i) / float(n)
		var hz := base_hz * pow(1.0 - u * 0.72, 1.5)
		phase += TAU * hz / SAMPLE_RATE
		var noise := randf() * 2.0 - 1.0
		lp = lp * 0.78 + noise * 0.22
		var punch := sin(phase) * 0.65
		var env := minf(1.0, float(i) / 120.0) * pow(1.0 - u, 1.7)
		out[i] = clampf((punch + lp * 0.95) * env * gain, -0.95, 0.95)
	return _make_wav(out)

func _gen_sniper_crack() -> AudioStreamWAV:
	var dur := 0.19
	var n := int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	for i in range(n):
		var u := float(i) / float(n)
		phase += TAU * lerpf(1850.0, 240.0, pow(u, 0.4)) / SAMPLE_RATE
		var snap := (randf() * 2.0 - 1.0) * pow(1.0 - u, 4.0) * 0.85
		var body := sin(phase) * pow(1.0 - u, 1.8) * 0.55
		out[i] = clampf((snap + body) * 0.62, -0.95, 0.95)
	return _make_wav(out)

func _gen_twang() -> AudioStreamWAV:
	var dur := 0.085
	var n := int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	for i in range(n):
		var u := float(i) / float(n)
		var hz := 260.0 + sin(u * PI * 3.0) * 95.0 + (1.0 - u) * 180.0
		phase += TAU * hz / SAMPLE_RATE
		var env := pow(1.0 - u, 1.6)
		out[i] = (sin(phase) * 0.65 + (randf() * 2.0 - 1.0) * 0.22) * env * 0.42
	return _make_wav(out)

func _gen_crit_ping() -> AudioStreamWAV:
	var dur := 0.16
	var n := int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var t := float(i) / SAMPLE_RATE
		var u := float(i) / float(n)
		var env := minf(1.0, float(i) / 80.0) * pow(1.0 - u, 2.2)
		var s := sin(TAU * 1396.9 * t) * 0.55 + sin(TAU * 2093.0 * t) * 0.45
		out[i] = s * env * 0.45
	return _make_wav(out)

func _gen_armor_clang() -> AudioStreamWAV:
	var dur := 0.14
	var n := int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var t := float(i) / SAMPLE_RATE
		var u := float(i) / float(n)
		var env := pow(1.0 - u, 2.6)
		var s := sin(TAU * 540.0 * t) * 0.4 + sin(TAU * 812.0 * t) * 0.35 + sin(TAU * 1190.0 * t) * 0.25
		out[i] = s * env * 0.45
	return _make_wav(out)

func _gen_whoosh(f0: float, f1: float, dur: float, gain: float) -> AudioStreamWAV:
	var n := int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	var lp := 0.0
	for i in range(n):
		var u := float(i) / float(n)
		phase += TAU * lerpf(f0, f1, u) / SAMPLE_RATE
		lp = lp * 0.72 + (randf() * 2.0 - 1.0) * 0.28
		var env := sin(PI * u)
		out[i] = (sin(phase) * 0.45 + lp * 0.65) * env * gain
	return _make_wav(out)

func _gen_warning_siren() -> AudioStreamWAV:
	var dur := 0.42
	var n := int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	for i in range(n):
		var u := float(i) / float(n)
		var hz := 520.0 + sin(u * TAU * 3.0) * 210.0
		phase += TAU * hz / SAMPLE_RATE
		var env := minf(1.0, float(i) / 300.0) * minf(1.0, float(n - i) / 600.0)
		var sq := 1.0 if sin(phase) > 0.0 else -1.0
		out[i] = (sin(phase) * 0.55 + sq * 0.25) * env * 0.34
	return _make_wav(out)

func _gen_police_siren() -> AudioStreamWAV:
	var dur := 0.36
	var n := int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	for i in range(n):
		var u := float(i) / float(n)
		var hz := lerpf(620.0, 1080.0, absf(sin(u * PI * 2.0)))
		phase += TAU * hz / SAMPLE_RATE
		var env := sin(PI * u)
		out[i] = sin(phase) * env * 0.30
	return _make_wav(out)

func _gen_semi_horn() -> AudioStreamWAV:
	var dur := 0.45
	var n := int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var t := float(i) / SAMPLE_RATE
		var env := minf(1.0, float(i) / 500.0) * minf(1.0, float(n - i) / 900.0)
		var s := sin(TAU * 138.6 * t) * 0.45 + sin(TAU * 174.6 * t) * 0.40 + sin(TAU * 277.2 * t) * 0.20
		out[i] = clampf(s * 1.35, -0.9, 0.9) * env * 0.38
	return _make_wav(out)

func _gen_tape_rip() -> AudioStreamWAV:
	var dur := 0.24
	var n := int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var u := float(i) / float(n)
		var chop := 0.5 + 0.5 * sin(u * TAU * 18.0)
		var env := (1.0 - u * 0.7) * chop
		out[i] = (randf() * 2.0 - 1.0) * env * 0.46
	return _make_wav(out)

func _gen_soaker_jet() -> AudioStreamWAV:
	var dur: float = 0.14
	var n: int = int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase: float = 0.0
	var lp: float = 0.0
	for i in range(n):
		var u: float = float(i) / float(n)
		var hz: float = lerpf(720.0, 340.0, u)
		phase += TAU * hz / float(SAMPLE_RATE)
		var wn: float = randf() * 2.0 - 1.0
		lp = lp * 0.58 + wn * 0.42
		var env: float = minf(1.0, float(i) / 70.0) * pow(1.0 - u, 1.35)
		out[i] = clampf((sin(phase) * 0.38 + (wn - lp) * 0.75) * env * 0.52, -0.95, 0.95)
	return _make_wav(out)

func _gen_roman_pop() -> AudioStreamWAV:
	var dur: float = 0.22
	var n: int = int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase: float = 0.0
	for i in range(n):
		var u: float = float(i) / float(n)
		var whistle_hz: float = lerpf(580.0, 1680.0, pow(u, 0.75))
		phase += TAU * whistle_hz / float(SAMPLE_RATE)
		var pop_thump: float = sin(TAU * 165.0 * (1.0 - u * 0.6) * (float(i) / float(SAMPLE_RATE))) * pow(1.0 - minf(1.0, u * 3.5), 2.0)
		var whistle: float = sin(phase) * sin(PI * u) * 0.45
		var sparkle: float = (randf() * 2.0 - 1.0) * (0.35 if u > 0.45 else 0.12) * (1.0 - u)
		out[i] = clampf((pop_thump * 0.72 + whistle + sparkle) * 0.56, -0.95, 0.95)
	return _make_wav(out)

func _gen_water_splash() -> AudioStreamWAV:
	var dur: float = 0.38
	var n: int = int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var lp: float = 0.0
	for i in range(n):
		var u: float = float(i) / float(n)
		var t: float = float(i) / float(SAMPLE_RATE)
		var wn: float = randf() * 2.0 - 1.0
		lp = lp * (0.62 + u * 0.24) + wn * (0.38 - u * 0.24)
		var bubble: float = sin(TAU * (280.0 + sin(t * 65.0) * 140.0) * t) * 0.32
		var env: float = minf(1.0, float(i) / 90.0) * pow(1.0 - u, 1.3)
		out[i] = clampf((lp * 0.95 + bubble) * env * 0.68, -0.95, 0.95)
	return _make_wav(out)

func _gen_stink_fizz() -> AudioStreamWAV:
	var dur: float = 0.44
	var n: int = int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var lp: float = 0.0
	var phase: float = 0.0
	for i in range(n):
		var u: float = float(i) / float(n)
		var hz: float = 145.0 + sin(u * TAU * 9.0) * 55.0
		phase += TAU * hz / float(SAMPLE_RATE)
		lp = lp * 0.75 + (randf() * 2.0 - 1.0) * 0.25
		var env: float = sin(PI * minf(1.0, u * 1.2)) * (1.0 - u * 0.65)
		out[i] = clampf((sin(phase) * 0.42 + lp * 0.78) * env * 0.60, -0.95, 0.95)
	return _make_wav(out)

func _gen_buzzsaw() -> AudioStreamWAV:
	var dur: float = 0.28
	var n: int = int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase: float = 0.0
	for i in range(n):
		var u: float = float(i) / float(n)
		var hz: float = 215.0 + sin(u * PI) * 95.0
		phase += hz / float(SAMPLE_RATE)
		phase -= floor(phase)
		var saw: float = phase * 2.0 - 1.0
		var ring: float = sin(TAU * 980.0 * (float(i) / float(SAMPLE_RATE))) * 0.25
		var env: float = sin(PI * u)
		out[i] = clampf((saw * 0.55 + ring + (randf() * 2.0 - 1.0) * 0.18) * env * 0.44, -0.95, 0.95)
	return _make_wav(out)

func _gen_boss_roar() -> AudioStreamWAV:
	var dur: float = 0.68
	var n: int = int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(SAMPLE_RATE)
		var u: float = float(i) / float(n)
		var env: float = minf(1.0, float(i) / 450.0) * pow(1.0 - u, 0.85)
		var horn: float = sin(TAU * 82.4 * t) * 0.48 + sin(TAU * 110.0 * t) * 0.42 + sin(TAU * 164.8 * t) * 0.30
		lp = lp * 0.84 + (randf() * 2.0 - 1.0) * 0.16
		var grit: float = clampf(horn * 1.8, -0.9, 0.9) + lp * 0.45
		out[i] = clampf(grit * env * 0.55, -0.95, 0.95)
	return _make_wav(out)

func play(clip_name: String, pitch_jitter: float = 0.06, vol_offset_db: float = 0.0) -> void:
	if muted or not _clips.has(clip_name):
		return
	var p: AudioStreamPlayer = _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	p.stream = _clips[clip_name]
	p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	p.volume_db = -6.0 + vol_offset_db
	p.play()

func play_step(surface: String = "wood") -> void:
	var key := "step_" + surface
	if not _clips.has(key):
		key = "step_wood"
	play(key, 0.12, -5.0)

func play_pickup() -> void:
	play("pickup", 0.04, -2.0)

func play_door() -> void:
	play("door", 0.06, -3.0)

func play_rummage() -> void:
	play("rummage", 0.10, -3.0)

func play_craft() -> void:
	play("craft", 0.03, -2.0)

func play_horn(double_blast: bool = false) -> void:
	play("horn_double" if double_blast else "horn_single", 0.02, -4.0)

func play_voice(who: String) -> void:
	if who == "dad":
		play("blip_dad", 0.12, -4.0)
	elif who == "mom":
		play("blip_mom", 0.12, -4.0)
	else:
		play("blip_npc", 0.12, -4.0)

func play_finger_pew(level: int = 1) -> void:
	play("finger_pew2" if level >= 2 else "finger_pew", 0.08, -2.0)

func play_weapon_shot(chassis_id: String) -> void:
	match chassis_id:
		"tp_sniper", "sniper":
			play("sniper_shot", 0.05, -1.0)
		"band_gatling", "gatling":
			play("gatling_shot", 0.12, -4.0)
		"box_shotgun", "shield":
			play("shield_shot", 0.06, -1.5)
		"soaker_lance":
			play("soaker_shot", 0.07, -1.5)
		"roman_launcher":
			play("roman_shot", 0.06, -1.0)
		_:
			play("soda_shot", 0.07, -1.5)

func play_charge_ready() -> void:
	play("charge_ready", 0.02, -1.5)

func play_charged_boom(charges: int = 4) -> void:
	play("charged_boom", 0.04, clampf(float(charges - 3) * 0.6, -1.0, 2.5))

func play_grenade_throw() -> void:
	play("grenade_throw", 0.07, -2.0)

func play_grenade_boom() -> void:
	play("grenade_boom", 0.04, 1.0)

func play_hit_confirm() -> void:
	play("hit_confirm", 0.10, -4.0)

func play_crit_ping() -> void:
	play("crit_ping", 0.05, -1.5)

func play_armor_clang() -> void:
	play("armor_clang", 0.08, -2.5)

func play_intercept() -> void:
	play("intercept", 0.06, -1.5)

func play_duck(down: bool) -> void:
	play("duck_down" if down else "duck_up", 0.06, -3.0)

func play_reload(instant: bool = false) -> void:
	play("reload_instant" if instant else "reload_click", 0.05, -2.5)

func play_big_warning() -> void:
	play("big_warning", 0.02, -2.0)

func play_siren() -> void:
	play("police_siren", 0.04, -5.0)

func play_semi_horn() -> void:
	play("semi_horn", 0.03, -2.0)

func play_damage_thud() -> void:
	play("damage_thud", 0.05, 0.5)

func play_tape_break() -> void:
	play("tape_break", 0.06, -1.0)

func play_enemy_explode(mega: bool = false) -> void:
	play("enemy_mega_explode" if mega else "enemy_explode", 0.06, -1.0)

func play_empty() -> void:
	play("empty_click", 0.08, -3.0)

func play_water_splash() -> void:
	play("water_splash", 0.06, 0.5)

func play_stink_cloud() -> void:
	play("stink_cloud", 0.06, 0.5)

func play_buzzsaw() -> void:
	play("buzzsaw_whir", 0.08, -2.0)

func play_boss_roar() -> void:
	play("boss_roar", 0.03, 1.5)

func play_victory_fanfare() -> void:
	play("victory_fanfare", 0.02, 0.0)

func play_relic_chime() -> void:
	play("relic_chime", 0.03, -1.5)

func play_tire_blowout() -> void:
	play("tire_blowout", 0.08, 0.5)

func play_car_sideswipe() -> void:
	play("car_sideswipe", 0.07, 1.5)

func play_part_clatter() -> void:
	play("part_clatter", 0.14, -2.0)

func play_coin_bounce() -> void:
	play("coin_bounce", 0.10, -3.5)

func play_reflect_parry() -> void:
	play("reflect_parry", 0.05, 0.5)

func play_sabotage() -> void:
	play("sabotage", 0.06, -0.5)

func _gen_tire_blowout() -> AudioStreamWAV:
	var n := int(SAMPLE_RATE * 0.42)
	var out := PackedFloat32Array()
	out.resize(n)
	var lp := 0.0
	for i in range(n):
		var u := float(i) / float(n)
		var pop := sin(TAU * 135.0 * (1.0 - u * 0.7) * (float(i) / SAMPLE_RATE)) * pow(maxf(0.0, 1.0 - u * 4.2), 1.8) * 0.85
		var screech_hz := 980.0 + sin(u * 42.0) * 140.0 - u * 310.0
		var screech := sin(TAU * screech_hz * (float(i) / SAMPLE_RATE)) * sin(PI * minf(1.0, u * 1.3)) * 0.34
		var hiss := (randf() * 2.0 - 1.0)
		lp = lp * 0.65 + hiss * 0.35
		out[i] = clampf((pop + screech + lp * (1.0 - u) * 0.52) * 0.72, -0.95, 0.95)
	return _make_wav(out)

func _gen_car_sideswipe() -> AudioStreamWAV:
	var n := int(SAMPLE_RATE * 0.48)
	var out := PackedFloat32Array()
	out.resize(n)
	var lp := 0.0
	for i in range(n):
		var u := float(i) / float(n)
		var t := float(i) / SAMPLE_RATE
		var slam := sin(TAU * 82.0 * (1.0 - u * 0.55) * t) * pow(1.0 - u, 1.6) * 0.78
		var metal := (sin(TAU * 430.0 * t) + sin(TAU * 685.0 * t) * 0.7) * pow(1.0 - u, 2.4) * 0.32
		var noise := randf() * 2.0 - 1.0
		lp = lp * 0.70 + noise * 0.30
		out[i] = clampf((slam + metal + lp * pow(1.0 - u, 1.3) * 0.68) * 0.82, -0.96, 0.96)
	return _make_wav(out)

func _gen_sabotage() -> AudioStreamWAV:
	var n := int(SAMPLE_RATE * 0.34)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var u := float(i) / float(n)
		var t := float(i) / SAMPLE_RATE
		var ratchet := (1.0 if fmod(t * 26.0, 1.0) < 0.22 and u < 0.55 else 0.0) * sin(TAU * 640.0 * t) * 0.55
		var hiss := (randf() * 2.0 - 1.0) * (1.0 if u >= 0.45 else 0.0) * pow(1.0 - maxf(0.0, (u - 0.45) / 0.55), 1.4) * 0.48
		out[i] = clampf(ratchet + hiss, -0.9, 0.9)
	return _make_wav(out)
