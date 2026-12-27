class_name InteractiveProp
extends StaticBody2D

# 2.5D Side-View KND Interactive World Prop!
# Supports TWO seamless modes (and NEVER loads legacy top-down res://assets/props/obj_*.png stickers!):
# 1. "hotspot" mode: For wall/furniture/landmark objects depicted in the 2.5D side-view room cutaway
#    (or Nano Banana side_bg!). Renders a glowing KND floor marker + loot sparkle or action diamond +
#    jaunty [E] comic popup + tactile "*RUSTLE!*" / "*CLINK!*" starburst + subtle nearby-only cleared badge!
# 2. "side_sprite" mode: Checks res://assets/side_sprites/side_<style>.png optionally, OR draws
#    authentic crooked KND 2D side-on cartoon props (1990s Wood-Paneled Station Wagon with open
#    Way-Back tailgate, Duct Tape Roll, Soda Cooler, Cardboard Fort Boxes, 90s Gizmo Stash, Mailbox!).

signal interacted(prop: InteractiveProp, player: Node)

var prop_id: String = ""
var prop_kind: String = "container"   # "container", "event", "door", "workbench", "wagon"
var prop_style: String = "boxes"      # "wagon", "tape", "cooler", "boxes", "gizmo", "mailbox", "workbench", "event", etc.
var render_mode: String = "hotspot"   # "hotspot" or "side_sprite"
var label_text: String = "SEARCH"
var loot_id: String = ""
var reward_mat: String = ""
var reward_qty: int = 1
var badge_color: Color = Color("#9b5de5")
var on_use_callback: Callable = Callable()
var repeatable: bool = true
var event_used: bool = false

var target_room: String = ""
var target_spawn: String = "default"
var body_size: Vector2 = Vector2(44, 22)
var sprite_target_h: float = 76.0
var sprite_offset: Vector2 = Vector2.ZERO
var interact_offset: Vector2 = Vector2.ZERO
var solid: bool = false
var interact_radius: float = 96.0
var highlighted: bool = false
var anim_time: float = 0.0
var searched: bool = false

var rummage_timer: float = 0.0
var rummage_word: String = "*RUSTLE!*"
var rummage_has_cash: bool = false
var _hero_nearby_searched: bool = false

var burst: CPUParticles2D
var _ui_overlay: Node2D

func _ready() -> void:
	add_to_group("interactables")
	if prop_kind == "container" and prop_id != "":
		searched = GameState.is_searched(prop_id)
	elif prop_kind == "event" and not repeatable and prop_id != "":
		event_used = GameState.completed_events.has(prop_id)

	if solid and body_size.x > 0.0 and body_size.y > 0.0:
		collision_layer = 1
		collision_mask = 0
		var col: CollisionShape2D = CollisionShape2D.new()
		var shape: RectangleShape2D = RectangleShape2D.new()
		shape.size = body_size
		col.shape = shape
		col.position = Vector2(20.0, -6.0) if prop_kind == "wagon" else Vector2(0.0, -4.0)
		add_child(col)
	else:
		collision_layer = 0
		collision_mask = 0

	burst = CPUParticles2D.new()
	burst.position = Vector2(0, -24)
	burst.emitting = false
	burst.one_shot = true
	burst.amount = 18
	burst.lifetime = 0.58
	burst.explosiveness = 0.92
	burst.direction = Vector2(0, -1)
	burst.spread = 175.0
	burst.gravity = Vector2(0, 155)
	burst.initial_velocity_min = 55.0
	burst.initial_velocity_max = 135.0
	burst.scale_amount_min = 4.5
	burst.scale_amount_max = 8.5
	burst.color = Color("#ffd23f")
	add_child(burst)

	_ui_overlay = Node2D.new()
	_ui_overlay.z_index = 25
	_ui_overlay.draw.connect(_draw_ui_overlay)
	add_child(_ui_overlay)

func can_interact() -> bool:
	if prop_kind == "container" and searched:
		return false
	if prop_kind == "event" and not repeatable and event_used:
		return false
	return true

func set_highlighted(h: bool) -> void:
	highlighted = h
	queue_redraw()
	if _ui_overlay != null:
		_ui_overlay.queue_redraw()

