extends RefCounted
# Local telemetry. This object neither dispatches network messages nor applies damage.
const PH = GamemodeManager.PHASE
const MAX_VIEW := 250
const PARTS := {"hips":"таз", "tummy":"живот", "midsection":"корпус", "shoulders":"плечи", "head":"голова",
	"upper_arm_L":"левое плечо", "forearm_L":"левое предплечье", "hand_L":"левая кисть",
	"upper_arm_R":"правое плечо", "forearm_R":"правое предплечье", "hand_R":"правая кисть",
	"thigh_L":"левое бедро", "shin_L":"левая голень", "foot_L":"левая стопа",
	"thigh_R":"правое бедро", "shin_R":"правая голень", "foot_R":"правая стопа"}
var d: Node
var enabled := true
var rows: Array = []
var totals := {}
var pending := {}
var weapon_ids := {}
var seq := 0
var dirty := true
var elapsed := 0.0
var focus_id := 0
var selected := -1
var switcher: CheckBox
var search: LineEdit
var view: ItemList
var summary: Label
var detail: Label
var status: Label
var focus_button: Button
var series_button: Button
var shown: Dictionary = {}

func start(owner: Node) -> void:
	d = owner
	if Network.has_signal("juggernaut_verified"):
		Network.connect("juggernaut_verified", remote)

func stop() -> void:
	if Network.has_signal("juggernaut_verified") and Network.is_connected("juggernaut_verified",remote):
		Network.disconnect("juggernaut_verified",remote)
	finish_all()
	d = null

func new_round() -> void:
	finish_all()
	totals.clear()
	dirty = true

func configure(cfg: ConfigFile) -> void:
	enabled = cfg.get_value("host_feed", "hitlog.log", true) == true
	if is_instance_valid(switcher):
		switcher.set_pressed_no_signal(enabled)

func _active() -> bool:
	return enabled and Network.is_host and is_instance_valid(d) and is_instance_valid(d.gm) and not d.game_ended and d.gm.current_phase == PH.INGAME

func _node(bone: HumanBone, path: Variant) -> Node:
	if not (path is String or path is NodePath) or str(path).is_empty():
		return null
	var p := NodePath(path)
	if p.is_absolute() and not bone.is_inside_tree():
		return null
	return bone.get_node_or_null(p)

func _weapon(cause: Node) -> String:
	# Require a causal link. The equipped class or a gun seen after impact isn't evidence.
	var obj := cause
	for i in 4:
		if not is_instance_valid(obj) or obj is Human or obj is Player:
			break
		if obj is Weapon or (obj is RigidBody3D and "id" in obj and obj.id is String):
			var path := obj.scene_file_path
			if not path.is_empty() and not weapon_ids.has(path):
				weapon_ids[path] = ""
				for ident in Globals.object_list:
					var scene = Globals.object_list[ident]
					if scene is PackedScene and scene.resource_path == path:
						weapon_ids[path] = str(ident)
						break
			return weapon_ids.get(path, "")
		obj = obj.get_parent()
	return ""

func _range(origin: Node, bone: HumanBone) -> Variant:
	if not is_instance_valid(origin) or not origin is Node3D or not origin.is_inside_tree() or not bone.is_inside_tree():
		return null
	var meters: float = origin.global_position.distance_to(bone.global_position)
	return snappedf(meters,0.1) if is_finite(meters) else null

func _distance(id: int, bone: HumanBone) -> Variant:
	if id <= 0 or not bone.is_inside_tree() or not is_instance_valid(Globals.main):
		return null
	var attacker = Globals.get_human_by_id(id)
	if not is_instance_valid(attacker) or not is_instance_valid(attacker.hips):
		return null
	return _range(attacker.hips,bone)

func _valid(bone: HumanBone, args: Array) -> bool:
	if not _active() or not is_instance_valid(bone) or not is_instance_valid(bone.human):
		return false
	var h = bone.human
	if h.id <= 0 or not h.alive or h.protected or args.is_empty() or not (args[0] is int or args[0] is float):
		return false
	if args.size()>3 and (not args[3] is int or args[3] <= 1):
		return false
	return is_finite(float(args[0])) and args[0] > 0.0

