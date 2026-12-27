extends Node

# Smooth cartoon transition manager between walkable interiors & zoomed-in outdoor worlds!

signal room_loaded(room_id: String, room_title: String)

var _world_container: Node = null
var _current_room: Node = null
var _fade_layer: CanvasLayer = null
var _fade_rect: ColorRect = null
var _transitioning: bool = false

const ROOM_SCRIPTS := {
	"kid_bedroom":       "res://scripts/world/KidBedroom.gd",
	"house_interior":    "res://scripts/world/HouseInterior.gd",
	"home_yard":         "res://scripts/world/HomeYard.gd",
	"gas_station_lot":   "res://scripts/world/GasStationLot.gd",
	"mini_mart":         "res://scripts/world/MiniMartInterior.gd",
	"bixby_overlook":    "res://scripts/world/BixbyOverlook.gd",
	"diner_lot":         "res://scripts/world/DinerLot.gd",
	"diner_interior":    "res://scripts/world/DinerInterior.gd",
	"redwood_outpost":   "res://scripts/world/RedwoodOutpost.gd",
	"highway_leg":       "res://scripts/highway/HighwayShooter.gd"
}

func setup(world_container: Node) -> void:
	_world_container = world_container
	if _fade_layer == null:
		_fade_layer = CanvasLayer.new()
		_fade_layer.layer = 100
		_fade_rect = ColorRect.new()
		_fade_rect.color = Color(0.09, 0.07, 0.05, 0.0)
		_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_fade_layer.add_child(_fade_rect)
		add_child(_fade_layer)

func goto_room(room_id: String, spawn_name: String = "default", instant: bool = false) -> void:
	if _transitioning or _world_container == null:
		return
	if not ROOM_SCRIPTS.has(room_id):
		push_error("Unknown room_id: " + room_id)
		return
	_transitioning = true
	if not instant and _fade_rect != null:
		var tw := create_tween()
		tw.tween_property(_fade_rect, "color:a", 1.0, 0.18)
		await tw.finished

	if _current_room != null and is_instance_valid(_current_room):
		_current_room.queue_free()
		_current_room = null

	var scr: GDScript = load(ROOM_SCRIPTS[room_id])
	var room := Node2D.new()
	room.set_script(scr)
	room.set("entry_spawn_name", spawn_name)
	_world_container.add_child(room)
	_current_room = room

	var title: String = room.get("room_title") if room.get("room_title") != null else room_id.to_upper()
	GameState.current_room_title = title
	room_loaded.emit(room_id, title)

	if not instant and _fade_rect != null:
		var tw2 := create_tween()
		tw2.tween_property(_fade_rect, "color:a", 0.0, 0.22)
		await tw2.finished
	_transitioning = false