func trigger_interact(player: Node) -> void:
	if prop_kind == "container":
		if searched:
			return
		searched = true
		if prop_id != "":
			GameState.mark_searched(prop_id)
		AudioSynth.play_rummage()
		AudioSynth.play_pickup()

		if loot_id != "":
			var entry: Dictionary = GameState.collect_loot_item(loot_id)
			var c_gain: int = int(entry.get("cash_gained", entry.get("cash", 0)))
			var g_gain: int = int(entry.get("grenade_gained", entry.get("grenade", 0)))
			rummage_has_cash = c_gain > 0
			if g_gain > 0:
				rummage_word = "*FIZZ-POP!*"
			elif c_gain > 0:
				rummage_word = "*CLINK!*"
			else:
				rummage_word = "*RUSTLE!*"
			burst.color = Color("#52e068") if c_gain > 0 else Color("#ffd23f")
		elif reward_mat != "":
			if GameState.LOOT_CATALOG.has(reward_mat):
				var entry2: Dictionary = GameState.collect_loot_item(reward_mat)
				var c2: int = int(entry2.get("cash_gained", 0))
				rummage_has_cash = c2 > 0
				rummage_word = "*CLINK!*" if c2 > 0 else "*RUSTLE!*"
				burst.color = Color("#52e068") if c2 > 0 else Color("#ffd23f")
			else:
				GameState.add_material(reward_mat, reward_qty)
				rummage_has_cash = (reward_mat == "cash")
				rummage_word = "*CLINK!*" if rummage_has_cash else "*RUSTLE!*"
				burst.color = Color("#52e068") if rummage_has_cash else Color("#ffd23f")
		else:
			rummage_word = "*RUSTLE!*"
			rummage_has_cash = false
			burst.color = Color("#ffd23f")

		rummage_timer = 0.42
		burst.emitting = true
		highlighted = false
		queue_redraw()
		if _ui_overlay != null:
			_ui_overlay.queue_redraw()
		interacted.emit(self, player)
	elif prop_kind == "event":
		if not repeatable and event_used:
			return
		event_used = true
		if not repeatable and prop_id != "":
			GameState.completed_events[prop_id] = true
		AudioSynth.play_rummage()
		rummage_timer = 0.32
		rummage_word = "*CLICK!*"
		rummage_has_cash = false
		burst.color = badge_color
		burst.emitting = true
		if on_use_callback.is_valid():
			if on_use_callback.get_argument_count() >= 1:
				on_use_callback.call(self)
			else:
				on_use_callback.call()
		if not repeatable:
			highlighted = false
		queue_redraw()
		if _ui_overlay != null:
			_ui_overlay.queue_redraw()
		interacted.emit(self, player)
	elif prop_kind == "door":
		AudioSynth.play_door()
		interacted.emit(self, player)
		if target_room != "":
			SceneManager.goto_room(target_room, target_spawn)
	else:
		AudioSynth.play_rummage()
		interacted.emit(self, player)

func _process(delta: float) -> void:
	anim_time += delta
	var needs_draw: bool = highlighted or can_interact() or render_mode == "side_sprite"

	if rummage_timer > 0.0:
		rummage_timer = maxf(0.0, rummage_timer - delta)
		needs_draw = true

	if (prop_kind == "container" and searched) or (prop_kind == "event" and not repeatable and event_used):
		var was_near: bool = _hero_nearby_searched
		_hero_nearby_searched = false
		var parent_node: Node = get_parent()
		if parent_node != null and not GameState.modal_open:
			var hero_node: Node2D = parent_node.get_node_or_null("KidHero") as Node2D
			if hero_node != null:
				var diff: Vector2 = hero_node.global_position - (global_position + interact_offset)
				var dist: float = Vector2(diff.x, diff.y * 0.85).length()
				_hero_nearby_searched = dist <= 72.0
		if was_near != _hero_nearby_searched or _hero_nearby_searched:
			needs_draw = true

	if needs_draw:
		queue_redraw()
		if _ui_overlay != null:
			_ui_overlay.queue_redraw()

func _draw() -> void:
	var st: float = floorf(anim_time * 12.0) / 12.0
	var pulse: float = 0.55 + sin(st * 5.8) * 0.25
	var bob: float = sin(st * 6.0) * 3.0

	if render_mode == "hotspot":
		_draw_hotspot(st, pulse, bob)
	else:
		_draw_side_prop(st, pulse, bob)

	if rummage_timer > 0.0:
		_draw_rummage_particles()

func _draw_rummage_particles() -> void:
	var dur: float = 0.42 if prop_kind == "container" else 0.32
	var u: float = clampf(1.0 - (rummage_timer / dur), 0.0, 1.0)
	var fade: float = clampf(1.25 * (1.0 - u), 0.0, 1.0)

	# Expanding ground pop ring
	var ring_col: Color = Color("#52e068") if rummage_has_cash else (badge_color if prop_kind == "event" else Color("#ffd23f"))
	DrawUtil.draw_ellipse(
		self,
		Vector2(0, 2),
		18.0 + u * 34.0,
		6.0 + u * 11.0,
		Color(ring_col.r, ring_col.g, ring_col.b, 0.18 * fade),
		Color(ring_col.r, ring_col.g, ring_col.b, 0.78 * fade),
		2.2
	)

	# Flying comic coin & 2x4 scrap particles!
	for i in range(6):
		var ang: float = -PI * 0.88 + float(i) * (PI * 0.76 / 5.0)
		var spd: float = 42.0 + float(i % 3) * 14.0
		var px: float = cos(ang) * spd * u
		var py: float = -22.0 + sin(ang) * spd * 0.72 * u + u * u * 30.0
		var pos: Vector2 = Vector2(px, py)
		var is_coin: bool = rummage_has_cash and (i % 2 == 0)
		if is_coin:
			DrawUtil.draw_ellipse(self, pos, 5.2, 4.4, Color(0.32, 0.88, 0.41, fade), Color(0.09, 0.07, 0.05, fade), 1.8)
		else:
			var s: float = 4.6 * (1.0 - u * 0.25)
			DrawUtil.draw_poly(self, PackedVector2Array([
				pos + Vector2(-s, -s * 0.7),
				pos + Vector2(s, -s),
				pos + Vector2(s * 0.8, s),
				pos + Vector2(-s, s * 0.8)
			]), Color(1.0, 0.82, 0.25, fade), Color(0.09, 0.07, 0.05, fade), 1.8)

