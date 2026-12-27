extends Node

# OPERATION: WAY-BACK! — Procedural 90s Surf-Spy Music & V8 Station-Wagon Vehicle Audio Engine
# Zero external audio files! Real-time 22050 Hz stereo AudioStreamGenerator synthesizer delivering:
# - 4 distinct 8-bar (128-step) 90s Cartoon Network / Dick Dale spy-surf & gadget-funk grooves
# - Spring-reverb twangy tremolo surf guitar, funk/walking/galloping bass, marimba, Farfisa organ & drums
# - HYPER Imagination overdrive (stereo octave synth harmony + 16th-note shaker/bass drive)
# - Smooth 1-pole ~550 Hz backseat ducking low-pass filter across music & V8 vehicle mix
# - Warm 1990s cross-plane V8 station-wagon burble, stereo tire-on-asphalt rush & ka-THUMP-thump road seams!

const MIX_RATE := 22050.0
const INV_MIX_RATE := 1.0 / MIX_RATE
const BUFFER_LEN_SEC := 0.14
const STEPS_PER_LOOP := 128 # 8 bars x 16 sixteenth-note steps
const REVERB_LEN := 1323    # ~60 ms stereo surf spring-reverb tank

# Public state
var music_muted: bool = false

# Active musical mode & dynamics
var _current_mode: String = "EXPLORE"
var _leg_index: int = 0
var _is_hyper: bool = false
var _vehicle_driving: bool = false
var _duck_target: float = 0.0

# Smooth parameter followers (sample-accurate, zero clicks!)
var _duck_smooth: float = 0.0
var _hyper_mix: float = 0.0
var _music_gain: float = 1.0
var _vehicle_gain: float = 0.0
var _bpm_current: float = 108.0
var _bpm_target: float = 108.0

# Audio output nodes
var _player: AudioStreamPlayer = null
var _generator: AudioStreamGenerator = null
var _playback: AudioStreamGeneratorPlayback = null

# Precomputed MIDI note -> Hz table
var _midi_hz: PackedFloat32Array = PackedFloat32Array()

# Sequencer clock
var _step_index: int = -1
var _step_phase: float = 1.0 # Force step 0 trigger on very first sample
var _noise_seed: int = 0x13579BDF

# Lead / Surf Guitar / Marimba voice state
var _lead_freq: float = 329.63
var _lead_target_freq: float = 329.63
var _lead_phase: float = 0.0
var _lead_env: float = 0.0
var _lead_fast_env: float = 0.0
var _lead_pick_env: float = 0.0
var _lead_decay: float = 0.9992
var _lead_pan: float = 0.0

# HYPER Octave Synth Lead harmony state
var _hyper_phase_l: float = 0.0
var _hyper_phase_r: float = 0.0
var _vib_phase: float = 0.0

# Bass voice state
var _bass_freq: float = 82.41
var _bass_phase: float = 0.0
var _bass_env: float = 0.0
var _bass_pluck_env: float = 0.0
var _bass_lp: float = 0.0

# Combo Organ / Spy-Brass 3-voice chord stab state
var _org_f0: float = 329.63
var _org_f1: float = 392.00
var _org_f2: float = 493.88
var _org_p0: float = 0.0
var _org_p1: float = 0.0
var _org_p2: float = 0.0
var _org_env: float = 0.0

# Drum kit synthesis state (Kick, Snare/Rimshot, Surf Toms, Hi-Hat/Ride/Crash)
var _kick_phase: float = 0.0
var _kick_env: float = 0.0
var _kick_pitch_env: float = 0.0

var _snare_phase: float = 0.0
var _snare_phase2: float = 0.0
var _snare_env: float = 0.0
var _snare_tone_env: float = 0.0
var _snare_is_rim: bool = true

var _tom_phase: float = 0.0
var _tom_base_hz: float = 140.0
var _tom_env: float = 0.0

var _cym_p1: float = 0.0
var _cym_p2: float = 0.0
var _hat_env: float = 0.0
var _hat_decay: float = 0.9935
var _prev_rnd: float = 0.0

# Surf Spring-Reverb circular buffer
var _rev_buf: PackedFloat32Array = PackedFloat32Array()
var _rev_idx: int = 0

# V8 Station-Wagon & Highway Road Ambience state
var _v8_phase: float = 0.0
var _v8_lfo_phase: float = 0.0
var _v8_lp: float = 0.0
var _road_lp_l: float = 0.0
var _road_lp_r: float = 0.0
var _road_hp_l: float = 0.0
var _joint_auto_timer: float = 1.45
var _joint_rear_delay: float = -1.0
var _joint_env: float = 0.0
var _joint_pitch_env: float = 0.0
var _joint_phase: float = 0.0
var _joint_base_hz: float = 96.0

# Master 1-pole backseat ducking low-pass filter state (stereo)
var _master_lp_l: float = 0.0
var _master_lp_r: float = 0.0

# ---- 8-BAR (128-STEP) GROOVE SCORE TABLES ----
# Lead encoding: >0 = fresh MIDI pluck, -1 = Dick Dale tremolo re-pick, -2 = ringing sustain, 0 = mute/rest
var _explore_lead: PackedInt32Array
var _explore_bass: PackedInt32Array
var _highway0_lead: PackedInt32Array
var _highway0_bass: PackedInt32Array
var _highway1_lead: PackedInt32Array
var _highway1_bass: PackedInt32Array
var _highway2_lead: PackedInt32Array
var _highway2_bass: PackedInt32Array

func _ready() -> void:
	_midi_hz.resize(128)
	for m in range(128):
		_midi_hz[m] = 440.0 * pow(2.0, (float(m) - 69.0) / 12.0)

	_rev_buf.resize(REVERB_LEN)
	_rev_buf.fill(0.0)

	_build_scores()

	_generator = AudioStreamGenerator.new()
	_generator.mix_rate = MIX_RATE
	_generator.buffer_length = BUFFER_LEN_SEC

	_player = AudioStreamPlayer.new()
	_player.name = "ProceduralMusicAndVehiclePlayer"
	_player.stream = _generator
	_player.volume_db = -5.5
	add_child(_player)
	_player.play()
	_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback

