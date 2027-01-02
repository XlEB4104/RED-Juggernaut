extends RefCounted

const Rules = preload("res://mods/Juggernaut/ac225_flags.gd")
const PH = GamemodeManager.PHASE
const PARTS = {"head":"голова", "armL":"левая рука", "armR":"правая рука", "legL":"левая нога", "legR":"правая нога"}
const DIR = "user://Juggernaut"
const LOGS = ["ac225.log", "injuries.log", "hitlog.log"]
const LIMIT = 2 * 1024 * 1024
const PAGE = 6
var director: Node
var rules := Rules.new()
var streams := [[], []]
var outbox := [[], [], []]
var enabled := [true, true]
var last_flags := {}
var bodies := {}
var runs := {}
var clock := 0.0
var flush_clock := 0.0
var round_no := 0
var dirty := true
var io_error := ""
var switches := []
var tabs := []
var label: Label
var listing: ItemList
var detail: Label
var filter: LineEdit
var active := 0
var serial := 0
var selected := -1
var missed := [0, 0, 0]

func start(owner: Node) -> void:
	director = owner
	rules.net = Network
	rules.globals = Globals
	if Network.has_signal("juggernaut_verified"):
		Network.connect("juggernaut_verified", observe)
	else:
		io_error = "Обнови host_network.gd: отправители недоступны"

func stop() -> void:
	if Network.has_signal("juggernaut_verified") and Network.is_connected("juggernaut_verified", observe):
		Network.disconnect("juggernaut_verified", observe)
	flush()
	director = null

func read_options(cfg: ConfigFile) -> void:
	for i in 2:
		enabled[i] = cfg.get_value("host_feed", LOGS[i], true) == true
		if switches.size() > i:
			switches[i].set_pressed_no_signal(enabled[i])

func write_options(cfg: ConfigFile) -> void:
	for i in 2:
		cfg.set_value("host_feed", LOGS[i], enabled[i])

func reset_round() -> void:
	bodies.clear()
	runs.clear()
	last_flags.clear()
	flush()

func begin(humans: Array) -> void:
	reset_round()
	round_no += 1
	if Network.is_host and enabled[1]:
		for h in humans:
			if h is Human and h.id > 0 and h.alive:
				_track(h)

func _clean(txt: String) -> String:
	var clean := ""
	for i in mini(txt.length(), 128):
		var c := txt.unicode_at(i)
		if c >= 32 and c != 127 and not (c >= 0x2028 and c <= 0x202e) and not (c >= 0x2066 and c <= 0x2069):
			clean += txt[i]
	return clean.strip_edges()

func _name(id: int) -> String:
	if id <= 0:
		return "не установлен"
	var nick := _clean(str(director._name_of(id))).left(24)
	return nick if nick != "" else "#" + str(id)

func _push(channel: int, actor: int, target: int, note: String, tag: String, now: int) -> void:
	if not Network.is_host or not enabled[channel]:
		return
	if channel == 0:
		var key := str(actor) + ":" + tag + ":" + str(target)
		if now - int(last_flags.get(key, -5000)) < 1000:
			return
		if last_flags.size() >= 512:
			last_flags.clear()
		last_flags[key] = now
	var stamp := Time.get_datetime_string_from_system(false, true)
	var sender := "Juggernaut" if tag == "role" else _name(actor)
	var victim := _name(target) if target > 0 else ""
	var line := sender + (" → " + victim if target > 0 else "") + "  ·  " + _clean(note)
	serial += 1
	var row := {"n":serial, "at":stamp, "round":round_no, "tag":tag, "sender_id":str(actor), "sender":sender, "victim_id":str(target), "victim":victim, "detail":_clean(note)}
	var full := line + "\nID: " + (str(actor) if actor > 0 else "—") + ("  →  " + str(target) if target > 0 else "")
	var stream: Array = streams[channel]
	var preview := line
	if channel == 1:
		var mark := "СЕРИЯ  " if "СЕРИЯ" in note else ""
		preview = mark + sender.left(16) + " → " + victim.left(16) + "  ·  " + note.get_slice(" · ",0)
	stream.push_front({"n":serial,"short":stamp.right(8) + "   " + preview,"full":full,"tag":tag,"actor":actor,"target":target})
	if stream.size() > 200:
		stream.pop_back()
	queue_line(channel,JSON.stringify(row))
	dirty = true