func _draw_hotspot(_st: float, pulse: float, bob: float) -> void:
	if not can_interact():
		return

	if prop_kind == "door":
		var col: Color = Color("#ffd23f") if highlighted else Color("#52e068")
		var alpha: float = 0.55 if highlighted else (0.20 + pulse * 0.14)
		DrawUtil.draw_ellipse(self, Vector2(0, 4), 34.0, 11.0, Color(col.r, col.g, col.b, alpha), col, 2.5 if highlighted else 1.6)
		# Jaunty crooked KND floor chevron mat
		DrawUtil.draw_poly(self, PackedVector2Array([
			Vector2(-22.0, -2.0), Vector2(22.0, -3.0),
			Vector2(26.0, 7.0), Vector2(-25.0, 6.5)
		]), col, DrawUtil.INK, 2.5)
		return

	if prop_kind == "workbench":
		var w_col: Color = Color("#ffd23f") if highlighted else Color("#4cc9f0")
		var w_alpha: float = 0.52 if highlighted else (0.22 + pulse * 0.15)
		DrawUtil.draw_ellipse(self, Vector2(0, 5), 46.0, 13.5, Color(w_col.r, w_col.g, w_col.b, w_alpha), w_col, 2.8 if highlighted else 1.8)
		return

	if prop_kind == "event":
		var e_col: Color = Color("#ffd23f") if highlighted else badge_color
		var e_alpha: float = 0.54 if highlighted else (0.22 + pulse * 0.15)
		DrawUtil.draw_ellipse(self, Vector2(0, 4), 31.0, 10.5, Color(e_col.r, e_col.g, e_col.b, e_alpha), e_col, 2.6 if highlighted else 1.8)

		# Distinct KND Action Diamond Marker above interactive setpiece / landmark!
		var dy: float = -44.0 + bob
		var ds: float = 11.5 if highlighted else (8.5 + pulse * 1.8)
		DrawUtil.draw_poly(self, PackedVector2Array([
			Vector2(0.0, dy - ds),
			Vector2(ds * 0.82, dy),
			Vector2(0.0, dy + ds),
			Vector2(-ds * 0.82, dy)
		]), badge_color, DrawUtil.INK, 2.4)
		var inner_s: float = ds * 0.44
		var core_col: Color = Color("#ffd23f") if highlighted else Color("#fffdf5")
		DrawUtil.draw_poly(self, PackedVector2Array([
			Vector2(0.0, dy - inner_s),
			Vector2(inner_s * 0.82, dy),
			Vector2(0.0, dy + inner_s),
			Vector2(-inner_s * 0.82, dy)
		]), core_col, DrawUtil.INK, 1.4)
		return

	# Searchable Room Furniture / Wall Fixture Hotspot!
	var r_col: Color = Color("#ffd23f") if highlighted else Color("#ffe885")
	var r_alpha: float = 0.50 if highlighted else (0.17 + pulse * 0.14)
	DrawUtil.draw_ellipse(self, Vector2(0, 4), 28.0, 9.5, Color(r_col.r, r_col.g, r_col.b, r_alpha), r_col, 2.5 if highlighted else 1.5)

	# Crisp KND 4-point cartoon loot twinkle above unsearched hotspot!
	var sp_y: float = -42.0 + bob
	var sp_s: float = 8.5 if highlighted else (5.5 + pulse * 2.0)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(0, sp_y - sp_s), Vector2(sp_s * 0.34, sp_y - sp_s * 0.34),
		Vector2(sp_s, sp_y), Vector2(sp_s * 0.34, sp_y + sp_s * 0.34),
		Vector2(0, sp_y + sp_s), Vector2(-sp_s * 0.34, sp_y + sp_s * 0.34),
		Vector2(-sp_s, sp_y), Vector2(-sp_s * 0.34, sp_y - sp_s * 0.34)
	]), Color("#ffd23f"), DrawUtil.INK, 1.8)

