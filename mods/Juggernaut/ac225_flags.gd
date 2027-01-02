extends RefCounted
# Private, passive subset of hakodev's Anti-Cheat for Hosts 0.9.3 (Nexus 225).
# Rule tables and pure predicates only. No mod bootstrap, transport, drops or sanctions.
enum { FINE, DROP, CHEAT }  # DROP: refused, could be lag. CHEAT: an unmodified game never sends this.

const REACH := 5.0
const FAR := 15.0
const PHASE_SETUP := 2
const PHASE_INGAME := 3
const MOST_IMPULSE := 900.0
const MOST_PUSH_SPEED := 60.0
const BODY_HIT := 10.0
const TOOL_SPEED := 60.0
const PROP_HIT := 1000.0
const LOUDEST_DB := 40.0
## Only the host's game sends these.
const HOST_ONLY := [
	"duffel_bag:RPC_set_cash", "duffel_bag:RPC_update_cash", "hostage_wallet:RPC_setup", "wallet:RPC_set_owner",
	"plank_object:RPC_setup", "plank_object:RPC_destroy_pin", "tripwire_object:RPC_setup", "lobby_menu:RPC_update_settings",
	"gamemode_manager:RPC_update_team_member_lists", "gamemode_manager:RPC_update_joined_team",
	"gamemode_manager:RPC_update_equipment_status", "gamemode_manager:RPC_request_distribute_kit",
	"gamemode_manager:RPC_premature_end_phase", "gamemode_manager:RPC_add_equipment_listings",
	"kit_listing:RPC_add_kit_user", "kit_listing:RPC_display_cant_afford", "kit_listing:RPC_display_purchased",
	"human:RPC_arrest", "human:RPC_loot", "human:RPC_verify_identity", "human:RPC_toggle_frozen", "human:RPC_teleport_to",
	"cosmetic_layer_manager:RPC_spawn_hostage_cosmetic_layers", "glass:RPC_reset", "door:RPC_reset",
	"destructable_prop:RPC_reset", "destructable_prop:RPC_toggle_destruction_visibility", "switch:RPC_reset",
	"switch:RPC_toggle_visibility", "capture_point:RPC_set_active", "capture_point:RPC_animate_deploy",
	"capture_point:RPC_animate_capture", "vip_phone:RPC_enter_capture_point", "vip_phone:RPC_exit_capture_point",
	"satchel:RPC_detonate", "explosive_charge:RPC_detonate", "explosive_charge:RPC_activate",
	"flammable_propagule:RPC_ignite", "photo:RPC_initialize", "tanktrain:RPC_sync",
	"level_camera:RPC_set_camera_base", "buy_menu:RPC_set_briefing_info", "context_menu:RPC_remote_add_announcement_to_queue",
	"dynamic_label:RPC_enable", "dynamic_label:RPC_disable", "physics_gib:RPC_add_custom_mesh", "gore_visualizer:RPC_activate",
	"newspaper_manager:RPC_render_newspaper", "world:RPC_reset", "world:RPC_batch_reset_objects",
	"bullet:RPC_hit_humanbone", "player:RPC_set_avatar",
]
## Also the host's business, but the game of every player sends these by itself, for example while it loads the level.
## Refused without a word.
const HOST_DECIDES := [
	"gamemode_manager:RPC_update_player_cash", "gamemode_manager:RPC_update_player_stats", "glass:RPC_destroy",
	"flammable_propagule:RPC_initialize",
]
## Only for whoever has the thing in their hands.
const HOLDER_ONLY := [
	"detonator:RPC_primary_action_sequence", "plank:RPC_place_start", "plank:RPC_place_end", "tripwire:RPC_place_start",
	"tripwire:RPC_place_end", "camera:RPC_remote_spawn_photo", "camera:RPC_flash", "beer_case:RPC_take_beer",
	"beer:RPC_uncap", "stimulants:RPC_uncap", "gasmask:RPC_use", "handcuffs:RPC_use", "circular_saw:RPC_deal_damage",
	"circular_saw:RPC_toggle_rev", "circular_saw:RPC_saw_pull", "drill:RPC_deal_damage", "vip_phone:RPC_answer_phone",
	"explosive_charge:RPC_primary_action_sequence",
]
## Only for whoever owns the thing. It may have just changed hands, so this is never held against anyone.
const OWNER_ONLY := [
	"circular_saw:RPC_set_active", "circular_saw:RPC_update_bullets", "drill:RPC_set_active", "beer:RPC_set_active",
	"attachment_laser:RPC_set_active", "gas_can:RPC_secondary_action_sequence", "duffel_bag:RPC_update_opened",
	"vip_phone:RPC_toggle_on", "vip_phone:RPC_toggle_antenna", "item:RPC_reattach",
]
## What each mode of the game sells.
const SHOPS := {
	"gamemode_hostage": {1: ["molotov", "explosive_charge", "plank", "tripwire", "beer_case", "camera"],
			2: ["circular_saw", "explosive_charge", "osa", "tear_gas_grenade", "megaphone", "gasmask", "shield_bzt"]},
	"gamemode_practice": {1: ["rpg", "molotov", "tripwire", "plank", "explosive_charge"],
			2: ["rg6", "circular_saw", "osa", "shield_bzt", "explosive_charge"]},
}