func queue_line(channel: int, line: String) -> void:
	if outbox[channel].size() >= 512:
		flush()
	if outbox[channel].size() < 512:
		outbox[channel].append(line)
	else:
		missed[channel] += 1

func flush() -> void:
	if outbox[0].is_empty() and outbox[1].is_empty() and outbox[2].is_empty():
		return
	var folder := ProjectSettings.globalize_path(DIR)
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		io_error = "Не удалось создать каталог логов"
		return
	for i in LOGS.size():
		if outbox[i].is_empty():
			continue
		var path := folder.path_join(LOGS[i])
		var file := FileAccess.open(path, FileAccess.READ_WRITE if FileAccess.file_exists(path) else FileAccess.WRITE)
		if file != null and file.get_length() >= LIMIT:
			file.close()
			var backup := path + ".1"
			if FileAccess.file_exists(backup) and DirAccess.remove_absolute(backup) != OK:
				io_error = "Ошибка ротации: " + LOGS[i]
				continue
			if DirAccess.rename_absolute(path, backup) != OK:
				io_error = "Ошибка ротации: " + LOGS[i]
				continue
			file = FileAccess.open(path, FileAccess.WRITE)
		if file == null:
			io_error = "Не удалось открыть " + LOGS[i]
			continue
		file.seek_end()
		if missed[i] > 0:
			file.store_line(JSON.stringify({"skipped":missed[i]}))
		file.store_line("\n".join(outbox[i]))
		file.flush()
		var status := file.get_error()
		file.close()
		if status != OK:
			io_error = "Ошибка записи: " + LOGS[i]
			continue
		missed[i] = 0
		outbox[i].clear()

func _track(h: Human) -> Dictionary:
	var key := h.get_instance_id()
	if not bodies.has(key):
		bodies[key] = {"seen":h.severed_groups.duplicate(),"pending":{},"local":{},"hits":{},"ref":weakref(h)}
	return bodies[key]

func expected(h: Human, part: String, why: String) -> void:
	if Network.is_host and enabled[1] and is_instance_valid(h) and h.id > 0:
		var state := _track(h)
		state.local[part] = [Time.get_ticks_msec()+2300,why]

func _hint(cache: Dictionary, part: String, id: int, now: int) -> void:
	var prev: Array = cache.get(part, [])
	if not prev.is_empty() and now - prev[0] <= 350 and prev[1] != id:
		id = 0
	cache[part] = [now,id]

func _area(bone: HumanBone) -> String:
	var n := str(bone.name).to_lower()
	if n == "head":
		return "head"
	var side := "L" if n.ends_with("_l") else ("R" if n.ends_with("_r") else "")
	if side != "":
		if "arm" in n or "hand" in n:
			return "arm" + side
		if "thigh" in n or "shin" in n or "foot" in n or "leg" in n:
			return "leg" + side
	return ""

# Use only the sender supplied by the native read path. Never take a claimed killer as the sender.
func observe(node: Node, method: String, args: Array) -> void:
	if not Network.is_host or not is_instance_valid(director) or not is_instance_valid(director.gm) or not is_instance_valid(node):
		return
	if args.is_empty() or not args[0] is int or args[0] <= 0 or args[0] == Network.steam_id:
		return
	var phase: int = director.gm.current_phase
	if phase not in [PH.SETUP,PH.INGAME] or director.game_ended:
		return
	var sender: int = args[0]
	var h: Human = node if node is Human else (node.human if node is HumanBone else null)
	var victim: int = h.id if is_instance_valid(h) else 0
	var now := Time.get_ticks_msec()
	if enabled[1] and phase == PH.INGAME and victim > 0 and h.alive and args.size() > 1:
		if node is Human and method == "RPC_sever_limb" and args[1] is String and PARTS.has(args[1]):
			var state := _track(h)
			if not h.severed_groups.get(args[1], true):
				_hint(state.pending, args[1], sender, now)
		elif node is HumanBone and method == "RPC_take_damage" and (args[1] is float or args[1] is int) and args[1] > 0:
			var zone := _area(node)
			if zone != "":
				_hint(_track(h).hits, zone, sender, now)
	if enabled[0]:
		var reason := rules.inspect_event(node, method, args, phase)
		if not reason.is_empty():
			_push(0, sender, victim, _reason_ru(reason), "AC225/" + method.left(64), now)