func _draw_side_prop(st: float, pulse: float, _bob: float) -> void:
	# 1. Ground glow marker when interactable
	if can_interact():
		var ring_col: Color = Color("#ffd23f") if highlighted else (Color("#4cc9f0") if prop_kind == "workbench" else Color("#ffe885"))
		var alpha: float = 0.50 if highlighted else (0.18 + pulse * 0.14)
		if prop_kind == "wagon":
			DrawUtil.draw_ellipse(self, interact_offset + Vector2(22.0, -8.0), 38.0, 12.0, Color(ring_col.r, ring_col.g, ring_col.b, alpha + 0.12), ring_col, 2.8)
		else:
			DrawUtil.draw_ellipse(self, Vector2(0, 4), maxf(26.0, body_size.x * 0.65), 10.5, Color(ring_col.r, ring_col.g, ring_col.b, alpha), ring_col, 2.4 if highlighted else 1.5)

	var shake_x: float = 0.0
	var pop_sc: Vector2 = Vector2.ONE
	if rummage_timer > 0.0:
		var u: float = clampf(1.0 - (rummage_timer / 0.42), 0.0, 1.0)
		shake_x = sin(u * 38.0) * (1.0 - u) * 6.0
		var pop: float = sin(u * PI) * 0.13
		pop_sc = Vector2(1.0 + pop, 1.0 - pop * 0.5)

	# 2. Check for optional external side-view sprite (res://assets/side_sprites/side_<style>.png)
	var custom_tex: Texture2D = PropSpriteLoader.get_side_sprite("side_" + prop_style)
	if custom_tex != null:
		var tw: float = float(custom_tex.get_width())
		var th: float = float(custom_tex.get_height())
		var sc: float = sprite_target_h / maxf(1.0, th)
		var dw: float = tw * sc
		var dh: float = th * sc
		DrawUtil.draw_shadow(self, Vector2(0, 4), dw * 0.44, 12.0)
		var vib_y: float = sin(st * 26.0) * (2.5 if GameState.patience_stage == 3 else 0.9) if prop_kind == "wagon" else 0.0
		var tint: Color = Color(0.62, 0.58, 0.52, 0.76) if (prop_kind == "container" and searched) else Color.WHITE
		draw_set_transform(Vector2(shake_x, 0.0), 0.0, pop_sc)
		draw_texture_rect(custom_tex, Rect2(Vector2(-dw * 0.5, -dh) + sprite_offset + Vector2(0, vib_y), Vector2(dw, dh)), false, tint)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		# 3. Hand-Inked Crooked KND Side-View 2D Cartoon Props!
		var dim_mod: Color = Color(0.66, 0.63, 0.58, 0.80) if (prop_kind == "container" and searched) else Color.WHITE
		var lift: float = (-3.0 + sin(st * 10.0) * 1.4) if (highlighted and prop_kind == "container" and not searched) else 0.0
		draw_set_transform(Vector2(shake_x, lift), 0.0, pop_sc)
		match prop_style:
			"wagon":
				_draw_side_station_wagon(st)
			"tape":
				_draw_side_duct_tape(dim_mod)
			"cooler":
				_draw_side_soda_cooler(dim_mod)
			"gizmo":
				_draw_side_gizmo_crate(dim_mod)
			"mailbox":
				_draw_side_mailbox(dim_mod)
			"workbench":
				_draw_side_workbench()
			_:
				_draw_side_cardboard_boxes(dim_mod)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_ui_overlay() -> void:
	if _ui_overlay == null:
		return

	# 1. Juicy Comic Rummage Starburst ("*RUSTLE!*" / "*CLINK!*" / "*FIZZ-POP!*")!
	if rummage_timer > 0.0:
		var dur: float = 0.42 if prop_kind == "container" else 0.32
		var u: float = clampf(1.0 - (rummage_timer / dur), 0.0, 1.0)
		var pop_y: float = -54.0 - sin(u * PI) * 14.0
		var burst_bg: Color = Color("#52e068") if rummage_has_cash else (badge_color.lightened(0.22) if prop_kind == "event" else Color("#ffd23f"))
		var pts: PackedVector2Array = PackedVector2Array()
		var spikes: int = 12
		var rx_outer: float = 52.0 + sin(u * PI) * 8.0
		var ry_outer: float = 22.0 + sin(u * PI) * 4.0
		for i in range(spikes):
			var a: float = TAU * float(i) / float(spikes)
			var mult: float = 1.0 if (i % 2 == 0) else 0.68
			pts.append(Vector2(cos(a) * rx_outer * mult, pop_y + sin(a) * ry_outer * mult))
		DrawUtil.draw_poly(_ui_overlay, pts, burst_bg, DrawUtil.INK, 2.5)
		var font: Font = ThemeDB.fallback_font
		var sz: Vector2 = font.get_string_size(rummage_word, HORIZONTAL_ALIGNMENT_CENTER, -1, 12)
		_ui_overlay.draw_string(font, Vector2(-sz.x * 0.5, pop_y + sz.y * 0.32), rummage_word, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, DrawUtil.INK)
		return

	# 2. Subtle tiny muted checkmark badge ONLY when standing right beside a searched container!
	if not can_interact():
		if _hero_nearby_searched and not GameState.modal_open:
			var c_pos: Vector2 = Vector2(0.0, -28.0)
			var pill: PackedVector2Array = PackedVector2Array([
				c_pos + Vector2(-15.0, -9.0),
				c_pos + Vector2(15.0, -9.5),
				c_pos + Vector2(14.5, 8.5),
				c_pos + Vector2(-14.5, 9.0)
			])
			DrawUtil.draw_poly(_ui_overlay, pill, Color(0.14, 0.13, 0.11, 0.68), Color(0.55, 0.60, 0.52, 0.58), 1.6)
			# Crisp tiny hand-drawn checkmark tick inside the muted badge
			var tick_col: Color = Color(0.72, 0.88, 0.72, 0.88)
			_ui_overlay.draw_line(c_pos + Vector2(-5.5, 0.5), c_pos + Vector2(-1.2, 4.8), tick_col, 2.2)
			_ui_overlay.draw_line(c_pos + Vector2(-1.2, 4.8), c_pos + Vector2(6.5, -4.2), tick_col, 2.2)
		return

	var st: float = floorf(anim_time * 12.0) / 12.0
	var bob: float = sin(st * 6.0) * 3.0

	if render_mode == "hotspot":
		if prop_kind == "door":
			var prompt_txt: String = ("[E] " + label_text) if highlighted else label_text
			var bg: Color = Color("#ffd23f") if highlighted else Color("#fffdf5")
			DrawUtil.draw_comic_label(_ui_overlay, Vector2(0, -24.0 + bob * 0.6), prompt_txt, bg, DrawUtil.INK, 11 if highlighted else 10)
		elif prop_kind == "workbench":
			var w_txt: String = ("[E] " + label_text) if highlighted else "2x4 ARMORY"
			var w_bg: Color = Color("#ffd23f") if highlighted else Color("#2ec4b6")
			var w_fg: Color = DrawUtil.INK if highlighted else Color.WHITE
			DrawUtil.draw_comic_label(_ui_overlay, Vector2(0, -82.0 + bob), w_txt, w_bg, w_fg, 11)
		elif prop_kind == "event":
			if highlighted and not GameState.modal_open:
				DrawUtil.draw_comic_label(_ui_overlay, Vector2(0, -70.0 + bob), "[E] " + label_text, Color("#ffd23f"), DrawUtil.INK, 11)
		elif highlighted and not GameState.modal_open:
			DrawUtil.draw_comic_label(_ui_overlay, Vector2(0, -68.0 + bob), "[E] " + label_text, Color("#ffd23f"), DrawUtil.INK, 11)
		return

	if prop_kind == "wagon":
		var w_prompt: String = ("[E] " + label_text) if (highlighted and not GameState.modal_open) else "WAY-BACK!"
		var badge_y: float = -maxf(122.0, sprite_target_h * 0.76) + bob
		DrawUtil.draw_comic_label(_ui_overlay, interact_offset + Vector2(-4.0, badge_y), w_prompt, Color("#ffd23f"), DrawUtil.INK, 12 if highlighted else 11)
	elif highlighted and not GameState.modal_open:
		var top_y: float = -88.0 if prop_kind == "workbench" else -58.0
		DrawUtil.draw_comic_label(_ui_overlay, Vector2(0, top_y + bob), "[E] " + label_text, Color("#ffd23f"), DrawUtil.INK, 11)
	elif prop_kind == "workbench":
		DrawUtil.draw_comic_label(_ui_overlay, Vector2(0, -84.0 + bob), "2x4 ARMORY", Color("#2ec4b6"), Color.WHITE, 10)