func _capture(bone: HumanBone, args: Array, sender: int, hp: bool, before: float) -> Dictionary:
	var h: Human = bone.human
	var source := _node(bone,args[2]) if args.size()>2 else null
	var cause := _node(bone,args[4]) if args.size()>4 else null
	var id: int = 0
	if source is Player and source.id > 0:
		id = source.id
	var mismatch := sender > 0 and id > 0 and sender != id
	var now := Time.get_ticks_msec()
	var part := str(bone.name)
	var kind := int(args[1]) if args.size()>1 and args[1] is int else int(HumanBone.DAMAGETYPE.SHARP)
	var type_name = HumanBone.DAMAGETYPE.find_key(kind)
	seq += 1
	var record := {"n":seq,"at":Time.get_datetime_string_from_system(false,true),"tick_ms":now,"round":d.host_feed.round_no,
		"attacker_id":str(id),"attacker":d.host_feed._name(id),"victim_id":str(h.id),"victim":d.host_feed._name(h.id),
		"sender_id":str(sender),"different_sender":mismatch,"bone":part,"head":bone.is_head or part=="head",
		"kind":str(type_name) if type_name!=null else str(kind),"weapon":_weapon(cause),"distance_m":_distance(id,bone),
		"requested":float(args[0]),"actual":null,"pool":"HP" if hp else "blood","before":before,"after":null}
	return {"row":record,"body":weakref(h),"bone_id":bone.get_instance_id(),"frame":Engine.get_process_frames()}

func _pool(h: Human) -> Variant:
	if not is_instance_valid(h) or not is_instance_valid(d):
		return null
	if h.team == d.JUGG:
		var state: Dictionary = d.boss_hp.get(h.id,{})
		if state.is_empty() or state.body != h:
			return null
		return float(state.hp)
	return clampf(h.blood,0.0,100.0)

# A verified inbound event is a hint until a before/after measurement exists.
# Coalesce a synchronous echo into the local callback, never coalesce two local hits.
func remote(node: Node, method: String, all_args: Array) -> void:
	if method != "RPC_take_damage" or not node is HumanBone or all_args.size()<2 or not _active():
		return
	if not all_args[0] is int or all_args[0]<=0 or all_args[0]==Network.steam_id:
		return
	var args := all_args.slice(1)
	if not _valid(node,args):
		return
	var h: Human = node.human
	var key := h.get_instance_id()
	finish(h)
	var before = _pool(h)
	if before == null:
		return
	var entry := _capture(node,args,all_args[0],h.team==d.JUGG,before)
	pending[key] = entry
	_deferred_finish.call_deferred(key,entry.row.n)

func _deferred_finish(key: int, token: int) -> void:
	if not is_instance_valid(d) or not pending.has(key) or pending[key].row.n != token:
		return
	var entry: Dictionary = pending[key]
	pending.erase(key)
	_finish(entry,_pool(entry.body.get_ref()))

func begin_local(bone: HumanBone, args: Array) -> void:
	if not _valid(bone,args):
		return
	var h: Human = bone.human
	var key := h.get_instance_id()
	var before = _pool(h)
	if before == null:
		return
	var sender := 0
	if pending.has(key):
		var prev: Dictionary = pending[key]
		if not prev.get("local",false) and prev.row.sender_id != "0" and prev.frame == Engine.get_process_frames() and prev.bone_id == bone.get_instance_id() and prev.row.before == before and prev.row.requested == float(args[0]):
			sender = int(prev.row.sender_id)
			pending.erase(key)
		else:
			finish(h)
	var entry := _capture(bone,args,sender,h.team==d.JUGG,before)
	entry.local = true
	pending[key] = entry

func finish(h: Human) -> void:
	if not is_instance_valid(h):
		return
	var key := h.get_instance_id()
	if pending.has(key):
		var entry: Dictionary = pending[key]
		pending.erase(key)
		_finish(entry,_pool(h))