# ---- CLEAN PUBLIC API ----

func toggle_music() -> bool:
	music_muted = not music_muted
	return music_muted

func set_mode(mode_name: String, leg_index: int = 0, is_hyper: bool = false) -> void:
	_leg_index = clampi(leg_index, 0, 2)
	_is_hyper = is_hyper

	var resolved := mode_name.strip_edges().to_upper()
	if resolved == "HIGHWAY":
		resolved = "HIGHWAY_%d" % _leg_index
	elif resolved != "EXPLORE" and resolved != "HIGHWAY_0" and resolved != "HIGHWAY_1" and resolved != "HIGHWAY_2":
		resolved = "EXPLORE"

	var mode_changed := (resolved != _current_mode)
	_current_mode = resolved

	match _current_mode:
		"EXPLORE":
			_bpm_target = 108.0
			_vehicle_driving = false
		"HIGHWAY_0":
			_bpm_target = 136.0
			if mode_changed:
				_vehicle_driving = true
		"HIGHWAY_1":
			_bpm_target = 144.0
			if mode_changed:
				_vehicle_driving = true
		"HIGHWAY_2":
			_bpm_target = 152.0
			if mode_changed:
				_vehicle_driving = true

	if mode_changed:
		# Start cleanly at phrase boundary on distinct mode transitions while keeping filter/reverb smooth
		_step_index = -1
		_step_phase = 1.0
		_bpm_current = _bpm_target
		_joint_auto_timer = 1.25

func set_duck_muffle(duck_amount: float) -> void:
	_duck_target = clampf(duck_amount, 0.0, 1.0)

func set_vehicle_driving(driving: bool) -> void:
	_vehicle_driving = driving and _current_mode.begins_with("HIGHWAY_")

func trigger_expansion_joint() -> void:
	if not _current_mode.begins_with("HIGHWAY_") or not _vehicle_driving:
		return
	# Front wheels hit concrete highway seam right now; rear wheels hit ~108 ms later!
	_fire_joint_thump(112.0, 1.0)
	_joint_rear_delay = 0.108
	_joint_auto_timer = 1.95

func _fire_joint_thump(base_hz: float, strength: float) -> void:
	_joint_base_hz = base_hz
	_joint_env = maxf(_joint_env, strength)
	_joint_pitch_env = 1.0

# ---- SCORE DEFINITIONS ----

