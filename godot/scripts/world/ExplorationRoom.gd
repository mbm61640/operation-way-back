class_name ExplorationRoom
extends Node2D

# Base Class for all Panoramic 2.5D Side-View Cartoon Belt-Scroller Stages!
# - Checks PropSpriteLoader.get_side_bg(stage_bg_key) first: if a high-res Nano Banana side-view
#   backdrop exists at res://assets/side_bg/<key>.jpg|png, draws it cleanly filling Rect2(0, 66, stage_width, stage_bg_height)!
# - Otherwise calls _draw_hand_inked_stage() to paint a crooked, hand-inked Kids Next Door TV cutaway!
# - Grounds KidHero and all NpcCharacters in each room's ambient lighting via room_light_tint.
# - Consolidates 1990s pickups through GameState.LOOT_CATALOG and supports tactile world event setpieces.

var room_title: String = "EXPLORATION STAGE"
var stage_bg_key: String = ""
var stage_width: float = 1440.0
var stage_bg_height: float = 700.0
var stage_height: float = 766.0
var actor_scale: float = 1.0
var wagon_sprite_h: float = 194.0
var floor_min_x: float = 95.0
var floor_max_x: float = 1360.0
var floor_min_y: float = 525.0
var floor_max_y: float = 715.0
var floor_surface: String = "wood"
var room_light_tint: Color = Color.WHITE
var entry_spawn_name: String = "default"

var spawn_points: Dictionary = {"default": Vector2(320, 560)}
var entities: Node2D
var hero: KidHero
var room_time: float = 0.0

func _ready() -> void:
	entities = Node2D.new()
	entities.name = "Entities"
	entities.y_sort_enabled = true
	add_child(entities)

	build_room()
	stage_height = maxf(720.0, 66.0 + stage_bg_height)

	# Build invisible perimeter boundary walls around the 2.5D walkable floor band
	_build_floor_band_walls()

	hero = KidHero.new()
	hero.name = "KidHero"
	hero.floor_surface = floor_surface
	var default_spawn: Vector2 = spawn_points.get("default", Vector2(300.0, 590.0))
	var spawn_pos: Vector2 = spawn_points.get(entry_spawn_name, default_spawn)
	hero.position = Vector2(
		clampf(spawn_pos.x, floor_min_x, floor_max_x),
		clampf(spawn_pos.y, floor_min_y, floor_max_y)
	)
	entities.add_child(hero)
	hero.configure_stage(stage_width, floor_min_x, floor_max_x, floor_min_y, floor_max_y, stage_height, actor_scale)
	_apply_actor_light_tint(hero)

	# Sync all NPCs in this stage to the 2.5D floor depth scaling band & room lighting tint!
	for child in entities.get_children():
		if child is NpcCharacter:
			var npc_node: NpcCharacter = child as NpcCharacter
			npc_node.configure_depth_band(floor_min_y, floor_max_y, actor_scale)
			_apply_actor_light_tint(npc_node)

func _apply_actor_light_tint(actor: CanvasItem) -> void:
	if actor == null:
		return
	if actor.has_method("set_light_tint"):
		actor.call("set_light_tint", room_light_tint)
	else:
		actor.modulate = room_light_tint

func build_room() -> void:
	pass

func _process(delta: float) -> void:
	room_time += delta
	if _has_live_bg_fx():
		queue_redraw()

func _has_live_bg_fx() -> bool:
	return true

func _draw() -> void:
	# Dark framing behind top 66px HUD bar & off-stage margins
	draw_rect(Rect2(-240.0, -120.0, stage_width + 480.0, stage_height + 280.0), Color("#16110d"), true)

	var bg_tex: Texture2D = PropSpriteLoader.get_side_bg(stage_bg_key)
	if bg_tex != null:
		draw_texture_rect(bg_tex, Rect2(0.0, 66.0, stage_width, stage_bg_height), false)
		_draw_live_stage_fx(true)
	else:
		_draw_hand_inked_stage()
		_draw_live_stage_fx(false)

func _draw_hand_inked_stage() -> void:
	pass

func _draw_live_stage_fx(_using_backdrop: bool) -> void:
	pass

func _build_floor_band_walls() -> void:
	var pad: float = 22.0
	var thick: float = 40.0
	var x0: float = floor_min_x - pad
	var w: float = (floor_max_x - floor_min_x) + pad * 2.0
	var y0: float = floor_min_y - pad
	var h: float = (floor_max_y - floor_min_y) + pad * 2.0
	add_wall(Rect2(x0 - thick, y0 - thick, w + thick * 2.0, thick))
	add_wall(Rect2(x0 - thick, y0 + h, w + thick * 2.0, thick))
	add_wall(Rect2(x0 - thick, y0, thick, h))
	add_wall(Rect2(x0 + w, y0, thick, h))

func add_wall(rect: Rect2) -> void:
	var body: StaticBody2D = StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = rect.position + rect.size * 0.5
	var col: CollisionShape2D = CollisionShape2D.new()
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = rect.size
	col.shape = shape
	body.add_child(col)
	add_child(body)