func _lost(state: Dictionary, h: Human, part: String, now: int) -> void:
	var direct: Array = state.pending.get(part, [])
	var own: Array = state.local.get(part, [])
	var hit: Array = state.hits.get(part, [])
	var sender := 0
	var why := "источник неизвестен"
	var tag := "unknown"
	if not own.is_empty() and now <= own[0]:
		why = "режим · " + str(own[1])
		tag = "role"
	elif not direct.is_empty() and now - direct[0] <= 350:
		sender = direct[1]
		why = "отправитель события" if sender > 0 else "несколько отправителей"
		tag = "event" if sender > 0 else "ambiguous"
	elif not hit.is_empty() and now - hit[0] <= 250:
		sender = hit[1]
		why = "недавний удар, связь не доказана" if sender > 0 else "удары от нескольких игроков"
		tag = "hit_hint" if sender > 0 else "ambiguous"
	if sender > 0 and sender != h.id:
		var recent: Dictionary = runs.get(sender, {})
		for other in recent.keys():
			if now - recent[other] > 3000:
				recent.erase(other)
		recent[h.id] = now
		runs[sender] = recent
		if recent.size() >= 3:
			why = "СЕРИЯ · целей: %d за 3 с · " % recent.size() + why
	elif sender == h.id:
		why = "сообщил сам пострадавший"
	_push(1, sender, h.id, PARTS[part] + " · " + why, tag, now)
	state.pending.erase(part)
	state.local.erase(part)
	state.hits.erase(part)

func sample(h: Human, now: int) -> void:
	if not Network.is_host or not enabled[1] or not is_instance_valid(h) or h.id <= 0:
		return
	var state := _track(h)
	for part in PARTS:
		var lost: bool = h.severed_groups.get(part, false)
		if lost and not state.seen.get(part, true):
			_lost(state,h,part,now)
		state.seen[part] = lost

func tick(delta: float) -> void:
	if not Network.is_host:
		return
	clock += delta
	flush_clock += delta
	if clock < 0.08:
		return
	clock = 0.0
	if enabled[1] and director.gm.current_phase == PH.INGAME and not director.game_ended:
		var now := Time.get_ticks_msec()
		for h in Globals.get_all_humans():
			if h is Human and h.alive:
				sample(h, now)
		for key in bodies.keys():
			if bodies[key].ref.get_ref() == null:
				bodies.erase(key)
	if flush_clock >= 1.0:
		flush_clock = 0.0
		flush()
	if dirty and is_instance_valid(listing) and listing.is_visible_in_tree():
		refresh()


func mount(box: VBoxContainer) -> void:
	director._admin_header(box, "AC 225   /   ТОЛЬКО НАБЛЮДЕНИЕ")
	var row := HBoxContainer.new()
	box.add_child(row)
	for i in 2:
		var toggle := CheckBox.new()
		toggle.text = ["Флаги AC 225", "Журнал травм"][i]
		toggle.add_theme_font_size_override("font_size",13)
		toggle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		toggle.button_pressed = enabled[i]
		toggle.toggled.connect(_toggle.bind(i))
		row.add_child(toggle)
		switches.append(toggle)
	var bar := HBoxContainer.new()
	box.add_child(bar)
	for i in 2:
		var button: Button = director._panel_button(bar,"",choose.bind(i))
		button.toggle_mode = true
		tabs.append(button)
	filter = LineEdit.new()
	filter.add_theme_font_size_override("font_size",13)
	filter.placeholder_text = "Поиск по нику, ID или событию"
	filter.clear_button_enabled = true
	filter.max_length = 64
	filter.text_changed.connect(_filter)
	box.add_child(filter)
	listing = ItemList.new()
	listing.custom_minimum_size = Vector2(0,186)
	listing.add_theme_font_size_override("font_size",13)
	listing.item_selected.connect(_select)
	listing.allow_reselect = true
	box.add_child(listing)
	detail = director._page_label(box,"",13)
	detail.custom_minimum_size.y = 56
	label = director._page_label(box,"",12)
	label.add_theme_color_override("font_color",Color("ffc189"))
	var footer := HBoxContainer.new()
	box.add_child(footer)
	director._panel_button(footer,"Открыть папку логов",open_logs)
	director._panel_button(footer,"Очистить экран",clear_view).tooltip_text = "Файлы логов останутся на диске."
	choose(0)