func finish_all() -> void:
	for entry in pending.values():
		_finish(entry,_pool(entry.body.get_ref()))
	pending.clear()

func _finish(entry: Dictionary, after: Variant) -> void:
	if not enabled or not Network.is_host or not is_instance_valid(d):
		return
	var row: Dictionary = entry.row
	if after != null and is_finite(float(after)):
		row.after = after
		# No net change on a remote report alone is not proof of a zero-damage hit.
		if entry.get("local",false) or after < row.before:
			row.actual = maxf(0.0,float(row.before)-float(after))
	row.origin = "host" if entry.get("local",false) else "remote"
	_summarize(row)
	rows.push_front(row)
	if rows.size() > MAX_VIEW:
		rows.pop_back()
	d.host_feed.queue_line(2,JSON.stringify(row))
	dirty = true

func _summarize(row: Dictionary) -> void:
	row.hs_pct = null
	row.unique_1s = 0
	row.series = false
	if row.attacker_id == "0" or row.attacker_id==row.victim_id or row.actual==null or row.actual<=0.0:
		return
	var stat: Dictionary = totals.get(row.attacker_id,{"hits":0,"heads":0,"targets":{}})
	stat.hits += 1
	if row.head:
		stat.heads += 1
	for victim in stat.targets.keys():
		if row.tick_ms - stat.targets[victim] >= 1000:
			stat.targets.erase(victim)
	stat.targets[row.victim_id] = row.tick_ms
	row.unique_1s = stat.targets.size()
	row.hs_pct = snappedf(100.0 * stat.heads / float(stat.hits),0.1)
	row.series = row.unique_1s >= 3
	totals[row.attacker_id] = stat


func mount(box: VBoxContainer) -> void:
	var header := HBoxContainer.new()
	box.add_child(header)
	switcher = CheckBox.new()
	switcher.text = "Запись HitLog"
	switcher.add_theme_font_size_override("font_size",13)
	switcher.button_pressed = enabled
	switcher.toggled.connect(_toggle)
	header.add_child(switcher)
	summary = d._page_label(header,"",12)
	summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	summary.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	summary.add_theme_color_override("font_color",Color("ffbc88"))
	var bar := HBoxContainer.new()
	box.add_child(bar)
	search = LineEdit.new()
	search.placeholder_text = "Ник, ID, оружие, часть тела"
	search.clear_button_enabled = true
	search.max_length = 64
	search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search.size_flags_stretch_ratio = 2.5
	search.add_theme_font_size_override("font_size",13)
	search.text_changed.connect(_filter)
	bar.add_child(search)
	series_button = d._panel_button(bar,"Серии",_series)
	series_button.toggle_mode = true
	series_button.tooltip_text = "От трёх разных целей за скользящую секунду. Не доказательство нарушения."
	focus_button = d._panel_button(bar,"По стрелку",_focus)
	focus_button.tooltip_text = "Фильтр по точному ID атакующего в выбранной строке"
	view = ItemList.new()
	view.custom_minimum_size = Vector2(0,195)
	view.add_theme_font_size_override("font_size",13)
	view.allow_reselect = true
	view.item_selected.connect(_select)
	box.add_child(view)
	detail = d._page_label(box,"",13)
	detail.custom_minimum_size.y = 92
	status = d._page_label(box,"",12)
	status.add_theme_color_override("font_color",Color("ffbc88"))
	var actions := HBoxContainer.new()
	box.add_child(actions)
	d._panel_button(actions,"Папка логов",d.host_feed.open_logs)
	d._panel_button(actions,"Сброс фильтров",_reset_filters)
	d._panel_button(actions,"Очистить экран",_clear).tooltip_text = "Не удаляет файл и не сбрасывает статистику раунда."
	refresh()

func tick(dt: float) -> void:
	elapsed += dt
	if elapsed >= 0.18 and dirty and is_instance_valid(view) and view.is_visible_in_tree():
		refresh()