func _build_scores() -> void:
	# 1. EXPLORE (~108 BPM): 90s Cartoon Network backyard gadget-funk (E Dorian / A7 / C7 / B7#9)
	_explore_lead = PackedInt32Array([
		# Bar 1 (Em7)
		64, 0, 67, 0,  71, 0, 74, 71,  69, 0, 67, 0,  0, 0, 64, 67,
		# Bar 2 (Em7)
		71, 0, 75, 76, -2, 0, 74, 0,   71, 69, 67, 0, 64, 0, 0, 0,
		# Bar 3 (A7)
		69, 0, 73, 0,  76, 0, 79, 76,  73, 0, 72, 69, 0, 0, 67, 69,
		# Bar 4 (A7 -> Em)
		73, 0, 76, 0,  79, 78, 76, 0,  74, 71, 69, 67, 64, 0, 0, 0,
		# Bar 5 (Em7)
		76, 0, 74, 0,  71, 0, 67, 0,   69, 71, 0, 67,  64, 0, 0, 0,
		# Bar 6 (Em7 -> D7)
		64, 67, 71, 74, 76, 0, 79, 0,  74, 0, 72, 0,   69, 0, 0, 0,
		# Bar 7 (C7 spy)
		72, 0, 76, 0,  79, 0, 76, 0,   74, 0, 72, 0,   70, 0, 67, 0,
		# Bar 8 (B7#9 turnaround)
		71, 0, 75, 0,  78, 0, 75, 71,  72, 71, 69, 66, 64, 0, 0, 0
	])
	_explore_bass = PackedInt32Array([
		# Bar 1
		40, 0, 40, 43, 45, 0, 47, 0,   50, 0, 47, 45, 43, 0, 40, 43,
		# Bar 2
		40, 0, 40, 0,  52, 50, 47, 0,  45, 0, 43, 0,  42, 43, 45, 47,
		# Bar 3
		45, 0, 45, 48, 49, 0, 52, 0,   55, 0, 52, 49, 48, 45, 43, 0,
		# Bar 4
		45, 0, 57, 0,  55, 0, 52, 0,   50, 47, 45, 43, 40, 0, 43, 45,
		# Bar 5
		40, 0, 40, 43, 45, 0, 47, 0,   52, 0, 50, 0,  47, 45, 43, 0,
		# Bar 6
		40, 0, 47, 0,  45, 0, 43, 0,   38, 0, 38, 42, 45, 0, 50, 0,
		# Bar 7
		36, 0, 36, 40, 43, 0, 46, 0,   48, 0, 46, 0,  43, 0, 40, 0,
		# Bar 8
		35, 0, 35, 39, 42, 0, 45, 0,   47, 0, 45, 42, 43, 42, 38, 35
	])

	# 2. HIGHWAY_0 (~136 BPM): Leg 1 Desert — Dick Dale E-Phrygian Surf + Secret-Agent Spy Line
	_highway0_lead = PackedInt32Array([
		# Bar 1 (E Phrygian Dominant tremolo climb)
		52, -1, -1, 53, 56, -1, 57, -1, 59, -1, -1, 60, 59, -1, 56, -1,
		# Bar 2 (High E4 tremolo crest)
		52, -1, 56, 59, 64, -1, -1, -1, 65, -1, 64, -1, 60, 59, 57, 56,
		# Bar 3 (F -> E Spanish desert surf)
		53, -1, -1, 57, 60, -1, -1, 59, 57, -1, 56, -1, 53, -1, 52, -2,
		# Bar 4 (Spy motif Em -> Em(maj7) -> Em6)
		52, 59, 64, -2, 52, 60, 64, -2, 52, 61, 64, -2, 52, 60, 59, 56,
		# Bar 5 (Am spy escalation)
		57, -1, -1, 60, 64, -1, -1, 65, 64, -1, 60, -1, 59, -1, 57, -1,
		# Bar 6 (High A4 surf bend)
		57, -1, 60, 64, 69, -1, -1, 68, 65, -1, 64, -1, 60, 59, 57, 56,
		# Bar 7 (G -> F surf arpeggio cascade)
		55, -1, 59, 62, 67, -1, 62, 59, 53, -1, 57, 60, 65, -1, 60, 57,
		# Bar 8 (B7 spy suspense climb)
		59, -1, 63, -1, 66, -1, 69, -1, 71, -1, -1, -1, 72, 71, 68, 64
	])
	_highway0_bass = PackedInt32Array([
		# Bar 1
		40, 0, 40, 0, 44, 0, 47, 0, 48, 0, 47, 0, 44, 0, 41, 0,
		# Bar 2
		40, 0, 44, 0, 47, 0, 52, 0, 53, 0, 52, 0, 48, 0, 44, 0,
		# Bar 3
		41, 0, 41, 0, 45, 0, 48, 0, 45, 0, 44, 0, 41, 0, 40, 0,
		# Bar 4
		40, 0, 47, 0, 48, 0, 47, 0, 49, 0, 48, 0, 47, 0, 44, 0,
		# Bar 5
		45, 0, 45, 0, 48, 0, 52, 0, 53, 0, 52, 0, 48, 0, 45, 0,
		# Bar 6
		45, 0, 48, 0, 52, 0, 57, 0, 53, 0, 52, 0, 48, 0, 44, 0,
		# Bar 7
		43, 0, 43, 0, 47, 0, 50, 0, 41, 0, 41, 0, 45, 0, 48, 0,
		# Bar 8
		35, 0, 35, 0, 39, 0, 42, 0, 47, 0, 45, 0, 42, 0, 39, 0
	])

	# 3. HIGHWAY_1 (~144 BPM): Leg 2 Pacific Coast — Upbeat California Surf-Punk (A - F#m - D - Dm - E7)
	_highway1_lead = PackedInt32Array([
		# Bar 1 (A major sunny coastal hook)
		57, -1, 61, 64, 69, -1, 66, 64, 69, -1, 71, -1, 69, -2, 64, 61,
		# Bar 2 (A major high tail)
		57, -1, 61, 64, 73, -1, 71, -1, 69, -1, 66, 64, 66, 64, 61, 59,
		# Bar 3 (F#m surf-punk counter-riff)
		54, -1, 57, 61, 66, -1, 69, -1, 68, -1, 66, -1, 64, -2, 61, 57,
		# Bar 4 (F#m lift)
		54, -1, 61, 64, 66, -1, 69, 73, 71, -1, 69, 66, 64, -2, 61, 59,
		# Bar 5 (D major coastal wave crest)
		62, -1, 66, 69, 74, -1, -1, 73, 71, -1, 69, -1, 66, -2, 69, 71,
		# Bar 6 (Dm California minor-IV surf twist!)
		62, -1, 65, 69, 74, -1, -1, 72, 69, -1, 65, -1, 62, -2, 65, 69,
		# Bar 7 (A -> F#7 coastal rush)
		69, -1, 73, -1, 76, -1, 73, 69, 66, -1, 70, -1, 73, -1, 70, 66,
		# Bar 8 (Bm7 -> E7 surf-punk turnaround)
		62, 66, 69, 74, 71, -1, 69, 66, 64, -1, 68, 71, 76, -1, 74, 71
	])
	_highway1_bass = PackedInt32Array([
		# Bar 1
		45, 0, 45, 0, 49, 0, 52, 0, 45, 0, 45, 0, 52, 0, 49, 47,
		# Bar 2
		45, 0, 45, 0, 52, 0, 57, 0, 52, 0, 49, 0, 45, 0, 44, 0,
		# Bar 3
		42, 0, 42, 0, 45, 0, 49, 0, 42, 0, 42, 0, 49, 0, 45, 0,
		# Bar 4
		42, 0, 45, 0, 49, 0, 54, 0, 52, 0, 49, 0, 45, 0, 42, 44,
		# Bar 5
		38, 0, 38, 0, 42, 0, 45, 0, 50, 0, 45, 0, 42, 0, 38, 0,
		# Bar 6
		38, 0, 38, 0, 41, 0, 45, 0, 48, 0, 45, 0, 41, 0, 38, 40,
		# Bar 7
		45, 0, 45, 0, 44, 0, 44, 0, 42, 0, 42, 0, 40, 0, 42, 0,
		# Bar 8
		35, 0, 38, 0, 42, 0, 45, 0, 40, 0, 44, 0, 47, 0, 52, 47
	])

	# 4. HIGHWAY_2 (~152 BPM): Leg 3 Redwoods Climax — High-Stakes Spy-Action Overdrive (Cm - Ab - G7#9)
	_highway2_lead = PackedInt32Array([
		# Bar 1 (Cm urgent tritone spy-surf riff)
		60, -1, 63, 67, 68, 67, 66, 67, 72, -1, -1, 70, 68, 67, 63, 62,
		# Bar 2 (Cm high pursuit response)
		60, -1, 63, 67, 74, -1, 75, -1, 72, -1, 67, -1, 68, 67, 65, 63,
		# Bar 3 (Ab major7 dramatic chase)
		56, -1, 60, 63, 68, -1, 72, -1, 70, -1, 68, -1, 67, -1, 63, 60,
		# Bar 4 (Fm7 -> G7 escalation)
		53, -1, 56, 60, 65, -1, 68, -1, 67, -1, 71, -1, 74, -1, 71, 67,
		# Bar 5 (Cm octave shred)
		72, -1, -1, 75, 74, -1, 72, -1, 70, -1, 68, -1, 67, -1, 66, 67,
		# Bar 6 (Ab -> F#dim7 -> G7 suspense)
		68, -1, 72, -1, 75, -1, 72, 68, 66, -1, 69, 72, 74, -1, -1, -1,
		# Bar 7 (Cm -> Bb -> Ab -> G7 cinematic BAM-BAM hits!)
		72, 0, 72, -2,  70, 0, 70, -2,  68, 0, 68, -2,  67, -1, 71, 74,
		# Bar 8 (G7#9 screaming surf tremolo climax!)
		75, -1, 74, -1, 71, -1, 74, -1, 77, -1, 78, -1, 79, -1, -1, -1
	])
	_highway2_bass = PackedInt32Array([
		# Bar 1 (Galloping spy-action bass)
		36, 0, 36, 36, 48, 0, 36, 0, 43, 0, 44, 43, 36, 0, 39, 41,
		# Bar 2
		36, 0, 36, 36, 48, 0, 43, 0, 44, 0, 43, 0,  41, 0, 39, 38,
		# Bar 3
		32, 0, 32, 32, 44, 0, 39, 0, 44, 0, 43, 0,  39, 0, 36, 0,
		# Bar 4
		41, 0, 41, 41, 44, 0, 48, 0, 43, 0, 43, 43, 47, 0, 50, 47,
		# Bar 5
		36, 0, 36, 36, 48, 0, 43, 0, 39, 0, 41, 0,  42, 0, 43, 0,
		# Bar 6
		44, 0, 44, 0,  48, 0, 44, 0, 42, 0, 45, 0,  43, 0, 38, 43,
		# Bar 7 (Syncopated BAM-BAM power stabs!)
		36, 0, 36, 0,  34, 0, 34, 0, 32, 0, 32, 0,  31, 0, 35, 38,
		# Bar 8 (16th-note climax bass blitz)
		43, 43, 47, 50, 53, 50, 47, 43, 43, 47, 50, 53, 55, 53, 50, 47
	])

