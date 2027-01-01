extends "res://multiplayer/network.gd"

# Let the original Network handle transport, verification, lobby events and all
# non-boss damage. Only a live host director can consume a local damage broadcast.
var juggernaut_damage := Callable()

func send(target_id: int, node: Node, method: String, arguments: Array = [], channel: CHANNEL = CHANNEL.MAIN):
	if is_host and target_id == 0 and juggernaut_damage.is_valid() and node is HumanBone:
		if (method == "RPC_take_damage" or method == "RPC_remote_apply_impulse") and juggernaut_damage.call(node, arguments, method):
			return
	super.send(target_id, node, method, arguments, channel)