func add_container(id: String, pos: Vector2, style: String, label: String, mat: String = "", qty: int = 1, mode: String = "hotspot", p_loot_id: String = "") -> InteractiveProp:
	var p: InteractiveProp = InteractiveProp.new()
	p.prop_id = id
	p.prop_kind = "container"
	p.prop_style = style
	p.render_mode = mode
	p.label_text = label
	if p_loot_id != "":
		p.loot_id = p_loot_id
	elif GameState.LOOT_CATALOG.has(mat):
		p.loot_id = mat
	else:
		p.reward_mat = mat
		p.reward_qty = qty
	p.solid = false
	p.interact_radius = 96.0
	p.position = pos
	entities.add_child(p)
	return p

func add_loot_spot(id: String, pos: Vector2, label: String, p_loot_id: String, mode: String = "hotspot", style: String = "boxes") -> InteractiveProp:
	var p: InteractiveProp = InteractiveProp.new()
	p.prop_id = id
	p.prop_kind = "container"
	p.prop_style = style
	p.render_mode = mode
	p.label_text = label
	p.loot_id = p_loot_id
	p.solid = false
	p.interact_radius = 96.0
	p.position = pos
	entities.add_child(p)
	return p

func add_event_spot(id: String, pos: Vector2, label: String, badge_color: Color, on_use: Callable, repeatable: bool = true) -> InteractiveProp:
	var p: InteractiveProp = InteractiveProp.new()
	p.prop_id = id
	p.prop_kind = "event"
	p.prop_style = "event"
	p.render_mode = "hotspot"
	p.label_text = label
	p.badge_color = badge_color
	p.on_use_callback = on_use
	p.repeatable = repeatable
	p.solid = false
	p.interact_radius = 98.0
	p.position = pos
	entities.add_child(p)
	return p

func add_door(pos: Vector2, label: String, to_room: String, to_spawn: String = "default") -> InteractiveProp:
	var p: InteractiveProp = InteractiveProp.new()
	p.prop_kind = "door"
	p.prop_style = "door"
	p.render_mode = "hotspot"
	p.label_text = label
	p.target_room = to_room
	p.target_spawn = to_spawn
	p.solid = false
	p.interact_radius = 94.0
	p.position = pos
	entities.add_child(p)
	return p

func add_workbench(pos: Vector2, label: String = "USE 2x4 ARMORY", mode: String = "hotspot") -> InteractiveProp:
	var p: InteractiveProp = InteractiveProp.new()
	p.prop_kind = "workbench"
	p.prop_style = "workbench"
	p.render_mode = mode
	p.label_text = label
	p.solid = false
	p.interact_radius = 108.0
	p.position = pos
	p.interacted.connect(_on_workbench_interacted)
	entities.add_child(p)
	return p

func add_wagon(pos: Vector2) -> InteractiveProp:
	var p: InteractiveProp = InteractiveProp.new()
	p.prop_kind = "wagon"
	p.prop_style = "wagon"
	p.render_mode = "side_sprite"
	p.label_text = "HOP IN WAY-BACK!"
	p.solid = true
	p.body_size = Vector2(236.0, 42.0)
	p.sprite_target_h = wagon_sprite_h
	p.interact_offset = Vector2(-132.0, 8.0)
	p.interact_radius = 166.0
	p.position = pos
	p.interacted.connect(_on_wagon_interacted)
	entities.add_child(p)
	return p

func add_npc(id: String, p_name: String, pos: Vector2, lines: Array, vendor: String = "", calling_dad: bool = false) -> NpcCharacter:
	var npc: NpcCharacter = NpcCharacter.new()
	npc.setup(id, p_name, pos, lines, vendor, calling_dad)
	npc.talked_to.connect(_on_npc_talked)
	entities.add_child(npc)
	return npc

func _on_workbench_interacted(_prop: InteractiveProp, _player: Node) -> void:
	var hud: Node = get_tree().get_first_node_in_group("exploration_hud")
	if hud != null and hud.has_method("open_forge"):
		hud.call("open_forge", GameState.current_hub == "home")

func _on_wagon_interacted(_prop: InteractiveProp, _player: Node) -> void:
	AudioSynth.play_door()
	var hud: Node = get_tree().get_first_node_in_group("exploration_hud")
	if hud != null and hud.has_method("open_roadtrip_map"):
		hud.call("open_roadtrip_map")

func _on_npc_talked(npc_id: String, npc_name: String, lines: Array) -> void:
	var hud: Node = get_tree().get_first_node_in_group("exploration_hud")
	if hud == null:
		return
	if npc_id == "rick" or npc_id == "flo" or npc_id == "ranger":
		if hud.has_method("open_vendor"):
			var greet: String = str(lines[0]) if not lines.is_empty() else "Welcome!"
			hud.call("open_vendor", npc_id, npc_name, greet)
	elif hud.has_method("open_dialogue"):
		hud.call("open_dialogue", npc_name, lines)
