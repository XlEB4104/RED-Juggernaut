extends "res://multiplayer/network.gd"

# Let the original Network handle transport, verification, lobby events and all
# non-boss damage. Only a live host director can consume a local damage broadcast.
var juggernaut_damage := Callable()

func send(target_id: int, node: Node, method: String, arguments: Array = [], channel: CHANNEL = CHANNEL.MAIN):
	var observed := Callable()
	if is_host and target_id == 0 and juggernaut_damage.is_valid() and node is HumanBone:
		if method == "RPC_take_damage" or method == "RPC_remote_apply_impulse":
			if juggernaut_damage.call(node, arguments, method):
				return
			if method == "RPC_take_damage":
				observed = juggernaut_damage
	super.send(target_id, node, method, arguments, channel)
	if observed.is_valid() and is_instance_valid(node):
		observed.call(node, arguments, "after_damage")


# The host feed can only observe an event after native validation. It has no vote.
signal juggernaut_verified(node: Node, method: String, arguments: Array)

func verify_read(node: Node, method: String, arguments: Array):
	var result = super.verify_read(node, method, arguments)
	if result and is_host and not arguments.is_empty() and arguments[0] is int and arguments[0] > 0 and arguments[0] != steam_id:
		juggernaut_verified.emit(node, method, arguments)
	return result
