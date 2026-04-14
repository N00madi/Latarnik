extends Node
class_name EconomyManager

signal money_changed(value: int)
signal upgrade_changed(id: String, value: int)

var money: int = 0
var upgrades := {
	"fuelTankLevel": 1,
	"radioSpeedLevel": 1,
	"comfortLevel": 0,
	"backupFuses": 0
}

func apply_from_save(save_data: Dictionary) -> void:
	money = int(save_data.get("money", money))
	var saved_upgrades: Dictionary = save_data.get("purchasedUpgrades", {})
	for key in upgrades.keys():
		upgrades[key] = int(saved_upgrades.get(key, upgrades[key]))
	emit_signal("money_changed", money)

func add_money(amount: int) -> void:
	money = max(0, money + amount)
	emit_signal("money_changed", money)

func spend(cost: int) -> bool:
	if cost <= 0:
		return true
	if money < cost:
		return false
	money -= cost
	emit_signal("money_changed", money)
	return true

func apply_upgrade(id: String, levels: int = 1) -> void:
	if not upgrades.has(id):
		return
	upgrades[id] = max(0, upgrades[id] + levels)
	emit_signal("upgrade_changed", id, upgrades[id])

func serialize() -> Dictionary:
	return {
		"money": money,
		"purchasedUpgrades": upgrades.duplicate(true)
	}

