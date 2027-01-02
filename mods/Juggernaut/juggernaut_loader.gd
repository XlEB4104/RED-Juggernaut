extends Node
# Juggernaut Mode loader. Adds a "Juggernaut Mode" tick box to TEAM DEATHMATCH and, on the HOST only,
# attaches the director (director.gd) to the running game mode. Requires the accompanying Network subclass
# on the lobby host only. No custom RPCs are sent.

const TAG := "[JuggernautMod] "
const GAMEMODE_REF := "res://levels/gamemodes/tdm/gamemode_tdm_REF.tres"  # Team Deathmatch
const SETTING := "Juggernaut Mode"
const HOST_MENU := "res://main/host_menu.tscn"
const PLAYER_LIMIT := 32
const INFO := "One player is an armoured SMOG juggernaut."  # one short line, like the game's own descriptions (a taller one moves the lobby buttons)


func _dir() -> String:
	return get_script().resource_path.get_base_dir()


func _enter_tree() -> void:
	print(TAG, "Host HP 2.7.3 32P loader running from ", _dir())
	_add_lobby_setting()
	get_tree().node_added.connect(_on_node_added)


func _add_lobby_setting() -> void:
	var ref = load(GAMEMODE_REF)
	if ref == null:
		push_error(TAG + "could not load the Team Deathmatch gamemode reference")
		return
	if not ("juggernaut_damage" in Network):
		push_error(TAG + "Missing host_network.gd autoload. Check both entries in override.cfg.")
		return
	if ref.other_settings.has(SETTING):
		return
	ref.other_settings[SETTING] = false
	ref.other_settings_descriptions.append(INFO)
	print(TAG, "tick box added to Team Deathmatch")


# The lobby list shows a lobby's "mode_name" from the game's own lobby data. This mod rides on Team
# Deathmatch, so the host writes "Boss Fight" there while the tick box is on (and puts the normal name
# back when it is off), the same lobby data a mode with its own entry in the list would write.
const LIST_NAME := "Boss Fight"
var name_clock := 0.0
var director_up := false   # a game mode with the director is running on this host
const WAIT_STATUS := "WAITING - JOIN NOW"


func _process(delta: float) -> void:
	name_clock += delta
	if name_clock < 2.0:
		return
	name_clock = 0.0
	if not Network.is_host or Network.lobby_id <= 1 or Network.is_offline_lobby:
		return
	var ref = load(GAMEMODE_REF)
	if ref == null:
		return
	var current: String = Steam.getLobbyData(Network.lobby_id, "mode_name")
	var status: String = Steam.getLobbyData(Network.lobby_id, "status")
	if bool(ref.other_settings.get(SETTING, false)):
		if current == ref.name or (current.begins_with(LIST_NAME + ":") and not director_up):
			Steam.setLobbyData(Network.lobby_id, "mode_name", LIST_NAME)
		if status == "NOT STARTED":
			Steam.setLobbyData(Network.lobby_id, "status", WAIT_STATUS)   # the lobby sits in the list waiting for players
	else:
		if current == LIST_NAME or current.begins_with(LIST_NAME + ":"):
			Steam.setLobbyData(Network.lobby_id, "mode_name", ref.name)
		if status == WAIT_STATUS:
			Steam.setLobbyData(Network.lobby_id, "status", "NOT STARTED")


func _on_node_added(n: Node) -> void:
	if n is GamemodeManager:
		_attach.call_deferred(n)
	elif n.scene_file_path == HOST_MENU:
		n.ready.connect(_configure_host_menu.bind(n), CONNECT_ONE_SHOT)


# START reads this field into create_lobby's limit parameter. Set it once,
# not on every tab switch, so a smaller lobby remains a valid choice.
func _configure_host_menu(menu: Node) -> void:
	var box := menu.get_node_or_null("Panel/VBoxContainer/player_limit_spinbox") as SpinBox
	if box == null:
		push_warning(TAG + "Player Limit control missing; keeping stock capacity.")
		return
	box.max_value = PLAYER_LIMIT
	box.value = PLAYER_LIMIT
	print(TAG, "Host menu: Player Limit = ", PLAYER_LIMIT)


func _attach(n: Node) -> void:
	if not is_instance_valid(n):
		return
	while not n.is_node_ready():
		await get_tree().process_frame
		if not is_instance_valid(n) or not n.is_inside_tree():
			return
	if not Network.is_host or n.has_node("JuggernautDirector"):
		return
	if not bool(n.other_settings.get(SETTING, false)):
		return
	print(TAG, "Juggernaut Mode is on (host: %s)" % Network.is_host)
	# Two game modes cannot both run the round. If another mode's tick box (the Zombie Mode, say) is
	# ticked as well, stay out of the way and say why.
	for key in n.other_settings.keys():
		if key != SETTING and str(key).to_lower().contains("zombie") and bool(n.other_settings[key]):
			var why := "Juggernaut Mode is switched off because \"%s\" is ticked too. Tick only one of them." % key
			push_warning(TAG + why)
			print(TAG, why)
			if Globals.has_method("send_system_message"):
				Globals.send_system_message(Network.steam_id, why)
			return
	if Globals.has_method("disable_achievements"):
		Globals.disable_achievements()  # Freeplay does this; a modded Team Deathmatch round should not unlock achievements
	var script = load(_dir().path_join("director.gd"))
	if script == null:
		push_error(TAG + "could not load director.gd")
		return
	var director: Node = script.new()
	director.name = "JuggernautDirector"
	director.mod = self
	director.gm = n
	n.add_child(director)
	director_up = true
	n.tree_exiting.connect(_director_closed)


func _director_closed() -> void:
	director_up = false
