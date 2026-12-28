extends Node

# Global Game Feel & Camera-Juice Coordinator (Godot 4.8)
# Delivers crisp 60+ FPS trauma camera shake, FOV kicks, and subtle screen-border punches
# while keeping `Engine.time_scale` strictly locked at 1.0 (ZERO slow-motion sludge or hitstop freezes!).

signal trauma_added(amount: float, dir_hint: Vector2)
signal fov_kick_requested(delta_deg: float, out_time: float, back_time: float)
signal screen_punch_requested(color: Color, alpha: float, duration: float)

var shake_scale: float = 1.0
var flashes_enabled: bool = true
var hitstop_enabled: bool = false

func _ready() -> void:
	Engine.time_scale = 1.0

func _process(_delta: float) -> void:
	if Engine.time_scale != 1.0:
		Engine.time_scale = 1.0

func impact(strength: float, dir_hint: Vector2 = Vector2.ZERO, _freeze_sec: float = -1.0) -> void:
	var s: float = clampf(strength, 0.0, 1.0)
	trauma_added.emit(s * shake_scale, dir_hint)

func fov_kick(delta_deg: float = 4.5, out_time: float = 0.09, back_time: float = 0.24) -> void:
	fov_kick_requested.emit(delta_deg, out_time, back_time)

func screen_punch(color: Color, alpha: float = 0.16, duration: float = 0.14) -> void:
	if flashes_enabled:
		screen_punch_requested.emit(color, clampf(alpha, 0.0, 0.35), duration)

func hitstop(_seconds: float, _time_scale_val: float = 1.0) -> void:
	Engine.time_scale = 1.0

func slow_motion_beat(_scale_val: float = 1.0, _hold_sec: float = 0.0) -> void:
	Engine.time_scale = 1.0