var globals: Node
var net: Node
var check_shop := true
var reason := ""
var _names := {}
var phase := -1

func _phase() -> int:
	return phase

func _no(why: String, verdict: int) -> int:
	reason = why
	return verdict

func _script_names(node: Node) -> Array:
	var script: Script = node.get_script()
	if script == null:
		return []
	var id := script.get_instance_id()
	if not _names.has(id):
		var found := []
		while script != null:
			found.append(script.resource_path.get_file().get_basename().to_lower())
			script = script.get_base_script()
		_names[id] = found
	return _names[id]

func _human(sender: int) -> Node:
	var human: Node = globals.get_human_by_id(sender)
	return human if is_instance_valid(human) and not human.is_queued_for_deletion() else null

func _distance_to(sender: int, point: Vector3) -> float:
	var human := _human(sender)
	if human == null:
		return INF
	return minf(human.hips.global_position.distance_to(point),
			minf(human.hand_L.global_position.distance_to(point), human.hand_R.global_position.distance_to(point)))

func _distance(sender: int, node: Node) -> float:
	return _distance_to(sender, node.global_position) if node is Node3D else INF

func _near(sender: int, point: Vector3, what: String, reach := REACH) -> int:
	var distance := _distance_to(sender, point)
	if distance <= reach:
		return FINE
	# Without a body there is no distance: they may have just died
	return _no("%s from %s m away" % [what, "?" if distance == INF else str(roundi(distance))], CHEAT if distance > FAR and distance < INF else DROP)

func _is_arm(node: Variant) -> bool:
	return is_instance_valid(node) and "hand" in node and "human" in node and "attached_item" in node

func _holds(sender: int, item: Node) -> bool:
	return _is_arm(item.anchor_master) and is_instance_valid(item.anchor_master.human) and item.anchor_master.human.id == sender

func _at(path: Variant) -> Node:
	var text := str(path)
	return null if text.is_empty() else net.get_node_or_null(NodePath(text))

func _blames_another(sender: int, path: Variant) -> bool:
	var blamed := _at(path)
	return blamed != null and "avatar" in blamed and blamed.id != sender

func _humanbone_take_damage(sender: int, node: Node, args: Array) -> int:
	if args[1] < 0.0:
		return _no("healed with a hit", CHEAT)
	if not is_instance_valid(node.human) or node.human.id == sender:
		return FINE
	if args.size() > 3 and _blames_another(sender, args[3]):
		return _no("put a hit on somebody else's name", CHEAT)
	var most := BODY_HIT
	var with := _at(args[5]) if args.size() > 5 else null
	if with != null and "damage" in with and with.damage is float:
		most = maxf(most, with.damage * TOOL_SPEED)
	if args[1] > most:
		return _no("hit for %d, the most is %d" % [args[1], most], CHEAT)
	if args.size() > 4 and args[4] > 2:
		return _no("made one hit count many times", CHEAT)
	return FINE

func _human_toggle_forced_ragdoll(sender: int, node: Node, _args: Array) -> int:
	return FINE if node.id == sender else _no("knocked somebody down for good", CHEAT)

func _human_apply_velocity(sender: int, node: Node, args: Array) -> int:
	if node.id == sender or args[1].length() <= MOST_PUSH_SPEED:
		return FINE
	return _no("threw somebody in the air", CHEAT if args[1].length() > MOST_PUSH_SPEED * 3.0 else DROP)

func _human_unarrest(sender: int, node: Node, _args: Array) -> int:
	if node.id == sender:
		return _no("took off their own handcuffs", CHEAT) if node.is_arrested else FINE
	return _near(sender, node.hips.global_position, "freed somebody")

func _push(sender: int, node: Node, args: Array) -> int:
	if net.get_authority(node) == sender:
		return FINE
	var most := maxf(MOST_IMPULSE, node.mass * MOST_PUSH_SPEED)
	var size: float = args[1].length()
	return FINE if size <= most else _no("pushed far too hard", CHEAT if size > most * 3.0 else DROP)

func _item_attach(sender: int, node: Node, args: Array) -> int:
	var master := _at(args[2])
	if master == null:
		return FINE
	var body: Node = master.human if _is_arm(master) else master
	if "hips" in body and body.id != sender:
		return _no("stuck an item on somebody else", CHEAT)
	return FINE if net.get_authority(node) == sender else _near(sender, node.global_position, "took an item")

func _item_detach(sender: int, node: Node, args: Array) -> int:
	return FINE if net.get_authority(node) == sender else _near(sender, node.global_position, "took an item off somebody")

func _prop_hit(sender: int, node: Node, args: Array) -> int:
	if args[1] < 0.0 or args[1] > PROP_HIT:
		return _no("changed the damage of a hit", CHEAT)
	return FINE if net.get_authority(node) == sender else _near(sender, node.global_position, "broke something", REACH + 2.0)

