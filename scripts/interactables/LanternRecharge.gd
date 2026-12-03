extends Interactable

@export var recharge_amount: float = 25.0


func _ready() -> void:
	interaction_name = "Recharge Lantern"


func interact(player: Node) -> void:
	var lantern := player.get_node_or_null("LanternComponent")
	if lantern == null:
		push_error("LanternRecharge: player has no LanternComponent.")
		return

	if lantern.current_energy >= lantern.max_energy:
		return

	lantern.restore_energy(recharge_amount)