# Iconic ~345px Wide 1990s Wood-Paneled Family Station Wagon (Side-3/4 View with Open Way-Back Tailgate!)
func _draw_side_station_wagon(st: float) -> void:
	var vib: float = sin(st * 26.0) * (2.6 if GameState.patience_stage == 3 else 0.9)
	DrawUtil.draw_shadow(self, Vector2(8, 6), 174.0, 22.0)

	# Exhaust smoke puffs out of rear tailpipe!
	for i in range(3):
		var u: float = fmod(anim_time * 1.6 + float(i) * 0.33, 1.0)
		var puff_pos: Vector2 = Vector2(-156.0 - u * 36.0, -14.0 - u * 18.0 + vib)
		DrawUtil.draw_ellipse(self, puff_pos, 6.0 + u * 8.0, 4.5 + u * 6.0, Color(0.88, 0.88, 0.90, (1.0 - u) * 0.55))

	# Roof luggage rack + strapped vacation boxes & sleeping bag!
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-92.0, -108.0 + vib), Vector2(-38.0, -110.0 + vib),
		Vector2(-35.0, -90.0 + vib), Vector2(-95.0, -90.0 + vib)
	]), Color("#c89358"), DrawUtil.INK, 2.6)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-34.0, -106.0 + vib), Vector2(22.0, -105.0 + vib),
		Vector2(26.0, -90.0 + vib), Vector2(-34.0, -90.0 + vib)
	]), Color("#2ec4b6"), DrawUtil.INK, 2.5)
	draw_line(Vector2(-104.0, -90.0 + vib), Vector2(42.0, -90.0 + vib), Color("#cfd8df"), 3.6)
	draw_line(Vector2(-70.0, -110.0 + vib), Vector2(-62.0, -90.0 + vib), Color("#e63946"), 2.4)
	draw_line(Vector2(-4.0, -106.0 + vib), Vector2(4.0, -90.0 + vib), Color("#e63946"), 2.4)

	# Open Rear WAY-BACK Upper Glass Hatch flipped UP on left!
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-124.0, -88.0 + vib), Vector2(-172.0, -112.0 + vib),
		Vector2(-166.0, -117.0 + vib), Vector2(-118.0, -90.0 + vib)
	]), Color("#8ecae6"), DrawUtil.INK, 2.8)
	# Dark cozy Way-Back cargo interior cavity + lowered tailgate!
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-135.0, -86.0 + vib), Vector2(-108.0, -86.0 + vib),
		Vector2(-110.0, -24.0 + vib), Vector2(-142.0, -24.0 + vib)
	]), Color("#2a1d17"), DrawUtil.INK, 2.6)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-138.0, -26.0 + vib), Vector2(-174.0, -23.0 + vib),
		Vector2(-172.0, -16.0 + vib), Vector2(-136.0, -18.0 + vib)
	]), Color("#8c5830"), DrawUtil.INK, 2.6)

	# Main Cream-Beige 90s Station Wagon Steel Body Shell!
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-128.0, -90.0 + vib),
		Vector2(48.0, -90.0 + vib),
		Vector2(92.0, -56.0 + vib),
		Vector2(158.0, -48.0 + vib),
		Vector2(164.0, -18.0 + vib),
		Vector2(-138.0, -18.0 + vib),
		Vector2(-134.0, -56.0 + vib)
	]), Color("#f0e4c8"), DrawUtil.INK, 3.2)

	# Signature Faux-Woodgrain Side Paneling + Chrome Trim Molding!
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-134.0, -52.0 + vib),
		Vector2(152.0, -47.0 + vib),
		Vector2(154.0, -25.0 + vib),
		Vector2(-136.0, -25.0 + vib)
	]), Color("#8f562b"), Color("#dfe7ed"), 2.6)
	draw_line(Vector2(-126.0, -39.0 + vib), Vector2(142.0, -36.0 + vib), Color("#633718"), 2.0)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-134.0, -52.0 + vib), Vector2(152.0, -47.0 + vib),
		Vector2(154.0, -25.0 + vib), Vector2(-136.0, -25.0 + vib)
	]), Color(0, 0, 0, 0), DrawUtil.INK, 2.2)

	# Panoramic Side Windows (Way-Back window, passenger window, front door window & windshield)
	var glass: Color = Color("#7ec8e3")
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-118.0, -83.0 + vib), Vector2(-58.0, -83.0 + vib),
		Vector2(-58.0, -57.0 + vib), Vector2(-122.0, -57.0 + vib)
	]), glass, DrawUtil.INK, 2.5)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-50.0, -83.0 + vib), Vector2(4.0, -83.0 + vib),
		Vector2(4.0, -57.0 + vib), Vector2(-50.0, -57.0 + vib)
	]), glass, DrawUtil.INK, 2.5)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(12.0, -83.0 + vib), Vector2(45.0, -83.0 + vib),
		Vector2(82.0, -56.0 + vib), Vector2(12.0, -57.0 + vib)
	]), glass, DrawUtil.INK, 2.5)
	# Glass reflection slashes
	draw_line(Vector2(-98.0, -79.0 + vib), Vector2(-84.0, -61.0 + vib), Color(1, 1, 1, 0.55), 2.5)
	draw_line(Vector2(26.0, -79.0 + vib), Vector2(44.0, -61.0 + vib), Color(1, 1, 1, 0.55), 2.5)

	# Door seams, chrome handles, red taillight & glowing yellow headlight!
	draw_line(Vector2(-54.0, -83.0 + vib), Vector2(-54.0, -24.0 + vib), DrawUtil.INK, 2.2)
	draw_line(Vector2(8.0, -83.0 + vib), Vector2(8.0, -24.0 + vib), DrawUtil.INK, 2.2)
	draw_line(Vector2(-44.0, -49.0 + vib), Vector2(-32.0, -49.0 + vib), Color("#fffdf5"), 2.8)
	draw_line(Vector2(18.0, -49.0 + vib), Vector2(30.0, -49.0 + vib), Color("#fffdf5"), 2.8)
	# Taillight & Headlight + Chrome Bumpers
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-139.0, -48.0 + vib), Vector2(-131.0, -48.0 + vib),
		Vector2(-131.0, -28.0 + vib), Vector2(-139.0, -28.0 + vib)
	]), Color("#e63946"), DrawUtil.INK, 2.2)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(154.0, -44.0 + vib), Vector2(165.0, -42.0 + vib),
		Vector2(165.0, -29.0 + vib), Vector2(154.0, -29.0 + vib)
	]), Color("#ffe66d"), DrawUtil.INK, 2.2)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(154.0, -24.0 + vib), Vector2(171.0, -24.0 + vib),
		Vector2(170.0, -14.0 + vib), Vector2(152.0, -14.0 + vib)
	]), Color("#d8e2e8"), DrawUtil.INK, 2.4)

	# Chunky Black Tires + Chrome Hubcaps!
	for wx: float in [-78.0, 102.0]:
		DrawUtil.draw_ellipse(self, Vector2(wx, -12.0 + vib * 0.3), 25.0, 23.0, Color("#1f1c1a"), DrawUtil.INK, 3.0)
		DrawUtil.draw_ellipse(self, Vector2(wx, -12.0 + vib * 0.3), 13.0, 12.0, Color("#d8e2e8"), DrawUtil.INK, 2.2)
		draw_circle(Vector2(wx, -12.0 + vib * 0.3), 4.5, Color("#8d99ae"))

