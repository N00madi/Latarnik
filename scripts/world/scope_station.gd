extends Interactable
class_name ScopeStation

func use(player) -> void:
	if player and player.has_method("enter_scope_station"):
		player.enter_scope_station(global_transform)
	else:
		# fallback: just toggle scope if available
		if player and player.has_method("_toggle_scope"):
			player._toggle_scope()
	super.use(player)