# ---- STEP TRIGGER SEQUENCER ----

func _trigger_step(step: int) -> void:
	var bar: int = step >> 4       # 0..7
	var s16: int = step & 15       # 0..15
	var is_explore: bool = (_current_mode == "EXPLORE")

	var lead_seq: PackedInt32Array
	var bass_seq: PackedInt32Array
	match _current_mode:
		"HIGHWAY_0":
			lead_seq = _highway0_lead
			bass_seq = _highway0_bass
		"HIGHWAY_1":
			lead_seq = _highway1_lead
			bass_seq = _highway1_bass
		"HIGHWAY_2":
			lead_seq = _highway2_lead
			bass_seq = _highway2_bass
		_:
			lead_seq = _explore_lead
			bass_seq = _explore_bass

	# 1. Lead / Surf Guitar / Marimba
	var l_note: int = lead_seq[step]
	if l_note > 0:
		_lead_target_freq = _midi_hz[l_note]
		if _lead_env < 0.08 or is_explore:
			_lead_freq = _lead_target_freq
		_lead_env = 1.0
		_lead_fast_env = 1.0
		_lead_pick_env = 1.0
		_lead_decay = 0.99905 if is_explore else 0.99945
		_lead_pan = (((l_note % 5) - 2.0) * 0.14) if is_explore else -0.10
	elif l_note == -1:
		# Dick Dale 16th-note tremolo picking on sustained surf strings!
		_lead_env = maxf(_lead_env, 0.78 if not _is_hyper else 0.88)
		_lead_fast_env = 0.75
		_lead_pick_env = 0.80
	elif l_note == 0:
		_lead_decay = 0.9962

	# 2. Bassline (+ extra HYPER sixteenth-note octave drive!)
	var b_note: int = bass_seq[step]
	if b_note > 0:
		_bass_freq = _midi_hz[b_note]
		_bass_env = 1.0
		_bass_pluck_env = 1.0
	elif _hyper_mix > 0.35 and not is_explore and (s16 & 1) == 1:
		var prev_b: int = bass_seq[step - 1]
		if prev_b > 0:
			_bass_freq = _midi_hz[mini(127, prev_b + 12)]
			_bass_env = 0.72 * _hyper_mix
			_bass_pluck_env = 0.75

	# 3. Combo Organ / Spy-Brass Chord Stabs
	_trigger_chord_stabs(bar, s16)

	# 4. Drum Kit & Percussion (+ HYPER 16th-note shaker/hi-hat drive!)
	_trigger_drums(bar, s16)