func _draw_side_duct_tape(mod: Color) -> void:
	DrawUtil.draw_shadow(self, Vector2(0, 3), 20.0, 7.0)
	# Loose torn silver tape tail lying on ground
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(6.0, -4.0), Vector2(24.0, -2.0), Vector2(21.0, 3.5), Vector2(4.0, 2.0)
	]), Color("#aeb9c2") * mod, DrawUtil.INK, 2.2)
	# Thick 3/4 silver Duct Tape cylinder + hollow cardboard inner ring
	DrawUtil.draw_ellipse(self, Vector2(0, -16.0), 17.5, 16.5, Color("#c3ced6") * mod, DrawUtil.INK, 2.8)
	DrawUtil.draw_ellipse(self, Vector2(0, -16.0), 8.2, 7.6, Color("#9e7246") * mod, DrawUtil.INK, 2.4)
	DrawUtil.draw_ellipse(self, Vector2(0, -16.0), 5.2, 4.8, Color("#2b211a") * mod, DrawUtil.INK, 1.8)

func _draw_side_soda_cooler(mod: Color) -> void:
	DrawUtil.draw_shadow(self, Vector2(0, 4), 30.0, 10.0)
	# Crooked 90s Red Insulated Cooler Body
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-25.0, -32.0), Vector2(25.0, -31.0),
		Vector2(23.0, -1.0), Vector2(-23.0, -1.0)
	]), Color("#e63946") * mod, DrawUtil.INK, 2.8)
	# Ice & glowing green Fizz cans peeking out under cracked white lid!
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-21.0, -37.0), Vector2(21.0, -36.0),
		Vector2(23.0, -30.0), Vector2(-23.0, -31.0)
	]), Color("#a8ebff") * mod, DrawUtil.INK, 2.0)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-11.0, -43.0), Vector2(-2.0, -43.0), Vector2(-2.0, -33.0), Vector2(-11.0, -33.0)
	]), Color("#52e068") * mod, DrawUtil.INK, 2.2)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(4.0, -41.5), Vector2(13.0, -42.5), Vector2(13.5, -32.5), Vector2(4.5, -32.5)
	]), Color("#52e068") * mod, DrawUtil.INK, 2.2)
	# Tilted white hinged cooler lid + side handles
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-27.0, -44.0), Vector2(26.0, -38.5),
		Vector2(25.0, -32.5), Vector2(-27.5, -37.5)
	]), Color("#fffdf5") * mod, DrawUtil.INK, 2.6)
	draw_line(Vector2(-16.0, -17.0), Vector2(16.0, -16.5), Color("#fffdf5") * mod, 3.2)