func _toggle(value: bool, i: int) -> void:
	enabled[i] = value
	if i == 1:
		bodies.clear()
		runs.clear()
	else:
		last_flags.clear()
	flush()
	if not director._save_tweaks():
		io_error = "Настройка не сохранена"
	refresh()

func open_logs() -> void:
	flush()
	var path := ProjectSettings.globalize_path(DIR)
	if DirAccess.make_dir_recursive_absolute(path) != OK or OS.shell_open(path) != OK:
		io_error = "Папка недоступна: " + path
	refresh()

func clear_view() -> void:
	streams[active].clear()
	selected = -1
	refresh()

func choose(index: int) -> void:
	active = index
	selected = -1
	filter.clear()
	refresh()

func _filter(_text: String) -> void:
	selected = -1
	refresh()

func _select(i: int) -> void:
	var row: Dictionary = listing.get_item_metadata(i)
	selected = row.n
	detail.text = row.full

func refresh() -> void:
	if not is_instance_valid(listing):
		return
	dirty = false
	for i in 2:
		tabs[i].text = ["Флаги", "Отрывы"][i] + "   ·   " + str(streams[i].size())
		tabs[i].set_pressed_no_signal(i == active)
	var pos := listing.get_v_scroll_bar().value
	listing.clear()
	var current := -1
	for row in streams[active]:
		if not filter.text.is_empty() and row.full.findn(filter.text) < 0:
			continue
		var n := listing.add_item(row.short)
		listing.set_item_metadata(n,row)
		listing.set_item_tooltip(n,row.full)
		if row.n == selected:
			current = n
		if "СЕРИЯ" in row.short:
			listing.set_item_custom_fg_color(n,Color("ffad70"))
	if listing.item_count == 0:
		detail.text = "Нет совпадений" if not filter.text.is_empty() else "Событий пока нет. Видит только хост."
	else:
		var index := maxi(current,0)
		listing.select(index)
		detail.text = listing.get_item_metadata(index).full
		listing.get_v_scroll_bar().value = pos if current >= 0 else 0.0
	label.text = LOGS[active] + ("   ·   запись включена" if enabled[active] else "   ·   запись выключена") + "   ·   без наказаний"
	if not io_error.is_empty():
		label.text = io_error


func _reason_ru(reason: String) -> String:
	if reason.begins_with("hit for "):
		return "Урон выше порога · " + reason.replace("hit for ", "").replace(", the most is ", " / ")
	return {
		"knocked somebody down for good":"Принудительное падение другого игрока",
		"put a hit on somebody else's name":"Источник урона не совпадает с отправителем",
		"shot in somebody else's name":"Источник выстрела не совпадает с отправителем",
		"shot without a gun":"Оружие отправителя не подтверждено",
		"pushed far too hard":"Сильный импульс",
		"threw somebody in the air":"Резкое ускорение другого игрока",
		"took off their own handcuffs":"Снятие наручников с себя",
		"made one hit count many times":"Повторный учёт попадания",
		"healed with a hit":"Отрицательный урон",
		"stuck an item on somebody else":"Предмет закреплён на другом игроке",
		"changed team in the middle of a round":"Смена команды в раунде",
		"picked a kit that doesn't exist":"Недопустимый номер карты",
		"joined a team that doesn't exist":"Неизвестная команда",
		"bought a kit after the shop closed":"Выбор после закрытия меню",
		"changed the strength of a tool":"Аномальная сила инструмента",
		"changed the damage of a hit":"Аномальный урон предмету"
	}.get(reason,reason)