func _trigger_chord_stabs(bar: int, s16: int) -> void:
	if _current_mode == "EXPLORE":
		# Syncopated 90s cartoon funk Farfisa organ stabs on steps 3, 6, 11
		if s16 == 3 or s16 == 6 or s16 == 11:
			var c0: int = 64; var c1: int = 67; var c2: int = 74 # Em7
			if bar == 2 or bar == 3:
				c0 = 64; c1 = 69; c2 = 73 # A7
			elif bar == 5 and s16 >= 6:
				c0 = 62; c1 = 66; c2 = 72 # D7
			elif bar == 6:
				c0 = 60; c1 = 64; c2 = 70 # C7
			elif bar == 7:
				c0 = 59; c1 = 63; c2 = 74 # B7#9
			_org_f0 = _midi_hz[c0]
			_org_f1 = _midi_hz[c1]
			_org_f2 = _midi_hz[c2]
			_org_env = 0.72 if s16 == 6 else 0.56
	elif _current_mode == "HIGHWAY_0":
		# Spy suspense chord stabs on bar downbeats & turnaround
		if s16 == 0 or (bar == 7 and (s16 == 4 or s16 == 8)):
			var c0: int = 64; var c1: int = 68; var c2: int = 71 # E
			if bar == 2:
				c0 = 65; c1 = 69; c2 = 72 # F
			elif bar == 3:
				c0 = 64; c1 = 67; c2 = 71 # Em
			elif bar == 4 or bar == 5:
				c0 = 60; c1 = 64; c2 = 69 # Am
			elif bar == 6:
				c0 = 62; c1 = 67; c2 = 71 # G
			elif bar == 7:
				c0 = 59; c1 = 63; c2 = 69 # B7
			_org_f0 = _midi_hz[c0]
			_org_f1 = _midi_hz[c1]
			_org_f2 = _midi_hz[c2]
			_org_env = 0.58
	elif _current_mode == "HIGHWAY_1":
		# Upbeat California surf-punk Farfisa organ chops on upbeats (2, 6, 10, 14)
		if s16 == 2 or s16 == 6 or s16 == 10 or s16 == 14:
			var c0: int = 61; var c1: int = 64; var c2: int = 69 # A
			if bar == 2 or bar == 3:
				c0 = 61; c1 = 66; c2 = 69 # F#m
			elif bar == 4:
				c0 = 62; c1 = 66; c2 = 69 # D
			elif bar == 5:
				c0 = 62; c1 = 65; c2 = 69 # Dm
			elif bar == 6 and s16 >= 8:
				c0 = 61; c1 = 66; c2 = 70 # F#7
			elif bar == 7:
				c0 = 64; c1 = 68; c2 = 71 if s16 >= 8 else 69 # Bm7 -> E7
			_org_f0 = _midi_hz[c0]
			_org_f1 = _midi_hz[c1]
			_org_f2 = _midi_hz[c2]
			_org_env = 0.65
	elif _current_mode == "HIGHWAY_2":
		# High-stakes spy brass/organ stabs on downbeats + Bar 7 BAM-BAM hits!
		if bar == 6 and (s16 == 0 or s16 == 2 or s16 == 4 or s16 == 6 or s16 == 8 or s16 == 10 or s16 == 12):
			var c0: int = 60; var c1: int = 63; var c2: int = 67 # Cm
			if s16 == 4 or s16 == 6:
				c0 = 58; c1 = 62; c2 = 65 # Bb
			elif s16 == 8 or s16 == 10:
				c0 = 56; c1 = 60; c2 = 63 # Ab
			elif s16 >= 12:
				c0 = 59; c1 = 62; c2 = 67 # G7
			_org_f0 = _midi_hz[c0]
			_org_f1 = _midi_hz[c1]
			_org_f2 = _midi_hz[c2]
			_org_env = 0.88
		elif s16 == 0 or s16 == 10:
			var c0: int = 60; var c1: int = 63; var c2: int = 67
			if bar == 2:
				c0 = 60; c1 = 63; c2 = 68 # Ab
			elif bar == 3:
				c0 = 60; c1 = 65; c2 = 68 if s16 == 0 else 67 # Fm -> G7
			elif bar == 5 or bar == 7:
				c0 = 59; c1 = 62; c2 = 68 # G7b9
			_org_f0 = _midi_hz[c0]
			_org_f1 = _midi_hz[c1]
			_org_f2 = _midi_hz[c2]
			_org_env = 0.62

func _trigger_drums(bar: int, s16: int) -> void:
	var is_fill_bar: bool = (bar == 3 or bar == 7)
	if _current_mode == "EXPLORE":
		_snare_is_rim = true
		# Funky cartoon breakbeat kick
		if s16 == 0 or s16 == 6 or s16 == 10 or (bar % 2 == 1 and s16 == 3):
			_kick_env = 0.85
			_kick_pitch_env = 1.0
		# Crisp woody rimshot on 4 & 12 + ghost click on 9
		if s16 == 4 or s16 == 12:
			_snare_env = 0.78
			_snare_tone_env = 1.0
		elif s16 == 9 and (bar % 2 == 0):
			_snare_env = 0.34
			_snare_tone_env = 0.8
		# Playful bongo/tom turnaround on bar 4 & 8
		if is_fill_bar and s16 >= 13:
			_tom_base_hz = 230.0 - float(s16 - 13) * 42.0
			_tom_env = 0.65
		# Crisp closed/open hi-hat
		if (s16 & 1) == 0:
			_hat_env = 0.56 if (s16 & 3) == 0 else 0.42
			_hat_decay = 0.9980 if (s16 == 14 and bar % 2 == 1) else 0.9930
		elif s16 == 7 or s16 == 15:
			_hat_env = 0.24
			_hat_decay = 0.9920
	else:
		_snare_is_rim = false
		var is_climax: bool = (_current_mode == "HIGHWAY_2")
		var is_coast: bool = (_current_mode == "HIGHWAY_1")

		# Special synchronized Bar 7 BAM-BAM hits in Leg 3 Climax!
		if is_climax and bar == 6 and s16 < 12:
			if s16 == 0 or s16 == 2 or s16 == 4 or s16 == 6 or s16 == 8 or s16 == 10:
				_kick_env = 1.0
				_kick_pitch_env = 1.0
				_snare_env = 0.72
				_snare_tone_env = 1.0
				_hat_env = 0.75
				_hat_decay = 0.9988
			return

		# Surf / Punk Kick
		if s16 == 0 or s16 == 8 or s16 == 6 or (is_coast and s16 == 3) or (is_climax and (s16 == 3 or s16 == 11 or s16 == 14)):
			_kick_env = 0.96
			_kick_pitch_env = 1.0
		elif s16 == 14 and not is_fill_bar:
			_kick_env = 0.78
			_kick_pitch_env = 0.9

		# Driving Surf Snare + descending surf tom-snare roll on bar 4 & bar 8!
		if is_fill_bar and s16 >= 10:
			_snare_env = 0.65 + float(s16 - 10) * 0.06
			_snare_tone_env = 1.0
			_tom_base_hz = 215.0 - float(s16 - 10) * 19.0
			_tom_env = 0.82
		elif s16 == 4 or s16 == 12:
			_snare_env = 0.92
			_snare_tone_env = 1.0
		elif s16 == 11 and (_current_mode == "HIGHWAY_0"):
			# Classic Ventures surf "uh-4" double snare!
			_snare_env = 0.58
			_snare_tone_env = 0.85
		elif is_climax and (s16 == 7 or s16 == 15):
			_snare_env = 0.48
			_snare_tone_env = 0.8

		# Crash on Bar 1 & Bar 5 downbeat, Ride cymbal 8ths, + HYPER 16th-note drive!
		if s16 == 0 and (bar == 0 or bar == 4):
			_hat_env = 0.88
			_hat_decay = 0.9993
		elif (s16 & 1) == 0:
			_hat_env = maxf(_hat_env, 0.52 if (s16 & 3) == 0 else 0.38)
			_hat_decay = 0.9976
		elif _hyper_mix > 0.25:
			_hat_env = maxf(_hat_env, 0.36 * _hyper_mix)
			_hat_decay = 0.9928