func _draw_side_cardboard_boxes(mod: Color) -> void:
	DrawUtil.draw_shadow(self, Vector2(0, 4), 32.0, 10.5)
	# Bottom big crooked cardboard box + duct-tape seam
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-26.0, -29.0), Vector2(18.0, -30.0),
		Vector2(20.0, -1.0), Vector2(-25.0, -1.0)
	]), Color("#c89358") * mod, DrawUtil.INK, 2.8)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(18.0, -30.0), Vector2(29.0, -25.0),
		Vector2(28.0, 1.0), Vector2(20.0, -1.0)
	]), Color("#a87742") * mod, DrawUtil.INK, 2.6)
	draw_line(Vector2(-25.0, -16.0), Vector2(19.0, -16.5), Color("#bfc9d1") * mod, 3.4)
	# Top tilted smaller fort box with open flaps
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-17.0, -49.0), Vector2(14.0, -46.5),
		Vector2(13.0, -28.5), Vector2(-18.0, -29.5)
	]), Color("#d9a566") * mod, DrawUtil.INK, 2.6)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-17.0, -49.0), Vector2(-25.0, -56.0),
		Vector2(-8.0, -54.0), Vector2(-3.0, -48.0)
	]), Color("#e6b67a") * mod, DrawUtil.INK, 2.2)