func _toggle(state: bool) -> void:
	finish_all()
	enabled = state
	d.host_feed.flush()
	if not d._save_tweaks():
		d.host_feed.io_error = "Не удалось сохранить настройку HitLog"
	refresh()

func _reset_filters() -> void:
	focus_id = 0
	selected = -1
	search.clear()
	series_button.set_pressed_no_signal(false)
	refresh()

func _clear() -> void:
	rows.clear()
	_reset_filters()

func _focus() -> void:
	focus_id = int(shown.get("attacker_id","0")) if focus_id == 0 else 0
	selected = -1
	refresh()

func _filter(_text: String) -> void:
	selected = -1
	refresh()

func _series() -> void:
	selected = -1
	refresh()

func _zone(row: Dictionary) -> String:
	return PARTS.get(row.bone,row.bone)

func _loss(row: Dictionary) -> String:
	return "—" if row.actual == null else "%.1f" % row.actual

func _short(row: Dictionary) -> String:
	var mark := "СЕРИЯ  " if row.series else ""
	return "%s  %s%s → %s  ·  %s  ·  %s" % [row.at.right(8),mark,row.attacker.left(12),row.victim.left(12),_zone(row),_loss(row)]

func _full(row: Dictionary) -> String:
	var gun: String = row.weapon if row.weapon != "" else "—"
	var dist := "—" if row.distance_m == null else "%.1f м" % row.distance_m
	var hs := "—" if row.hs_pct == null else "%.1f%%" % row.hs_pct
	var unit := "HP" if row.pool == "HP" else "крови"
	var link := "  ·  отправитель: " + str(row.sender_id) if row.sender_id != "0" else ""
	var who: String = row.attacker_id if row.attacker_id != "0" else "—"
	return ("%s [%s] → %s [%s]\n" % [row.attacker,who,row.victim,row.victim_id]
		+ "%s  ·  урон: %s %s  ·  %s  ·  %s  ·  %s\n" % [_zone(row),_loss(row),unit,gun,dist,row.kind]
		+ "В голову: %s  ·  целей за 1 с: %d  ·  раунд %d" % [hs,row.unique_1s,row.round] + link)

func _select(idx: int) -> void:
	shown = view.get_item_metadata(idx)
	selected = shown.n
	detail.text = _full(shown)
	focus_button.disabled = focus_id == 0 and shown.attacker_id == "0"

func refresh() -> void:
	if not is_instance_valid(view):
		return
	elapsed = 0.0
	dirty = false
	var pos := view.get_v_scroll_bar().value
	view.clear()
	var current := -1
	var q := search.text.strip_edges()
	for row in rows:
		if focus_id != 0 and row.attacker_id != str(focus_id):
			continue
		if series_button.button_pressed and not row.series:
			continue
		if not q.is_empty() and (_full(row)+" "+row.bone).findn(q)<0:
			continue
		var i := view.add_item(_short(row))
		view.set_item_metadata(i,row)
		view.set_item_tooltip(i,_full(row))
		if row.series or row.head:
			view.set_item_custom_fg_color(i,Color("ffad70") if row.series else Color("a4d9ff"))
		if row.n == selected:
			current=i
	focus_button.text = "Все игроки" if focus_id!=0 else "По стрелку"
	summary.text = "%d / %d  ·  голова — голубой, серия — оранжевый" % [view.item_count,rows.size()]
	if view.item_count > 0:
		var i := maxi(current,0)
		view.select(i)
		shown = view.get_item_metadata(i)
		detail.text = _full(shown)
		view.get_v_scroll_bar().value = pos if current >= 0 else 0.0
	else:
		shown = {}
		detail.text = "Здесь появятся попадания с начала боя." if rows.is_empty() else "Нет совпадений. Сбрось фильтры, чтобы увидеть все записи."
	focus_button.disabled = focus_id == 0 and shown.get("attacker_id","0")=="0"
	status.text = "hitlog.log  ·  " + ("запись включена" if enabled else "пауза") + "  ·  только хост  ·  без наказаний"
	if not d.host_feed.io_error.is_empty():
		status.text = d.host_feed.io_error