# ---- REAL-TIME BUFFER SYNTHESIS ----

func _process(delta: float) -> void:
	# Advance highway expansion-joint fallback timer when driving standalone
	if _current_mode.begins_with("HIGHWAY_") and _vehicle_driving:
		_joint_auto_timer -= delta
		if _joint_auto_timer <= 0.0:
			trigger_expansion_joint()

	if _player == null:
		return
	if not _player.playing:
		_player.play()
	if _playback == null:
		_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback
	if _playback == null:
		return

	var avail: int = _playback.get_frames_available()
	if avail <= 0:
		return
	var max_chunk: int = 880 if OS.has_feature("web") else 2048
	var to_fill: int = mini(avail, max_chunk)
	_fill_frames(to_fill)

func _fill_frames(count: int) -> void:
	var buf := PackedVector2Array()
	buf.resize(count)

	var is_explore: bool = (_current_mode == "EXPLORE")
	var is_overdrive: bool = (_current_mode == "HIGHWAY_2")
	var music_target: float = 0.0 if music_muted else 1.0
	var sfx_muted: bool = AudioSynth.muted
	var veh_target: float = 1.0 if (_current_mode.begins_with("HIGHWAY_") and _vehicle_driving and not sfx_muted) else 0.0
	var hyper_target: float = 1.0 if (_is_hyper and not is_explore) else 0.0
	var duck_t: float = _duck_target

	# Cache state in typed locals for blazing-fast GDScript VM inner loop
	var music_g: float = _music_gain
	var veh_g: float = _vehicle_gain
	var hyper_m: float = _hyper_mix
	var duck_s: float = _duck_smooth
	var bpm: float = _bpm_current
	var bpm_t: float = _bpm_target

	var step_idx: int = _step_index
	var step_ph: float = _step_phase
	var seed_i: int = _noise_seed
	var prev_rnd: float = _prev_rnd

	var rev_idx: int = _rev_idx
	var lp_l: float = _master_lp_l
	var lp_r: float = _master_lp_r

	var v8_ph: float = _v8_phase
	var v8_lfo: float = _v8_lfo_phase
	var v8_lp: float = _v8_lp
	var road_l: float = _road_lp_l
	var road_r: float = _road_lp_r
	var road_hp: float = _road_hp_l
	var j_rear: float = _joint_rear_delay

	# Base V8 crank rev frequency (~33..38 Hz -> 132..152 Hz 8-cyl firing purr)
	var v8_base_hz: float = 33.5 + float(_leg_index) * 2.4

	for i in range(count):
		# Smooth parameter slewing (zero clicks or zipper noise!)
		music_g += (music_target - music_g) * 0.0018
		veh_g += (veh_target - veh_g) * 0.0008
		hyper_m += (hyper_target - hyper_m) * 0.0007
		duck_s += (duck_t - duck_s) * 0.0022
		bpm += (bpm_t - bpm) * 0.0005

		# Fast deterministic white noise in [-1.0, 1.0]
		seed_i = (seed_i * 1664525 + 1013904223) & 0x7fffffff
		var rnd: float = float(seed_i) * 9.3132257e-10 - 1.0
		var hi_noise: float = rnd - prev_rnd
		prev_rnd = rnd

		# Advance 16th-note step clock (with subtle funk swing in EXPLORE mode!)
		var swing_mul: float = 1.0
		if is_explore and step_idx >= 0:
			swing_mul = 0.93 if ((step_idx & 1) == 0) else 1.08
		var steps_per_sec: float = (bpm / 60.0) * 4.0 * swing_mul
		step_ph += steps_per_sec * INV_MIX_RATE
		if step_ph >= 1.0:
			step_ph -= 1.0
			step_idx = (step_idx + 1) % STEPS_PER_LOOP
			_hyper_mix = hyper_m
			_trigger_step(step_idx)

		var mix_l: float = 0.0
		var mix_r: float = 0.0

		# ---- LAYER 1: 90s SURF-SPY / GADGET-FUNK MUSIC ----
		if music_g > 0.0004:
			# Smooth guitar slide / portamento into target pitch
			_lead_freq += (_lead_target_freq - _lead_freq) * (0.045 if is_explore else 0.018)

			# A. Lead Voice (Woody Marimba in EXPLORE, Spring-Reverb Twangy Surf Guitar on HIGHWAY)
			var lead_dry: float = 0.0
			if _lead_env > 0.0008:
				_lead_phase += TAU * _lead_freq * INV_MIX_RATE
				if _lead_phase > TAU:
					_lead_phase -= TAU
				if is_explore:
					# Warm 90s spy-funk Rhodes / muted jazz guitar: smooth fundamental + warm 2nd/3rd harmonics
					var rhodes: float = sin(_lead_phase) * 0.68 + sin(_lead_phase * 2.0) * 0.24 + sin(_lead_phase * 3.0) * 0.10 * _lead_fast_env
					var tine: float = sin(_lead_phase * 4.0) * 0.06 * _lead_pick_env
					lead_dry = (rhodes + tine) * _lead_env * 0.185
				else:
					# Twangy bridge-pickup surf guitar + metallic pick attack
					var twang: float = sin(_lead_phase + 0.64 * sin(_lead_phase) + 0.28 * sin(_lead_phase * 2.0) * _lead_fast_env)
					if is_overdrive:
						var hot: float = twang * 1.95
						twang = hot / (1.0 + absf(hot * 0.85))
					var pick: float = hi_noise * _lead_pick_env * 0.24
					lead_dry = (twang * 0.82 + pick) * _lead_env * 0.28

				_lead_env *= _lead_decay
				_lead_fast_env *= 0.9980
				_lead_pick_env *= 0.9850

			# Stereo Surf Spring-Reverb Tank (37 ms Left tap / 54 ms Right tap)
			var tap_l_idx: int = rev_idx - 816
			if tap_l_idx < 0:
				tap_l_idx += REVERB_LEN
			var tap_r_idx: int = rev_idx - 1190
			if tap_r_idx < 0:
				tap_r_idx += REVERB_LEN
			var rev_l: float = _rev_buf[tap_l_idx]
			var rev_r: float = _rev_buf[tap_r_idx]
			_rev_buf[rev_idx] = lead_dry + (rev_l + rev_r) * 0.205
			rev_idx += 1
			if rev_idx >= REVERB_LEN:
				rev_idx = 0

			var wet: float = 0.15 if is_explore else 0.36
			var l_pan_l: float = 1.0 - maxf(0.0, _lead_pan)
			var l_pan_r: float = 1.0 + minf(0.0, _lead_pan)
			var mus_l: float = lead_dry * l_pan_l + rev_l * wet
			var mus_r: float = lead_dry * l_pan_r + rev_r * wet

			# B. HYPER Overdrive Octave Synth Harmony (wide stereo detuned 90s spy lead!)
			if hyper_m > 0.002 and _lead_env > 0.002:
				_vib_phase += TAU * 6.2 * INV_MIX_RATE
				if _vib_phase > TAU:
					_vib_phase -= TAU
				var vib: float = 1.0 + sin(_vib_phase) * 0.0065
				var oct_hz: float = _lead_freq * 2.0 * vib
				_hyper_phase_l += TAU * (oct_hz * 0.9965) * INV_MIX_RATE
				_hyper_phase_r += TAU * (oct_hz * 1.0035) * INV_MIX_RATE
				if _hyper_phase_l > TAU:
					_hyper_phase_l -= TAU
				if _hyper_phase_r > TAU:
					_hyper_phase_r -= TAU
				var sq_l: float = 0.65 * sin(_hyper_phase_l) + 0.35 * (1.0 if sin(_hyper_phase_l) >= 0.0 else -1.0)
				var sq_r: float = 0.65 * sin(_hyper_phase_r) + 0.35 * (1.0 if sin(_hyper_phase_r) >= 0.0 else -1.0)
				var h_amp: float = _lead_env * hyper_m * 0.145
				mus_l += sq_l * h_amp
				mus_r += sq_r * h_amp

			# C. Punchy Electric / Slap Bass (centered, rich upper harmonics so laptop/phone speakers feel the groove)
			if _bass_env > 0.0008:
				_bass_phase += TAU * _bass_freq * INV_MIX_RATE
				if _bass_phase > TAU:
					_bass_phase -= TAU
				var b_raw: float = sin(_bass_phase) * 0.60 + sin(_bass_phase * 2.0 + 0.55 * _bass_pluck_env) * (0.32 + 0.26 * _bass_pluck_env) + sin(_bass_phase * 3.0) * 0.16 * _bass_pluck_env
				_bass_lp += (b_raw - _bass_lp) * (0.18 + 0.36 * _bass_pluck_env)
				var bass_s: float = _bass_lp * _bass_env * (0.41 if is_explore else 0.35)
				mus_l += bass_s
				mus_r += bass_s
				_bass_env *= 0.99918
				_bass_pluck_env *= 0.9965

			# D. Farfisa Combo Organ / Spy-Brass 3-Voice Stabs (panned slightly right)
			if _org_env > 0.001:
				_org_p0 += TAU * _org_f0 * INV_MIX_RATE
				_org_p1 += TAU * _org_f1 * INV_MIX_RATE
				_org_p2 += TAU * _org_f2 * INV_MIX_RATE
				if _org_p0 > TAU: _org_p0 -= TAU
				if _org_p1 > TAU: _org_p1 -= TAU
				if _org_p2 > TAU: _org_p2 -= TAU
				var chord: float = (sin(_org_p0) + sin(_org_p1) + sin(_org_p2) + 0.38 * sin(_org_p1 * 2.0)) * 0.28
				var org_s: float = chord * _org_env * 0.19
				mus_l += org_s * 0.80
				mus_r += org_s * 1.15
				_org_env *= 0.9983

			# E. Drum Kit (Kick centered, Snare/Rimshot & Toms stereo, Hi-Hat/Ride slightly left)
			if _kick_env > 0.001:
				var k_hz: float = 48.0 + 118.0 * _kick_pitch_env
				_kick_phase += TAU * k_hz * INV_MIX_RATE
				if _kick_phase > TAU:
					_kick_phase -= TAU
				var kick_s: float = sin(_kick_phase) * _kick_env * 0.33
				mus_l += kick_s
				mus_r += kick_s
				_kick_env *= 0.9984
				_kick_pitch_env *= 0.9935

			if _snare_env > 0.001:
				var sn_s: float = 0.0
				if _snare_is_rim:
					_snare_phase += TAU * 485.0 * INV_MIX_RATE
					_snare_phase2 += TAU * 1045.0 * INV_MIX_RATE
					if _snare_phase > TAU: _snare_phase -= TAU
					if _snare_phase2 > TAU: _snare_phase2 -= TAU
					sn_s = (sin(_snare_phase) * 0.52 + sin(_snare_phase2) * 0.36 + hi_noise * 0.26) * _snare_env * 0.24
					_snare_env *= 0.9948
				else:
					var s_hz: float = 138.0 + 68.0 * _snare_tone_env
					_snare_phase += TAU * s_hz * INV_MIX_RATE
					if _snare_phase > TAU: _snare_phase -= TAU
					sn_s = (sin(_snare_phase) * 0.44 * _snare_tone_env + (rnd * 0.55 + hi_noise * 0.35)) * _snare_env * 0.25
					_snare_env *= 0.9977
					_snare_tone_env *= 0.9950
				mus_l += sn_s * 1.04
				mus_r += sn_s * 0.96

			if _tom_env > 0.001:
				var t_hz: float = _tom_base_hz * (0.68 + 0.32 * _tom_env)
				_tom_phase += TAU * t_hz * INV_MIX_RATE
				if _tom_phase > TAU:
					_tom_phase -= TAU
				var tom_s: float = sin(_tom_phase) * _tom_env * 0.27
				mus_l += tom_s * 0.92
				mus_r += tom_s * 1.08
				_tom_env *= 0.9980

			if _hat_env > 0.001:
				_cym_p1 += TAU * 832.0 * INV_MIX_RATE
				_cym_p2 += TAU * 1294.0 * INV_MIX_RATE
				if _cym_p1 > TAU: _cym_p1 -= TAU
				if _cym_p2 > TAU: _cym_p2 -= TAU
				var metal: float = sin(_cym_p1) * sin(_cym_p2) * 0.35 + hi_noise * 0.65
				var hat_s: float = metal * _hat_env * 0.13
				mus_l += hat_s * 1.12
				mus_r += hat_s * 0.86
				_hat_env *= _hat_decay

			mix_l += mus_l * music_g
			mix_r += mus_r * music_g

		# ---- LAYER 2: 1990s V8 STATION-WAGON & HIGHWAY ROAD AMBIENCE ----
		if veh_g > 0.0004:
			# Check rear-axle expansion-joint follow-up thump (~108 ms after front axle!)
			if j_rear >= 0.0:
				j_rear -= INV_MIX_RATE
				if j_rear < 0.0:
					_fire_joint_thump(86.0, 1.12)

			# 1. Cross-plane V8 burble (crank fundamental + 2x uneven bank + 3x + 4x firing order)
			v8_lfo += TAU * 0.42 * INV_MIX_RATE
			if v8_lfo > TAU:
				v8_lfo -= TAU
			var rpm_mod: float = 1.0 + sin(v8_lfo) * 0.016 + hyper_m * 0.055
			var crank_hz: float = v8_base_hz * rpm_mod
			v8_ph += TAU * crank_hz * INV_MIX_RATE
			if v8_ph > TAU:
				v8_ph -= TAU
			var v8_raw: float = (
				sin(v8_ph) * 0.28
				+ sin(v8_ph * 2.0 + 0.35 * sin(v8_ph)) * 0.44
				+ sin(v8_ph * 3.0) * 0.16
				+ sin(v8_ph * 4.0) * 0.24
			)
			v8_lp += (v8_raw - v8_lp) * 0.085
			var v8_s: float = v8_lp * 0.105

			# 2. Stereo Tire-on-Asphalt Roll & Cabin Wind Whoosh
			road_l += (rnd - road_l) * 0.11
			road_r += ((rnd * 0.45 - hi_noise * 0.55) - road_r) * 0.10
			road_hp += (road_l - road_hp) * 0.018
			var tire_l: float = (road_l - road_hp * 0.75) * 0.030
			var tire_r: float = (road_r - road_hp * 0.75) * 0.030

			# 3. Periodic Concrete Expansion-Joint "ka-THUMP... thump!"
			var joint_s: float = 0.0
			if _joint_env > 0.001:
				var j_hz: float = _joint_base_hz * (0.46 + 0.54 * _joint_pitch_env)
				_joint_phase += TAU * j_hz * INV_MIX_RATE
				if _joint_phase > TAU:
					_joint_phase -= TAU
				var tire_slap: float = road_l * _joint_pitch_env * 0.32
				joint_s = (sin(_joint_phase) * 0.78 + tire_slap) * _joint_env * 0.165
				_joint_env *= 0.9968
				_joint_pitch_env *= 0.9920

			mix_l += (v8_s * 0.96 + tire_l + joint_s) * veh_g
			mix_r += (v8_s * 1.04 + tire_r + joint_s) * veh_g

		# ---- BACKSEAT DUCK MUFFLE (~550 Hz 1-Pole Low-Pass Filter across Music + Vehicle) ----
		if duck_s > 0.002:
			# Logarithmic sweep from 9600 Hz (clear) down to 550 Hz (tucked behind plaid backseat!)
			var cutoff: float = exp(lerpf(9.1695, 6.3099, duck_s))
			var alpha: float = 1.0 - exp(-TAU * cutoff * INV_MIX_RATE)
			lp_l += alpha * (mix_l - lp_l)
			lp_r += alpha * (mix_r - lp_r)
			var wet_duck: float = minf(1.0, duck_s * 4.0)
			var cabin_atten: float = 1.0 - duck_s * 0.14
			mix_l = lerpf(mix_l, lp_l, wet_duck) * cabin_atten
			mix_r = lerpf(mix_r, lp_r, wet_duck) * cabin_atten
		else:
			lp_l = mix_l
			lp_r = mix_r

		# Smooth soft-clipping master ceiling (zero harsh digital clipping)
		mix_l = clampf(mix_l / (1.0 + absf(mix_l) * 0.22), -0.94, 0.94)
		mix_r = clampf(mix_r / (1.0 + absf(mix_r) * 0.22), -0.94, 0.94)
		buf[i] = Vector2(mix_l, mix_r)

	# Write back cached DSP state
	_music_gain = music_g
	_vehicle_gain = veh_g
	_hyper_mix = hyper_m
	_duck_smooth = duck_s
	_bpm_current = bpm
	_step_index = step_idx
	_step_phase = step_ph
	_noise_seed = seed_i
	_prev_rnd = prev_rnd
	_rev_idx = rev_idx
	_master_lp_l = lp_l
	_master_lp_r = lp_r
	_v8_phase = v8_ph
	_v8_lfo_phase = v8_lfo
	_v8_lp = v8_lp
	_road_lp_l = road_l
	_road_lp_r = road_r
	_road_hp_l = road_hp
	_joint_rear_delay = j_rear

	_playback.push_buffer(buf)