func _draw_side_gizmo_crate(mod: Color) -> void:
	DrawUtil.draw_shadow(self, Vector2(0, 4), 26.0, 9.0)
	# Telescopic silver antenna sticking out top!
	draw_line(Vector2(10.0, -34.0), Vector2(21.0, -58.0), Color("#cfd8df") * mod, 2.8)
	draw_circle(Vector2(21.0, -58.0), 3.2, Color("#ff595e") * mod)
	# Chunky 90s Yellow & Teal Boombox/Walkman Gizmo Case
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-23.0, -34.0), Vector2(23.0, -35.0),
		Vector2(22.0, -2.0), Vector2(-22.0, -1.0)
	]), Color("#ffd23f") * mod, DrawUtil.INK, 2.8)
	DrawUtil.draw_ellipse(self, Vector2(-11.0, -17.0), 7.5, 7.5, Color("#2a2421") * mod, DrawUtil.INK, 2.2)
	DrawUtil.draw_ellipse(self, Vector2(11.0, -17.0), 7.5, 7.5, Color("#2a2421") * mod, DrawUtil.INK, 2.2)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-4.0, -24.0), Vector2(4.0, -24.0), Vector2(4.0, -12.0), Vector2(-4.0, -12.0)
	]), Color("#4cc9f0") * mod, DrawUtil.INK, 2.0)

func _draw_side_mailbox(mod: Color) -> void:
	DrawUtil.draw_shadow(self, Vector2(0, 3), 18.0, 7.0)
	# Crooked wooden 4x4 mailbox post
	DrawUtil.draw_knd_plank(self, Rect2(-4.5, -42.0, 9.5, 43.0), 0.6, Color("#9e6b3b") * mod, DrawUtil.INK, 2.6, false)
	# Curved-arch blue-steel suburban US Mailbox!
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-20.0, -40.0), Vector2(-19.0, -56.0),
		Vector2(-11.0, -63.0), Vector2(13.0, -62.0),
		Vector2(21.0, -54.0), Vector2(20.0, -39.0)
	]), Color("#3d6fa8") * mod, DrawUtil.INK, 2.8)
	# Bright red mail flag flipped UP!
	draw_line(Vector2(4.0, -48.0), Vector2(4.0, -72.0), Color("#e63946") * mod, 3.0)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(4.0, -72.0), Vector2(15.0, -70.0), Vector2(14.0, -63.0), Vector2(4.0, -64.0)
	]), Color("#e63946") * mod, DrawUtil.INK, 2.0)

func _draw_side_workbench() -> void:
	DrawUtil.draw_shadow(self, Vector2(0, 5), 56.0, 13.0)
	# Sawhorse legs
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-44.0, -42.0), Vector2(-36.0, -42.0), Vector2(-46.0, 0.0), Vector2(-53.0, 0.0)
	]), Color("#8f5c30"), DrawUtil.INK, 2.5)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(36.0, -42.0), Vector2(44.0, -42.0), Vector2(53.0, 0.0), Vector2(46.0, 0.0)
	]), Color("#8f5c30"), DrawUtil.INK, 2.5)
	# Pegboard backing with blueprint & wrench
	DrawUtil.draw_crooked_box(self, Rect2(-46.0, -86.0, 92.0, 44.0), 1.8, Color("#6e4b2a"), DrawUtil.INK, 2.8)
	DrawUtil.draw_crooked_box(self, Rect2(-36.0, -79.0, 38.0, 26.0), 1.4, Color("#2b7bba"), Color("#fffdf5"), 1.8)
	# Thick 2x4 timber tabletop + red vice clamp + green fizz bottle
	DrawUtil.draw_knd_plank(self, Rect2(-54.0, -46.0, 108.0, 11.0), 1.2, Color("#c78e52"), DrawUtil.INK, 2.8, true)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-40.0, -56.0), Vector2(-26.0, -56.0), Vector2(-26.0, -45.0), Vector2(-40.0, -45.0)
	]), Color("#e63946"), DrawUtil.INK, 2.2)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(24.0, -61.0), Vector2(33.0, -61.0), Vector2(34.0, -45.0), Vector2(23.0, -45.0)
	]), Color("#52e068"), DrawUtil.INK, 2.2)