func _tool_hit(sender: int, args: Array) -> int:
	var target := _at(args[1])
	if args[4] < 0.0 or args[4] > 10.0:
		return _no("changed the strength of a tool", CHEAT)
	return _near(sender, target.global_position if target is RigidBody3D else args[2], "hit something with a tool")

func _is_shop_open(gamemode: Node) -> bool:
	var phase := _phase()
	return phase == PHASE_SETUP or phase == PHASE_INGAME and _script_names(gamemode).has("gamemode_practice")

func _gamemode_manager_select_kit(sender: int, node: Node, args: Array) -> int:
	if args[1] < 0 or args[1] > 3:
		return _no("picked a kit that doesn't exist", CHEAT)
	return FINE if _is_shop_open(node) else _no("bought a kit after the shop closed", DROP)

func _gamemode_manager_request_join_team(sender: int, node: Node, args: Array) -> int:
	if args[1] < 0 or args[1] > 2:
		return _no("joined a team that doesn't exist", CHEAT)
	var phase := _phase()
	if (phase == PHASE_SETUP or phase == PHASE_INGAME) and args[1] != 0 and node.get_player_stat(sender, "team") in [1, 2]:
		return _no("changed team in the middle of a round", DROP)
	return FINE

func _gamemode_manager_buy_equipment(sender: int, node: Node, args: Array) -> int:
	if not _is_shop_open(node):
		return _no("bought %s after the shop closed" % args[2], DROP)
	var team: Variant = node.get_player_stat(sender, "team")
	for name: String in _script_names(node):
		if check_shop and SHOPS.has(name) and SHOPS[name].has(team) and not SHOPS[name][team].has(args[2]):
			return _no("bought %s, which isn't for sale" % args[2], DROP)
	return FINE

func _globals_request_spawn_bullet(sender: int, _node: Node, args: Array) -> int:
	var weapon := _at(args[4]) if args.size() > 4 else null
	if weapon == null or not "bullet_type" in weapon or net.get_authority(weapon) != sender:
		return _no("shot without a gun", DROP)
	if args.size() > 3 and _blames_another(sender, args[3]):
		return _no("shot in somebody else's name", CHEAT)
	return FINE

func inspect_event(node: Node, method: String, args: Array, current: int) -> String:
	reason = ""
	phase = current
	var sender: int = args[0]
	var names := _script_names(node)
	for n in names:
		var key: String = str(n) + ":" + method
		if HOST_ONLY.has(key):
			return "Команда хоста · " + method.trim_prefix("RPC_")
		if HOST_DECIDES.has(key):
			return "Решение хоста · " + method.trim_prefix("RPC_")
		if OWNER_ONLY.has(key) and net.get_authority(node) != sender:
			return "Другой владелец · " + method.trim_prefix("RPC_")
		if HOLDER_ONLY.has(key) and "anchor_master" in node and not _holds(sender, node):
			return "Предмет не в руках · " + str(n)
	var value = args[1] if args.size() > 1 else null
	if node is HumanBone and method == "RPC_take_damage" and (value is float or value is int):
		if not is_finite(float(value)):
			return "Некорректный урон"
		if args.size() <= 4 or args[4] is int:
			_humanbone_take_damage(sender, node, args)
	elif node is HumanBone and method == "RPC_remote_apply_impulse" and value is Vector3:
		_push(sender, node, args)
	elif node is Human:
		if method == "RPC_toggle_forced_ragdoll":
			_human_toggle_forced_ragdoll(sender, node, args)
		elif method == "RPC_apply_velocity" and value is Vector3:
			_human_apply_velocity(sender, node, args)
		elif method == "RPC_unarrest" and is_instance_valid(node.hips):
			_human_unarrest(sender, node, args)
	elif node is GamemodeManager:
		if method == "RPC_select_kit" and value is int:
			_gamemode_manager_select_kit(sender, node, args)
		elif method == "RPC_request_join_team" and value is int and node.player_stats.has(sender):
			_gamemode_manager_request_join_team(sender, node, args)
		elif method == "RPC_buy_equipment" and args.size() > 2 and node.player_stats.has(sender):
			_gamemode_manager_buy_equipment(sender, node, args)
	elif node == globals and method == "RPC_request_spawn_bullet" and args.size() > 4:
		_globals_request_spawn_bullet(sender, node, args)
	elif node is Node3D:
		if names.has("item") and method == "RPC_attach" and args.size() > 2:
			_item_attach(sender, node, args)
		elif names.has("item") and method == "RPC_detach":
			_item_detach(sender, node, args)
		elif method == "RPC_take_damage" and (value is float or value is int) and (names.has("physics_object") or names.has("destructable_prop")):
			_prop_hit(sender, node, args)
		elif method == "RPC_deal_damage" and (names.has("drill") or names.has("circular_saw")) and args.size() > 4 and args[2] is Vector3 and (args[4] is int or args[4] is float):
			_tool_hit(sender, args)
	return reason
