extends Node

# Global Settings-Aware Game Feel & Juice Coordinator (Godot 4.8)
# Centralizes trauma-based 3D/2D camera shake, true time-scale hit-stop,
# slow-motion dramatic finishes, and layered impact audio/haptics.

signal trauma_added(amount: float, dir_hint: Vector2)
signal fov_kick_requested(delta_deg: float, out_time: float, back_time: float)
signal screen_punch_requested(color: Color, alpha: float, duration: float)

var shake_scale: float = 1.0
var flashes_enabled: bool = true
var hitstop_enabled: bool = true

var _hitstop_until_msec: int = 0
var _slowmo_tween: Tween = null

func impact(strength: float, dir_hint: Vector2 = Vector2.ZERO, freeze_sec: float = -1.0) -> void:
	var s: float = clampf(strength, 0.0, 1.0)
	trauma_added.emit(s * shake_scale, dir_hint)
	if hitstop_enabled and (freeze_sec > 0.0 or s >= 0.35):
		var dur: float = freeze_sec if freeze_sec > 0.0 else (0.028 + s * 0.065)
		hitstop(dur, 0.06)

func fov_kick(delta_deg: float = 4.5, out_time: float = 0.09, back_time: float = 0.24) -> void:
	fov_kick_requested.emit(delta_deg, out_time, back_time)

func screen_punch(color: Color, alpha: float = 0.16, duration: float = 0.14) -> void:
	if flashes_enabled:
		screen_punch_requested.emit(color, clampf(alpha, 0.0, 0.35), duration)

func hitstop(seconds: float, time_scale_val: float = 0.06) -> void:
	if not hitstop_enabled or seconds <= 0.0:
		return
	# Skip time_scale manipulation during Movie Maker fixed-fps capture so audio/frame pacing stay 1:1
	if OS.has_feature("movie"):
		return
	var until_ms: int = Time.get_ticks_msec() + int(seconds * 1000.0)
	if until_ms <= _hitstop_until_msec:
		return
	_hitstop_until_msec = until_ms
	Engine.time_scale = time_scale_val
	await get_tree().create_timer(seconds, true, false, true).timeout
	if Time.get_ticks_msec() >= _hitstop_until_msec:
		Engine.time_scale = 1.0

func slow_motion_beat(scale_val: float = 0.32, hold_sec: float = 0.32) -> void:
	if OS.has_feature("movie"):
		return
	if _slowmo_tween != null:
		_slowmo_tween.kill()
	_slowmo_tween = create_tween().set_ignore_time_scale(true)
	_slowmo_tween.tween_property(Engine, "time_scale", scale_val, 0.05)
	_slowmo_tween.tween_interval(hold_sec)
	_slowmo_tween.tween_property(Engine, "time_scale", 1.0, 0.22)
